from __future__ import annotations

import secrets
import time
import uuid
from collections import defaultdict, deque
from datetime import UTC, datetime, timedelta

import jwt
from argon2 import PasswordHasher
from argon2.exceptions import VerifyMismatchError
from fastapi import status
from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.config import get_settings
from app.errors import AppError
from app.models import Member, OtpChallenge, RefreshToken

SIMULATED_OTP_CODE = "123456"
ACCESS_TOKEN_TTL_SECONDS = 30 * 60
REFRESH_TOKEN_TTL_SECONDS = 30 * 24 * 60 * 60
OTP_MAX_FAILED_ATTEMPTS = 3
OTP_LOCKOUT_MS = 30 * 1000
OTP_RATE_LIMIT_PER_HOUR = 5
OTP_RATE_WINDOW_SECONDS = 3600

_password_hasher = PasswordHasher(time_cost=2, memory_cost=19456, parallelism=1)
_otp_request_windows: dict[str, deque[float]] = defaultdict(deque)


def reset_otp_rate_limits() -> None:
    """Clear in-memory OTP per-phone sliding windows (intended for test isolation)."""
    _otp_request_windows.clear()


def enforce_otp_phone_rate_limit(phone_e164: str, *, now_monotonic: float | None = None) -> None:
    now = time.monotonic() if now_monotonic is None else now_monotonic
    cutoff = now - OTP_RATE_WINDOW_SECONDS
    window = _otp_request_windows[phone_e164]
    while window and window[0] < cutoff:
        window.popleft()
    if len(window) >= OTP_RATE_LIMIT_PER_HOUR:
        raise AppError(
            code="RATE_LIMITED",
            message="Too many OTP requests for this phone number. Try again later.",
            message_ta="இந்த எண்ணிற்கு அதிக OTP முயற்சிகள். ஒரு மணி நேரம் கழித்து முயற்சிக்கவும்.",
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            details={"limit_per_hour": OTP_RATE_LIMIT_PER_HOUR},
            retryable=True,
        )
    window.append(now)


def create_access_token(
    *,
    profile_id: str,
    group_id: str,
    role: str,
    device_id: str,
    phone_e164: str | None = None,
    ttl_seconds: int = ACCESS_TOKEN_TTL_SECONDS,
) -> str:
    settings = get_settings()
    now = datetime.now(tz=UTC)
    payload: dict[str, object] = {
        "iss": "kuralvi-server",
        "sub": profile_id,
        "group_id": group_id,
        "role": role,
        "device_id": device_id,
        "jti": uuid.uuid4().hex,
        "iat": int(now.timestamp()),
        "exp": int((now + timedelta(seconds=ttl_seconds)).timestamp()),
    }
    if phone_e164 is not None:
        payload["phone_e164"] = phone_e164
    return jwt.encode(payload, settings.jwt_secret, algorithm="HS256")


def decode_access_token(token: str) -> dict[str, object]:
    settings = get_settings()
    try:
        decoded = jwt.decode(
            token,
            settings.jwt_secret,
            algorithms=["HS256"],
            issuer="kuralvi-server",
        )
        return dict(decoded)
    except jwt.ExpiredSignatureError as exc:
        raise AppError(
            code="TOKEN_EXPIRED",
            message="Access token expired.",
            message_ta="அமர்வு காலாவதியானது. மீண்டும் உள்நுழையவும்.",
            status_code=status.HTTP_401_UNAUTHORIZED,
        ) from exc
    except jwt.InvalidTokenError as exc:
        raise AppError(
            code="INVALID_TOKEN",
            message="Invalid access token.",
            message_ta="தவறான அங்கீகார டோக்கன்.",
            status_code=status.HTTP_401_UNAUTHORIZED,
        ) from exc


async def issue_refresh_token(
    db: AsyncSession,
    *,
    profile_id: str,
    group_id: str,
    device_id: str,
    now_ms: int,
) -> str:
    token_id = f"rt_{uuid.uuid4().hex[:24]}"
    secret_part = secrets.token_urlsafe(32)
    raw_token = f"{token_id}.{secret_part}"
    token_hash = _password_hasher.hash(raw_token)
    row = RefreshToken(
        id=token_id,
        group_id=group_id,
        profile_id=profile_id,
        device_id=device_id,
        token_hash=token_hash,
        revoked=False,
        expires_at=now_ms + REFRESH_TOKEN_TTL_SECONDS * 1000,
        created_at=now_ms,
    )
    db.add(row)
    return raw_token


