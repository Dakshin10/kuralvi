from __future__ import annotations

import json
import time
from typing import Annotated

from fastapi import APIRouter, Depends, Request, Response, status
from fastapi.responses import JSONResponse
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth.deps import CurrentUser, require_roles
from app.auth.schemas import (
    AuthTokensResponse,
    DeviceRegisterPayload,
    DeviceRegisterResponse,
    OtpRequestPayload,
    OtpRequestResponse,
    OtpVerifyPayload,
    RefreshPayload,
)
from app.auth.service import (
    ACCESS_TOKEN_TTL_SECONDS,
    SIMULATED_OTP_CODE,
    create_access_token,
    enforce_otp_phone_rate_limit,
    issue_refresh_token,
    resolve_member_by_phone,
    rotate_refresh_token,
    verify_otp_with_lockout,
)
from app.db import get_db
from app.errors import (
    AppError,
    check_app_version,
    lookup_idempotency,
    require_idempotency_key,
    store_idempotency,
)
from app.models import Device, Member

router = APIRouter(tags=["auth"])


@router.post("/v1/auth/otp/request", response_model=OtpRequestResponse)
async def request_otp(
    payload: OtpRequestPayload,
    request: Request,
) -> OtpRequestResponse:
    check_app_version(payload.app_version or request.headers.get("X-App-Version"))
    enforce_otp_phone_rate_limit(payload.phone_e164)
    return OtpRequestResponse(
        status="sent",
        phone_e164=payload.phone_e164,
        mode="Simulated",
        disclaimer="Simulated OTP (fixed demo code) — SMS not sent",
        demo_otp=SIMULATED_OTP_CODE,
        expires_in_seconds=300,
    )


@router.post("/v1/auth/otp/verify", response_model=AuthTokensResponse)
async def verify_otp(
    payload: OtpVerifyPayload,
    request: Request,
    db: Annotated[AsyncSession, Depends(get_db)],
) -> AuthTokensResponse:
    check_app_version(payload.app_version or request.headers.get("X-App-Version"))
    now_ms = int(time.time() * 1000)
    await verify_otp_with_lockout(
        db,
        phone_e164=payload.phone_e164,
        otp=payload.otp,
        now_ms=now_ms,
    )

    member = await resolve_member_by_phone(db, payload.phone_e164)
    if member is not None:
        profile_id = member.id
        group_id = member.group_id
        role = member.role
    else:
        profile_id = f"onboarding:{payload.phone_e164}"
        group_id = ""
        role = "onboarding"

    access_token = create_access_token(
        profile_id=profile_id,
        group_id=group_id,
        role=role,
        device_id=payload.device_id,
        phone_e164=payload.phone_e164,
    )
    refresh_token = await issue_refresh_token(
        db,
        profile_id=profile_id,
        group_id=group_id,
        device_id=payload.device_id,
        now_ms=now_ms,
    )
    await db.commit()
    return AuthTokensResponse(
        access_token=access_token,
        refresh_token=refresh_token,
        expires_in_seconds=ACCESS_TOKEN_TTL_SECONDS,
        profile_id=profile_id,
        group_id=group_id,
        role=role,
        device_id=payload.device_id,
    )


@router.post("/v1/auth/refresh", response_model=AuthTokensResponse)
async def refresh_auth_token(
    payload: RefreshPayload,
    request: Request,
    db: Annotated[AsyncSession, Depends(get_db)],
) -> AuthTokensResponse:
    check_app_version(payload.app_version or request.headers.get("X-App-Version"))
    now_ms = int(time.time() * 1000)
    old_row, next_refresh = await rotate_refresh_token(
        db,
        raw_token=payload.refresh_token,
        device_id=payload.device_id,
        now_ms=now_ms,
    )
    role = "onboarding"
    group_id = old_row.group_id
    effective_profile_id = old_row.profile_id
    phone_e164: str | None = None
    if old_row.profile_id.startswith("onboarding:"):
        phone_e164 = old_row.profile_id.removeprefix("onboarding:")
        member = await resolve_member_by_phone(db, phone_e164)
        if member is not None:
            role = member.role
            group_id = member.group_id
            effective_profile_id = member.id
    else:
        member = (
            await db.execute(select(Member).where(Member.id == old_row.profile_id))
        ).scalar_one_or_none()
        if member is None or not member.active or member.deleted_at is not None:
            raise AppError(
                code="MEMBER_INACTIVE",
                message="Member profile is inactive.",
                message_ta="உறுப்பினர் கணக்கு செயலில் இல்லை.",
                status_code=status.HTTP_401_UNAUTHORIZED,
            )
        role = member.role
        group_id = member.group_id

    access_token = create_access_token(
        profile_id=effective_profile_id,
        group_id=group_id,
        role=role,
        device_id=payload.device_id,
        phone_e164=phone_e164,
    )
    await db.commit()
    return AuthTokensResponse(
        access_token=access_token,
        refresh_token=next_refresh,
        expires_in_seconds=ACCESS_TOKEN_TTL_SECONDS,
        profile_id=effective_profile_id,
        group_id=group_id,
        role=role,
        device_id=payload.device_id,
    )


OnboardingOrMemberUser = Annotated[
    CurrentUser,
    Depends(require_roles("leader", "approver", "member", "onboarding", require_group=False)),
]


@router.post("/v1/devices/register", status_code=status.HTTP_201_CREATED)
async def register_device(
    payload: DeviceRegisterPayload,
    request: Request,
    db: Annotated[AsyncSession, Depends(get_db)],
    user: OnboardingOrMemberUser,
) -> Response:
    check_app_version(payload.app_version)
    idem_key = require_idempotency_key(request)
    route = "/v1/devices/register"
    cached = await lookup_idempotency(db, key=idem_key, route=route)
    if cached is not None:
        code, body = cached
        return JSONResponse(status_code=code, content=body)

    if payload.device_id != user.device_id:
        raise AppError(
            code="DEVICE_MISMATCH",
            message="device_id does not match authenticated token.",
            message_ta="சாதன அடையாளம் டோக்கனுடன் பொருந்தவில்லை.",
            status_code=status.HTTP_403_FORBIDDEN,
        )

    now_ms = int(time.time() * 1000)
    existing = (
        await db.execute(select(Device).where(Device.id == payload.device_id))
    ).scalar_one_or_none()
    if existing is None:
        device = Device(
            id=payload.device_id,
            group_id=user.group_id,
            profile_ids_json=json.dumps(payload.profile_ids),
            app_version=payload.app_version,
            last_seen_at=now_ms,
        )
        db.add(device)
    else:
        existing.group_id = user.group_id
        existing.profile_ids_json = json.dumps(payload.profile_ids)
        existing.app_version = payload.app_version
        existing.last_seen_at = now_ms

    response_model = DeviceRegisterResponse(
        device_id=payload.device_id,
        group_id=user.group_id,
        app_version=payload.app_version,
        profile_ids=payload.profile_ids,
        registered_at=now_ms,
    )
    body = response_model.model_dump()
    await store_idempotency(
        db,
        key=idem_key,
        route=route,
        status_code=status.HTTP_201_CREATED,
        payload=body,
    )
    await db.commit()
    return JSONResponse(status_code=status.HTTP_201_CREATED, content=body)
