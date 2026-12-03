from __future__ import annotations

import json
import time
import uuid
from typing import Annotated, Any

from fastapi import APIRouter, Depends, Request, Response, status
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth.deps import CurrentUser, require_roles
from app.auth.service import (
    ACCESS_TOKEN_TTL_SECONDS,
    create_access_token,
    issue_refresh_token,
)
from app.db import get_db
from app.errors import (
    AppError,
    check_app_version,
    lookup_idempotency,
    require_idempotency_key,
    store_idempotency,
)
from app.groups.qr_bundle import build_offline_join_qr_bundle
from app.models import Group, Ledger, LedgerLine, Member, SyncChange

router = APIRouter(tags=["groups"])


class CreateGroupPayload(BaseModel):
    name: str = Field(min_length=2, max_length=200)
    village: str = Field(min_length=1, max_length=200)
    district: str = Field(min_length=1, max_length=200)
    state: str = Field(default="Tamil Nadu", min_length=2, max_length=100)
    language: str = Field(default="ta", min_length=2, max_length=16)
    timezone: str = Field(default="Asia/Kolkata", min_length=2, max_length=64)
    settings: dict[str, Any] = Field(
        default_factory=lambda: {"quorum_approvers": 2, "dispute_window_minutes": 2}
    )
    leader_name: str = Field(default="Leader", min_length=1, max_length=200)
    leader_name_ta: str = Field(default="தலைவர்", min_length=1, max_length=200)
    leader_phone_e164: str | None = Field(default=None, max_length=32)


GroupCreatorUser = Annotated[
    CurrentUser,
    Depends(require_roles("leader", "onboarding", require_group=False)),
]
GroupMemberUser = Annotated[
    CurrentUser,
    Depends(require_roles("leader", "approver", "member")),
]


@router.post("/v1/groups", status_code=status.HTTP_201_CREATED)
async def create_group(
    payload: CreateGroupPayload,
    request: Request,
    db: Annotated[AsyncSession, Depends(get_db)],
    user: GroupCreatorUser,
) -> Response:
    check_app_version(request.headers.get("X-App-Version"))
    idem_key = require_idempotency_key(request)
    route = "/v1/groups"
    cached = await lookup_idempotency(db, key=idem_key, route=route)
    if cached is not None:
        code, body = cached
        return JSONResponse(status_code=code, content=body)

    now_ms = int(time.time() * 1000)
    group_id = f"grp_{uuid.uuid4().hex[:16]}"
    leader_id = (
        user.profile_id
        if user.role == "leader" and not user.profile_id.startswith("onboarding:")
        else f"mem_{uuid.uuid4().hex[:16]}"
    )
    leader_phone = payload.leader_phone_e164 or user.phone_e164 or f"+91000{uuid.uuid4().hex[:7]}"

    group = Group(
        id=group_id,
        name=payload.name,
        village=payload.village,
        district=payload.district,
        state=payload.state,
        language=payload.language,
        timezone=payload.timezone,
        settings_json=json.dumps(payload.settings, separators=(",", ":"), sort_keys=True),
        upi_vpa_masked=None,
        version=1,
        created_at=now_ms,
        updated_at=now_ms,
        deleted_at=None,
        origin_device_id=user.device_id,
    )
    leader = Member(
        id=leader_id,
        group_id=group_id,
        display_name=payload.leader_name,
        display_name_ta=payload.leader_name_ta,
        phone_e164=leader_phone,
        role="leader",
        skills_json="[]",
        daily_rate_units=40,
        pin_hash="",
        failed_pin_attempts=0,
        locked_until_ms=None,
        voice_name_audio_ref=None,
        active=True,
        version=1,
        created_at=now_ms,
        updated_at=now_ms,
        deleted_at=None,
        origin_device_id=user.device_id,
    )
    db.add(group)
    db.add(leader)

    db.add(
        SyncChange(
            group_id=group_id,
            entity="group",
            entity_id=group_id,
            owner_member_id=None,
            version=1,
            data_json=json.dumps(
                {
                    "id": group_id,
                    "name": group.name,
                    "village": group.village,
                    "district": group.district,
                    "state": group.state,
                    "language": group.language,
                    "timezone": group.timezone,
                    "settings": payload.settings,
                },
                separators=(",", ":"),
                sort_keys=True,
            ),
            deleted=False,
            created_at=now_ms,
        )
    )

    qr_bundle = build_offline_join_qr_bundle(
        group_id=group_id,
        group_name=group.name,
        language=group.language,
    )
    access_token = create_access_token(
        profile_id=leader_id,
        group_id=group_id,
        role="leader",
        device_id=user.device_id,
        phone_e164=leader_phone,
    )
    refresh_token = await issue_refresh_token(
        db,
        profile_id=leader_id,
        group_id=group_id,
        device_id=user.device_id,
        now_ms=now_ms,
    )

    response_body: dict[str, Any] = {
        "group": {
            "id": group.id,
            "name": group.name,
            "village": group.village,
            "district": group.district,
            "state": group.state,
            "language": group.language,
            "timezone": group.timezone,
            "settings": payload.settings,
            "version": group.version,
        },
        "leader": {
            "id": leader.id,
            "display_name": leader.display_name,
            "display_name_ta": leader.display_name_ta,
            "role": leader.role,
        },
        "join_qr_bundle": qr_bundle,
        "access_token": access_token,
        "refresh_token": refresh_token,
        "expires_in_seconds": ACCESS_TOKEN_TTL_SECONDS,
    }
    await store_idempotency(
        db,
        key=idem_key,
        route=route,
        status_code=status.HTTP_201_CREATED,
        payload=response_body,
    )
    await db.commit()
    return JSONResponse(status_code=status.HTTP_201_CREATED, content=response_body)


