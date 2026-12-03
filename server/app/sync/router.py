from __future__ import annotations

import time
from typing import Annotated

from fastapi import APIRouter, Depends, Query, Request, status
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth.deps import CurrentUser, require_roles
from app.db import get_db
from app.errors import AppError, check_app_version
from app.rate_limit import limiter
from app.sync.schemas import (
    MAX_SYNC_BATCH_BYTES,
    MAX_SYNC_OPS_PER_BATCH,
    SyncAckRequest,
    SyncAckResponse,
    SyncOpResult,
    SyncPullResponse,
    SyncPushRequest,
    SyncPushResponse,
)
from app.sync.service import ack_delivered, apply_single_op, pull_changes

router = APIRouter(tags=["sync"])

SyncUser = Annotated[
    CurrentUser,
    Depends(require_roles("leader", "approver", "member")),
]


@router.post("/v1/sync/push", response_model=SyncPushResponse)
@limiter.limit("60/minute")
async def sync_push(
    request: Request,
    payload: SyncPushRequest,
    db: Annotated[AsyncSession, Depends(get_db)],
    user: SyncUser,
) -> SyncPushResponse:
    check_app_version(request.headers.get("X-App-Version"))
    raw_body = await request.body()
    if len(raw_body) > MAX_SYNC_BATCH_BYTES:
        raise AppError(
            code="BATCH_TOO_LARGE",
            message=f"Sync push payload exceeds {MAX_SYNC_BATCH_BYTES} bytes.",
            message_ta="ஒத்திசைவுத் தொகுப்பு 512 KB அளவை விட அதிகமாக உள்ளது.",
            status_code=status.HTTP_413_CONTENT_TOO_LARGE,
            details={"max_bytes": MAX_SYNC_BATCH_BYTES, "received_bytes": len(raw_body)},
        )
    if len(payload.ops) > MAX_SYNC_OPS_PER_BATCH:
        raise AppError(
            code="TOO_MANY_OPS",
            message=f"Sync push supports at most {MAX_SYNC_OPS_PER_BATCH} ops per batch.",
            message_ta=(
                f"ஒரு தொகுப்பில் அதிகபட்சம் {MAX_SYNC_OPS_PER_BATCH} "
                "செயல்பாடுகள் மட்டுமே அனுப்ப முடியும்."
            ),
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            details={"max_ops": MAX_SYNC_OPS_PER_BATCH, "received_ops": len(payload.ops)},
        )
    if payload.device_id != user.device_id:
        raise AppError(
            code="DEVICE_MISMATCH",
            message="device_id does not match authenticated token.",
            message_ta="சாதன அடையாளம் டோக்கனுடன் பொருந்தவில்லை.",
            status_code=status.HTTP_403_FORBIDDEN,
        )

    now_ms = int(time.time() * 1000)
    results: list[SyncOpResult] = []
    for op in payload.ops:
        res = await apply_single_op(db, op=op, user=user, now_ms=now_ms)
        results.append(res)

    return SyncPushResponse(results=results, server_time_ms=now_ms)


@router.get("/v1/sync/pull", response_model=SyncPullResponse)
@limiter.limit("60/minute")
async def sync_pull(
    request: Request,
    db: Annotated[AsyncSession, Depends(get_db)],
    user: SyncUser,
    cursor: Annotated[int, Query(ge=0)] = 0,
    limit: Annotated[int, Query(ge=1, le=500)] = 200,
) -> SyncPullResponse:
    check_app_version(request.headers.get("X-App-Version"))
    return await pull_changes(db, user=user, cursor=cursor, limit=limit)


@router.post("/v1/sync/ack", response_model=SyncAckResponse)
@limiter.limit("60/minute")
async def sync_ack(
    request: Request,
    payload: SyncAckRequest,
    db: Annotated[AsyncSession, Depends(get_db)],
    user: SyncUser,
) -> SyncAckResponse:
    check_app_version(request.headers.get("X-App-Version"))
    if payload.device_id != user.device_id:
        raise AppError(
            code="DEVICE_MISMATCH",
            message="device_id does not match authenticated token.",
            message_ta="சாதன அடையாளம் டோக்கனுடன் பொருந்தவில்லை.",
            status_code=status.HTTP_403_FORBIDDEN,
        )
    now_ms = int(time.time() * 1000)
    acked = await ack_delivered(
        db,
        user=user,
        items=[(a.entity, a.entity_id, a.delivered_at) for a in payload.acks],
        now_ms=now_ms,
    )
    return SyncAckResponse(acked=acked, server_time_ms=now_ms)
