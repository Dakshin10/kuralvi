from __future__ import annotations

import asyncio
import json
import random
import time
import uuid
from typing import Any

import httpx
from sqlalchemy.ext.asyncio import AsyncSession

from app.ai.guards import (
    AiBudgetManager,
    CircuitBreaker,
    CloudUnavailable,
    get_budget_manager,
    get_circuit_breaker,
)
from app.config import Settings, get_settings
from app.models import AiCall
from app.observability import (
    AI_CALLS_TOTAL,
    AI_COST_PAISE_TOTAL,
    AI_LATENCY_MS,
    get_logger,
)

logger = get_logger(__name__)
_BREAKER_KEY = "lyzr"


def _extract_lyzr_text(raw_body: Any) -> str:
    """Extract coordinator response payload from Lyzr inference response without logging content."""
    if isinstance(raw_body, str):
        return raw_body
    if isinstance(raw_body, dict):
        if {"answer_ta", "answer_en", "citations", "suggest_plan"}.issubset(raw_body.keys()):
            return json.dumps(raw_body, ensure_ascii=False)
        for key in ("response", "message", "output", "text"):
            val = raw_body.get(key)
            if isinstance(val, str):
                return val
            if isinstance(val, dict):
                return json.dumps(val, ensure_ascii=False)
        nested = raw_body.get("data")
        if isinstance(nested, dict):
            return _extract_lyzr_text(nested)
    raise ValueError("Unsupported Lyzr response envelope shape.")


class LyzrClient:
    """Async httpx client for Lyzr Studio inference with 8 s timeout, 1 retry+jitter & breaker."""

    def __init__(
        self,
        *,
        settings: Settings | None = None,
        budget: AiBudgetManager | None = None,
        breaker: CircuitBreaker | None = None,
        http_client: httpx.AsyncClient | None = None,
    ) -> None:
        self.settings = settings or get_settings()
        self.budget = budget or get_budget_manager()
        self.breaker = breaker or get_circuit_breaker()
        self._injected_http = http_client

    async def _log_call(
        self,
        db: AsyncSession | None,
        *,
        group_id: str,
        kind: str,
        latency_ms: int,
        result_label: str,
    ) -> None:
        AI_CALLS_TOTAL.labels(provider="lyzr", kind=kind, result=result_label).inc()
        AI_LATENCY_MS.observe(latency_ms)
        if result_label == "ok":
            AI_COST_PAISE_TOTAL.inc(1)

        logger.info(
            "ai_call_metadata",
            provider="lyzr",
            kind=kind,
            model=self.settings.lyzr_agent_id_coordinator or "lyzr_agent",
            group_id=group_id,
            latency_ms=latency_ms,
            result=result_label,
        )
        if db is not None:
            db.add(
                AiCall(
                    id=f"aic_{uuid.uuid4().hex[:20]}",
                    group_id=group_id,
                    kind=kind,
                    provider="lyzr",
                    model=(self.settings.lyzr_agent_id_coordinator or "lyzr_agent")[:64],
                    latency_ms=latency_ms,
                    tokens_in=0,
                    tokens_out=0,
                    cost_paise=1 if result_label == "ok" else 0,
                    fallback=False,
                    at=int(time.time() * 1000),
                )
            )

    async def infer(
        self,
        *,
        db: AsyncSession | None,
        group_id: str,
        user_id: str,
        session_id: str,
        message: str,
        kind: str = "chat",
        system_prompt_variables: dict[str, Any] | None = None,
    ) -> tuple[str, int]:
        """Call POST {LYZR_BASE_URL}/v3/inference/chat/ with 8s timeout & 1 jittered retry."""
        if not self.settings.lyzr_enabled:
            raise CloudUnavailable("LYZR_ENABLED is false.")
        if not self.settings.lyzr_api_key or not self.settings.lyzr_agent_id_coordinator:
            raise CloudUnavailable("Lyzr credentials or agent_id not configured.")
        if self.breaker.is_open(_BREAKER_KEY):
            raise CloudUnavailable("Lyzr circuit breaker is open.")

        self.budget.check_and_reserve(group_id, estimated_paise=1)

        base = self.settings.lyzr_base_url.rstrip("/")
        url = f"{base}/v3/inference/chat/"
        body: dict[str, Any] = {
            "user_id": user_id,
            "agent_id": self.settings.lyzr_agent_id_coordinator,
            "session_id": session_id,
            "message": message,
        }
        if system_prompt_variables is not None:
            body["system_prompt_variables"] = system_prompt_variables
        headers = {"x-api-key": self.settings.lyzr_api_key}

        started = time.perf_counter()
        owns_client = self._injected_http is None
        client = self._injected_http or httpx.AsyncClient(timeout=8.0)
        try:
            last_exc: Exception | None = None
            for attempt in range(2):
                try:
                    resp = await client.post(url, json=body, headers=headers)
                    if resp.status_code == 429:
                        retry_after = float(resp.headers.get("retry-after", "60") or 60)
                        self.breaker.cool_down(_BREAKER_KEY, retry_after)
                        raise CloudUnavailable("Lyzr rate limited.")
                    if resp.status_code >= 500:
                        raise httpx.HTTPStatusError(
                            f"Lyzr {resp.status_code}",
                            request=resp.request,
                            response=resp,
                        )
                    resp.raise_for_status()
                    payload = resp.json()
                    raw_text = _extract_lyzr_text(payload)
                    latency_ms = int((time.perf_counter() - started) * 1000)
                    self.breaker.record_success(_BREAKER_KEY)
                    await self._log_call(
                        db,
                        group_id=group_id,
                        kind=kind,
                        latency_ms=latency_ms,
                        result_label="ok",
                    )
                    return raw_text, latency_ms
                except (httpx.TimeoutException, httpx.TransportError, httpx.HTTPStatusError) as exc:
                    last_exc = exc
                    if isinstance(exc, httpx.HTTPStatusError) and exc.response.status_code < 500:
                        break
                    if attempt == 0:
                        await asyncio.sleep(random.uniform(0.02, 0.08))
                        continue
            latency_ms = int((time.perf_counter() - started) * 1000)
            self.breaker.record_failure(_BREAKER_KEY)
            await self._log_call(
                db,
                group_id=group_id,
                kind=kind,
                latency_ms=latency_ms,
                result_label="error",
            )
            raise CloudUnavailable(f"Lyzr inference failed: {last_exc}")
        finally:
            if owns_client:
                await client.aclose()
