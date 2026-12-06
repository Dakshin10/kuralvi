from __future__ import annotations

from pydantic import BaseModel


class LedgerLineOut(BaseModel):
    id: str
    member_id: str | None
    kind: str
    units: int | None
    rate_paise: int | None
    amount_paise: int
    explanation_ta: str
    explanation_en: str


class DisputeOut(BaseModel):
    id: str
    ledger_line_id: str
    raised_by_member_id: str
    reason_code: str
    voice_transcript: str | None
    claimed_units: int | None
    status: str
    resolution_note: str | None


class QuorumStatusOut(BaseModel):
    allowed: bool
    effective_acks: int
    required_acks: int
    members_with_lines: int
    leader_approved: bool
    second_approver_approved: bool
    dispute_window_closed: bool
    open_disputes: int
    missing: list[str]


class LedgerVerifyOut(BaseModel):
    ledger_id: str
    order_id: str
    verified: bool
    status: str
    rule_version: int
    pool_paise: int
    total_gross_paise: int
    total_net_paise: int
    residual_to_fund_paise: int
    device_result_hash: str
    server_result_hash: str


class OrderLedgerOut(BaseModel):
    ledger_id: str
    order_id: str
    status: str
    rule_version: int
    verified: bool
    pool_paise: int
    total_gross_paise: int
    total_net_paise: int
    residual_to_fund_paise: int
    device_result_hash: str
    server_result_hash: str | None
    published_at: int | None
    dispute_window_ends_at: int | None
    lines: list[LedgerLineOut]
    disputes: list[DisputeOut]
    quorum: QuorumStatusOut | None = None
    disclaimer: str


class PayoutTxnOut(BaseModel):
    id: str
    member_id: str
    amount_paise: int
    status: str
    provider_ref: str | None
    attempts: int
    last_error: str | None
    receipt_spoken_at: int | None


class PayoutBatchOut(BaseModel):
    batch_id: str
    ledger_id: str
    status: str
    provider: str
    idempotency_key: str
    txns: list[PayoutTxnOut]
    disclaimer: str


class DashboardWaterfallOut(BaseModel):
    order_value_paise: int
    materials_paise: int
    other_expenses_paise: int
    group_fund_paise: int
    leader_stipend_paise: int
    pool_paise: int


class DashboardLedgerItemOut(BaseModel):
    ledger_id: str
    order_id: str
    product_name: str
    status: str
    verified: bool
    device_result_hash: str
    server_result_hash: str | None
    waterfall: DashboardWaterfallOut
    total_gross_paise: int
    total_net_paise: int
    residual_to_fund_paise: int
    quorum: QuorumStatusOut
    payout_batch: PayoutBatchOut | None = None


class DashboardLedgersOut(BaseModel):
    items: list[DashboardLedgerItemOut]
    disclaimer: str


class PayMemberIn(BaseModel):
    member_id: str | None = None
    upi_app: str = "GPay"
