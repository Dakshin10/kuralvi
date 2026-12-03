from __future__ import annotations

import hashlib
from collections.abc import Callable
from dataclasses import dataclass

SIMULATED_UPI_DISCLAIMER = "Simulated — no real money moved."


@dataclass(frozen=True)
class UpiTransferRequest:
    member_id: str
    amount_paise: int
    idempotency_key: str
    timeout_seconds: float = 10.0


@dataclass(frozen=True)
class UpiTxnResult:
    member_id: str
    amount_paise: int
    status: str  # done | failed
    provider_ref: str | None
    attempts: int
    last_error: str | None = None


@dataclass(frozen=True)
class UpiBatchResult:
    idempotency_key: str
    provider: str
    status: str  # queued | processing | partial | done | failed
    txns: list[UpiTxnResult]
    disclaimer: str = SIMULATED_UPI_DISCLAIMER


class SimulatedUpiAdapter:
    """Offline/sandbox payment adapter generating fake refs; never stores real VPAs."""

    def __init__(
        self,
        *,
        timeout_seconds: float = 10.0,
        max_retries: int = 3,
        failure_rate: float = 0.0,
        transport: Callable[[UpiTransferRequest, int], tuple[bool, str | None, str | None]]
        | None = None,
    ) -> None:
        self.timeout_seconds = timeout_seconds
        self.max_retries = max(1, max_retries)
        self.failure_rate = max(0.0, min(1.0, failure_rate))
        self._transport = transport

    def _default_transport(
        self,
        req: UpiTransferRequest,
        attempt: int,
    ) -> tuple[bool, str | None, str | None]:
        if self.failure_rate >= 1.0:
            return (False, None, f"SIMULATED_FAILURE_ATTEMPT_{attempt}")
        if self.failure_rate > 0.0:
            digest = hashlib.sha256(
                f"{req.idempotency_key}:{attempt}".encode()
            ).digest()
            ratio = int.from_bytes(digest[:4], "big") / 0xFFFFFFFF
            if ratio < self.failure_rate:
                return (False, None, f"SIMULATED_FAILURE_ATTEMPT_{attempt}")
        ref_hex = hashlib.sha256(req.idempotency_key.encode()).hexdigest()[:12].upper()
        return (True, f"SIM_UPI_{ref_hex}", None)

    def execute_batch(
        self,
        *,
        idempotency_key: str,
        items: list[tuple[str, int]],
    ) -> UpiBatchResult:
        # Track canonical lifecycle transitions: queued -> processing -> terminal state.
        current_status = "queued"
        current_status = "processing"
        txns: list[UpiTxnResult] = []
        fn = self._transport or self._default_transport

        for member_id, amount_paise in items:
            if amount_paise <= 0:
                continue
            item_key = f"{idempotency_key}:{member_id}"
            req = UpiTransferRequest(
                member_id=member_id,
                amount_paise=amount_paise,
                idempotency_key=item_key,
                timeout_seconds=self.timeout_seconds,
            )
            ok = False
            ref: str | None = None
            last_err: str | None = None
            attempts = 0
            for attempt in range(1, self.max_retries + 1):
                attempts = attempt
                ok, ref, last_err = fn(req, attempt)
                if ok:
                    break
            txns.append(
                UpiTxnResult(
                    member_id=member_id,
                    amount_paise=amount_paise,
                    status="done" if ok else "failed",
                    provider_ref=ref if ok else None,
                    attempts=attempts,
                    last_error=None if ok else (last_err or "SIMULATED_TRANSFER_FAILED"),
                )
            )

        if not txns:
            current_status = "done"
        else:
            succeeded = sum(1 for t in txns if t.status == "done")
            if succeeded == len(txns):
                current_status = "done"
            elif succeeded == 0:
                current_status = "failed"
            else:
                current_status = "partial"

        return UpiBatchResult(
            idempotency_key=idempotency_key,
            provider="SIMULATED_UPI",
            status=current_status,
            txns=txns,
            disclaimer=SIMULATED_UPI_DISCLAIMER,
        )
