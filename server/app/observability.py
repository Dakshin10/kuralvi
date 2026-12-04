import logging
import sys
from typing import Any

import structlog
from fastapi import FastAPI
from prometheus_client import Counter, Gauge, Histogram
from prometheus_fastapi_instrumentator import Instrumentator

_PII_KEYS = frozenset(
    {
        "phone",
        "phone_e164",
        "buyer_phone",
        "pin",
        "pin_hash",
        "otp",
        "code",
        "transcript",
        "intake_transcript",
        "voice_transcript",
        "access_token",
        "refresh_token",
        "token",
        "authorization",
        "password",
        "secret",
    }
)


def _redact_pii(
    _logger: Any,
    _method_name: str,
    event_dict: structlog.types.EventDict,
) -> structlog.types.EventDict:
    for key in list(event_dict.keys()):
        if key.lower() in _PII_KEYS:
            event_dict[key] = "[REDACTED]"
    return event_dict


def configure_logging() -> None:
    """Configure structlog for structured JSON logging (no PII/transcripts)."""
    structlog.configure(
        processors=[
            structlog.contextvars.merge_contextvars,
            _redact_pii,
            structlog.processors.add_log_level,
            structlog.processors.TimeStamper(fmt="iso", key="ts"),
            structlog.processors.StackInfoRenderer(),
            structlog.processors.format_exc_info,
            structlog.processors.JSONRenderer(),
        ],
        wrapper_class=structlog.make_filtering_bound_logger(logging.INFO),
        context_class=dict,
        logger_factory=structlog.PrintLoggerFactory(file=sys.stdout),
        cache_logger_on_first_use=True,
    )


def get_logger(name: str = "kuralvi") -> structlog.stdlib.BoundLogger:
    return structlog.get_logger(name)


SYNC_OPS_APPLIED_TOTAL = Counter(
    "sync_ops_applied_total",
    "Total sync operations processed by server",
    ["result"],
)

SYNC_STALE_REJECTIONS_TOTAL = Counter(
    "sync_stale_rejections_total",
    "Total sync operations rejected due to stale base_version",
)

LEDGER_MISMATCH_TOTAL = Counter(
    "ledger_mismatch_total",
    "Total ledger device-vs-server hash mismatches (alert on any)",
)

LEDGER_VERIFY_LATENCY_MS = Histogram(
    "ledger_verify_latency_ms",
    "Latency of server ledger verification in milliseconds",
)

PAYOUT_RELEASE_TOTAL = Counter(
    "payout_release_total",
    "Total simulated payout release outcomes",
    ["result"],
)

PAYOUT_TXN_FAIL_TOTAL = Counter(
    "payout_txn_fail_total",
    "Total failed simulated payout transactions",
)

AI_CALLS_TOTAL = Counter(
    "ai_calls_total",
    "Total cloud AI calls by provider, kind, and result",
    ["provider", "kind", "result"],
)

AI_LATENCY_MS = Histogram(
    "ai_latency_ms",
    "Cloud AI call latency in milliseconds",
)

AI_COST_PAISE_TOTAL = Counter(
    "ai_cost_paise_total",
    "Estimated cloud AI cost in integer paise",
)

AI_FALLBACK_TOTAL = Counter(
    "ai_fallback_total",
    "Total cloud AI fallback events",
)

AI_BREAKER_OPEN = Gauge(
    "ai_breaker_open",
    "Whether a cloud AI circuit breaker target is currently open (1=open, 0=closed)",
    ["target"],
)


def configure_metrics(app: FastAPI) -> None:
    """Attach Prometheus RED HTTP metrics and expose /metrics."""
    Instrumentator(
        should_group_status_codes=True,
        should_ignore_untemplated=True,
        excluded_handlers=["/metrics"],
    ).instrument(app).expose(app, endpoint="/metrics", include_in_schema=False)