async def rotate_refresh_token(
    db: AsyncSession,
    *,
    raw_token: str,
    device_id: str,
    now_ms: int,
) -> tuple[RefreshToken, str]:
    token_id, _, _ = raw_token.partition(".")
    if not token_id:
        raise AppError(
            code="INVALID_REFRESH_TOKEN",
            message="Malformed refresh token.",
            message_ta="புதுப்பிப்பு டோக்கன் தவறானது.",
            status_code=status.HTTP_401_UNAUTHORIZED,
        )
    row = (
        await db.execute(select(RefreshToken).where(RefreshToken.id == token_id))
    ).scalar_one_or_none()
    if row is None:
        raise AppError(
            code="INVALID_REFRESH_TOKEN",
            message="Refresh token not found.",
            message_ta="புதுப்பிப்பு டோக்கன் காணப்படவில்லை.",
            status_code=status.HTTP_401_UNAUTHORIZED,
        )
    if row.device_id != device_id:
        raise AppError(
            code="DEVICE_MISMATCH",
            message="Refresh token does not belong to this device.",
            message_ta="இந்தச் சாதனத்திற்கு புதுப்பிப்பு டோக்கன் பொருந்தவில்லை.",
            status_code=status.HTTP_401_UNAUTHORIZED,
        )
    if row.revoked:
        # Token reuse indicates theft/replay: revoke all device sessions for this profile.
        await db.execute(
            update(RefreshToken)
            .where(
                RefreshToken.profile_id == row.profile_id,
                RefreshToken.device_id == device_id,
            )
            .values(revoked=True)
        )
        await db.commit()
        raise AppError(
            code="REFRESH_TOKEN_REUSED",
            message="Refresh token reuse detected. Please log in again.",
            message_ta="பாதுகாப்புக் காரணத்தால் அமர்வு ரத்து செய்யப்பட்டது. மீண்டும் உள்நுழையவும்.",
            status_code=status.HTTP_401_UNAUTHORIZED,
        )
    if row.expires_at <= now_ms:
        raise AppError(
            code="REFRESH_TOKEN_EXPIRED",
            message="Refresh token expired.",
            message_ta="புதுப்பிப்பு டோக்கன் காலாவதியானது. மீண்டும் உள்நுழையவும்.",
            status_code=status.HTTP_401_UNAUTHORIZED,
        )
    try:
        _password_hasher.verify(row.token_hash, raw_token)
    except VerifyMismatchError as exc:
        raise AppError(
            code="INVALID_REFRESH_TOKEN",
            message="Invalid refresh token.",
            message_ta="தவறான புதுப்பிப்பு டோக்கன்.",
            status_code=status.HTTP_401_UNAUTHORIZED,
        ) from exc

    row.revoked = True
    next_raw = await issue_refresh_token(
        db,
        profile_id=row.profile_id,
        group_id=row.group_id,
        device_id=device_id,
        now_ms=now_ms,
    )
    return row, next_raw


async def verify_otp_with_lockout(
    db: AsyncSession,
    *,
    phone_e164: str,
    otp: str,
    now_ms: int,
) -> None:
    challenge = (
        await db.execute(select(OtpChallenge).where(OtpChallenge.phone_e164 == phone_e164))
    ).scalar_one_or_none()
    if challenge is None:
        challenge = OtpChallenge(
            phone_e164=phone_e164,
            failed_attempts=0,
            locked_until_ms=None,
            updated_at=now_ms,
        )
        db.add(challenge)

    if challenge.locked_until_ms is not None and challenge.locked_until_ms > now_ms:
        retry_after_s = max(1, (challenge.locked_until_ms - now_ms + 999) // 1000)
        raise AppError(
            code="OTP_LOCKED",
            message=f"Too many failed attempts. Locked for {retry_after_s}s.",
            message_ta=f"தவறான முயற்சிகள் அதிகம். {retry_after_s} விநாடிகள் கழித்து முயற்சிக்கவும்.",
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            details={"retry_after_seconds": retry_after_s},
            retryable=True,
        )

    settings = get_settings()
    if settings.otp_mode != "simulated":
        raise AppError(
            code="OTP_PROVIDER_UNCONFIGURED",
            message="Real SMS OTP provider is not configured in free-tier mode.",
            message_ta="உண்மையான SMS OTP சேவை இயக்கப்படவில்லை.",
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
        )

    if not secrets.compare_digest(otp.strip(), SIMULATED_OTP_CODE):
        challenge.failed_attempts += 1
        challenge.updated_at = now_ms
        if challenge.failed_attempts >= OTP_MAX_FAILED_ATTEMPTS:
            challenge.locked_until_ms = now_ms + OTP_LOCKOUT_MS
            await db.commit()
            raise AppError(
                code="OTP_LOCKED",
                message="Too many invalid OTP attempts. Locked for 30 seconds.",
                message_ta="3 தவறான முயற்சிகள். 30 விநாடிகள் கழித்து முயற்சிக்கவும்.",
                status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                details={"retry_after_seconds": 30},
                retryable=True,
            )
        await db.commit()
        remaining = OTP_MAX_FAILED_ATTEMPTS - challenge.failed_attempts
        raise AppError(
            code="INVALID_OTP",
            message=f"Invalid OTP. {remaining} attempts remaining.",
            message_ta=f"தவறான OTP. இன்னும் {remaining} வாய்ப்புகள் உள்ளன.",
            status_code=status.HTTP_401_UNAUTHORIZED,
            details={"attempts_remaining": remaining},
        )

    challenge.failed_attempts = 0
    challenge.locked_until_ms = None
    challenge.updated_at = now_ms


async def resolve_member_by_phone(db: AsyncSession, phone_e164: str) -> Member | None:
    stmt = (
        select(Member)
        .where(
            Member.phone_e164 == phone_e164,
            Member.active.is_(True),
            Member.deleted_at.is_(None),
        )
        .order_by(Member.created_at.desc())
        .limit(1)
    )
    return (await db.execute(stmt)).scalar_one_or_none()
