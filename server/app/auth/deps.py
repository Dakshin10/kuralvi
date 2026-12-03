from __future__ import annotations

from collections.abc import Awaitable, Callable
from dataclasses import dataclass
from typing import Annotated

from fastapi import Depends, Header, status

from app.auth.service import decode_access_token
from app.errors import AppError

VALID_ROLES = frozenset({"member", "approver", "leader", "operator"})


@dataclass(frozen=True)
class CurrentUser:
    profile_id: str
    group_id: str
    role: str
    device_id: str
    phone_e164: str | None = None


async def get_current_user(
    authorization: Annotated[str | None, Header()] = None,
) -> CurrentUser:
    if not authorization or not authorization.lower().startswith("bearer "):
        raise AppError(
            code="AUTH_REQUIRED",
            message="Bearer access token is required.",
            message_ta="அங்கீகார டோக்கன் தேவை.",
            status_code=status.HTTP_401_UNAUTHORIZED,
        )
    token = authorization[7:].strip()
    if not token:
        raise AppError(
            code="AUTH_REQUIRED",
            message="Bearer access token is required.",
            message_ta="அங்கீகார டோக்கன் தேவை.",
            status_code=status.HTTP_401_UNAUTHORIZED,
        )
    claims = decode_access_token(token)
    phone = claims.get("phone_e164")
    return CurrentUser(
        profile_id=str(claims["sub"]),
        group_id=str(claims.get("group_id", "")),
        role=str(claims["role"]),
        device_id=str(claims["device_id"]),
        phone_e164=str(phone) if phone is not None else None,
    )


def require_roles(
    *allowed_roles: str,
    require_group: bool = True,
) -> Callable[[CurrentUser], Awaitable[CurrentUser]]:
    allowed = frozenset(allowed_roles)

    async def dependency(
        user: Annotated[CurrentUser, Depends(get_current_user)],
    ) -> CurrentUser:
        if user.role not in allowed:
            raise AppError(
                code="FORBIDDEN",
                message=f"Role '{user.role}' is not permitted for this action.",
                message_ta="இந்தச் செயலைச் செய்ய உங்களுக்கு அனுமதி இல்லை.",
                status_code=status.HTTP_403_FORBIDDEN,
                details={"role": user.role, "required": sorted(allowed)},
            )
        if require_group and not user.group_id:
            raise AppError(
                code="GROUP_REQUIRED",
                message="Caller is not bound to an SHG group yet.",
                message_ta="நீங்கள் இன்னும் எந்தக் குழுவிலும் இணைக்கப்படவில்லை.",
                status_code=status.HTTP_403_FORBIDDEN,
            )
        return user

    return dependency