@router.get("/v1/groups/me")
async def get_my_group(
    db: Annotated[AsyncSession, Depends(get_db)],
    user: GroupMemberUser,
) -> dict[str, Any]:
    group = (
        await db.execute(
            select(Group).where(
                Group.id == user.group_id,
                Group.deleted_at.is_(None),
            )
        )
    ).scalar_one_or_none()
    if group is None:
        raise AppError(
            code="GROUP_NOT_FOUND",
            message="SHG group not found.",
            message_ta="சுயஉதவிக் குழு காணப்படவில்லை.",
            status_code=status.HTTP_404_NOT_FOUND,
        )

    members_stmt = select(Member).where(
        Member.group_id == user.group_id,
        Member.deleted_at.is_(None),
    )
    if user.role == "member":
        # Role-scoped: members only inspect their own member record (docs/16 §2).
        members_stmt = members_stmt.where(Member.id == user.profile_id)
    members = (await db.execute(members_stmt.order_by(Member.created_at.asc()))).scalars().all()

    qr_bundle: str | None = None
    if user.role in {"leader", "approver"}:
        qr_bundle = build_offline_join_qr_bundle(
            group_id=group.id,
            group_name=group.name,
            language=group.language,
        )

    return {
        "group": {
            "id": group.id,
            "name": group.name,
            "village": group.village,
            "district": group.district,
            "state": group.state,
            "language": group.language,
            "timezone": group.timezone,
            "settings": json.loads(group.settings_json),
            "version": group.version,
        },
        "members": [
            {
                "id": m.id,
                "display_name": m.display_name,
                "display_name_ta": m.display_name_ta,
                "role": m.role,
                "daily_rate_units": m.daily_rate_units,
                "active": m.active,
            }
            for m in members
        ],
        "join_qr_bundle": qr_bundle,
    }


@router.get("/v1/orders/{order_id}/ledger")
async def get_order_ledger(
    order_id: str,
    db: Annotated[AsyncSession, Depends(get_db)],
    user: GroupMemberUser,
) -> dict[str, Any]:
    ledger = (
        await db.execute(
            select(Ledger).where(
                Ledger.group_id == user.group_id,
                Ledger.order_id == order_id,
                Ledger.deleted_at.is_(None),
            )
        )
    ).scalar_one_or_none()
    if ledger is None:
        raise AppError(
            code="LEDGER_NOT_FOUND",
            message="Order ledger not found.",
            message_ta="இந்த ஆர்டருக்கான கணக்குப் பட்டியல் இல்லை.",
            status_code=status.HTTP_404_NOT_FOUND,
        )

    lines_stmt = select(LedgerLine).where(
        LedgerLine.group_id == user.group_id,
        LedgerLine.ledger_id == ledger.id,
        LedgerLine.deleted_at.is_(None),
    )
    if user.role == "member":
        lines_stmt = lines_stmt.where(LedgerLine.member_id == user.profile_id)
    lines = (await db.execute(lines_stmt.order_by(LedgerLine.created_at.asc()))).scalars().all()

    return {
        "ledger": {
            "id": ledger.id,
            "order_id": ledger.order_id,
            "rule_version": ledger.rule_version,
            "pool_paise": ledger.pool_paise,
            "total_gross_paise": ledger.total_gross_paise,
            "total_net_paise": ledger.total_net_paise,
            "residual_to_fund_paise": ledger.residual_to_fund_paise,
            "status": ledger.status,
            "verified": ledger.verified,
            "version": ledger.version,
        },
        "lines": [
            {
                "id": line.id,
                "ledger_id": line.ledger_id,
                "member_id": line.member_id,
                "kind": line.kind,
                "units": line.units,
                "rate_paise": line.rate_paise,
                "amount_paise": line.amount_paise,
                "explanation_ta": line.explanation_ta,
                "explanation_en": line.explanation_en,
            }
            for line in lines
        ],
    }


@router.get("/v1/ledger-lines/{line_id}")
async def get_ledger_line(
    line_id: str,
    db: Annotated[AsyncSession, Depends(get_db)],
    user: GroupMemberUser,
) -> dict[str, Any]:
    line = (
        await db.execute(
            select(LedgerLine).where(
                LedgerLine.id == line_id,
                LedgerLine.group_id == user.group_id,
                LedgerLine.deleted_at.is_(None),
            )
        )
    ).scalar_one_or_none()
    if line is None:
        raise AppError(
            code="LEDGER_LINE_NOT_FOUND",
            message="Ledger line not found.",
            message_ta="கணக்கு வரி காணப்படவில்லை.",
            status_code=status.HTTP_404_NOT_FOUND,
        )
    if user.role == "member" and line.member_id != user.profile_id:
        raise AppError(
            code="FORBIDDEN",
            message="Members may only view their own ledger lines.",
            message_ta="உறுப்பினர்கள் தங்கள் சொந்தக் கணக்கு வரிகளை மட்டுமே பார்க்க முடியும்.",
            status_code=status.HTTP_403_FORBIDDEN,
        )

    return {
        "id": line.id,
        "group_id": line.group_id,
        "ledger_id": line.ledger_id,
        "member_id": line.member_id,
        "kind": line.kind,
        "units": line.units,
        "rate_paise": line.rate_paise,
        "amount_paise": line.amount_paise,
        "explanation_ta": line.explanation_ta,
        "explanation_en": line.explanation_en,
        "version": line.version,
    }
