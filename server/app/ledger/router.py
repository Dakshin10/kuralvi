from __future__ import annotations

import time
from typing import Annotated

from fastapi import APIRouter, Depends, Request
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth.deps import CurrentUser, require_roles
from app.db import get_db
from app.errors import require_idempotency_key
from app.ledger.schemas import (
    DashboardLedgersOut,
    LedgerLineOut,
    LedgerVerifyOut,
    OrderLedgerOut,
    PayMemberIn,
    PayoutBatchOut,
)
from app.ledger.service import (
    get_dashboard_ledgers,
    get_member_ledger_lines,
    get_order_ledger,
    get_payout_batch,
    pay_member_upi,
    release_payout,
    verify_ledger,
)

router = APIRouter(tags=["ledger-payout"])


@router.get("/v1/orders/{order_id}/ledger", response_model=OrderLedgerOut)
async def get_order_ledger_endpoint(
    order_id: str,
    user: Annotated[CurrentUser, Depends(require_roles("leader", "approver", "member"))],
    db: Annotated[AsyncSession, Depends(get_db)],
) -> OrderLedgerOut:
    now_ms = int(time.time() * 1000)
    return await get_order_ledger(db, order_id=order_id, user=user, now_ms=now_ms)


@router.get("/v1/ledgers/{ledger_id}/lines/{member_id}", response_model=list[LedgerLineOut])
async def get_member_ledger_lines_endpoint(
    ledger_id: str,
    member_id: str,
    user: Annotated[CurrentUser, Depends(require_roles("leader", "approver", "member"))],
    db: Annotated[AsyncSession, Depends(get_db)],
) -> list[LedgerLineOut]:
    return await get_member_ledger_lines(
        db, ledger_id=ledger_id, member_id=member_id, user=user
    )


@router.post("/v1/ledgers/{ledger_id}/verify", response_model=LedgerVerifyOut)
async def verify_ledger_endpoint(
    ledger_id: str,
    request: Request,
    user: Annotated[CurrentUser, Depends(require_roles("leader"))],
    db: Annotated[AsyncSession, Depends(get_db)],
) -> LedgerVerifyOut:
    require_idempotency_key(request)
    now_ms = int(time.time() * 1000)
    return await verify_ledger(db, ledger_id=ledger_id, user=user, now_ms=now_ms)


@router.post("/v1/ledgers/{ledger_id}/release", response_model=PayoutBatchOut)
async def release_payout_endpoint(
    ledger_id: str,
    request: Request,
    user: Annotated[CurrentUser, Depends(require_roles("leader"))],
    db: Annotated[AsyncSession, Depends(get_db)],
) -> PayoutBatchOut:
    require_idempotency_key(request)
    now_ms = int(time.time() * 1000)
    return await release_payout(db, ledger_id=ledger_id, user=user, now_ms=now_ms)


@router.get("/v1/payout-batches/{batch_id}", response_model=PayoutBatchOut)
async def get_payout_batch_endpoint(
    batch_id: str,
    user: Annotated[CurrentUser, Depends(require_roles("leader", "approver", "member"))],
    db: Annotated[AsyncSession, Depends(get_db)],
) -> PayoutBatchOut:
    return await get_payout_batch(db, batch_id=batch_id, user=user)


@router.get("/v1/dashboard/ledgers", response_model=DashboardLedgersOut)
async def get_dashboard_ledgers_endpoint(
    user: Annotated[CurrentUser, Depends(require_roles("leader", "approver"))],
    db: Annotated[AsyncSession, Depends(get_db)],
) -> DashboardLedgersOut:
    now_ms = int(time.time() * 1000)
    return await get_dashboard_ledgers(db, user=user, now_ms=now_ms)


@router.post("/v1/ledgers/{ledger_id}/pay-member", response_model=PayoutBatchOut)
async def pay_member_upi_endpoint(
    ledger_id: str,
    payload: PayMemberIn,
    request: Request,
    user: Annotated[CurrentUser, Depends(require_roles("leader"))],
    db: Annotated[AsyncSession, Depends(get_db)],
) -> PayoutBatchOut:
    require_idempotency_key(request)
    now_ms = int(time.time() * 1000)
    return await pay_member_upi(
        db,
        ledger_id=ledger_id,
        member_id=payload.member_id,
        upi_app=payload.upi_app,
        user=user,
        now_ms=now_ms,
    )
