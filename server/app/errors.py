from __future__ import annotations

import json
import re
import time
import uuid
from typing import Any

from fastapi import FastAPI, HTTPException, Request, status
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from slowapi.errors import RateLimitExceeded
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models import IdempotencyRecord

MIN_APP_VERSION = (0, 1, 0)
MIN_APP_VERSION_STR = "0.1.0"
_SEMVER_RE = re.compile(r"^(\d+)\.(\d+)\.(\d+)(?:[-+].*)?$")


class AppError(Exception):
    """Domain/API error rendered in the bilingual Kuralvi error envelope (docs/05 §2)."""

    def __init__(
        self,
        *,
        code: str,
        message: str,
        message_ta: str,
        status_code: int = status.HTTP_400_BAD_REQUEST,
        details: dict[str, Any] | None = None,
        retryable: bool = False,
    ) -> None:
        super().__init__(message)
        self.code = code
        self.message = message
        self.message_ta = message_ta
        self.status_code = status_code
        self.details = details or {}
        self.retryable = retryable


def get_request_id(request: Request) -> str:
    req_id = getattr(request.state, "request_id", None)
    if isinstance(req_id, str) and req_id:
        return req_id
    header_id = request.headers.get("X-Request-Id")
    if header_id:
        return header_id
    return f"req_{uuid.uuid4().hex[:12]}"


def make_error_body(
    request: Request,
    *,
    code: str,
    message: str,
    message_ta: str,
    details: dict[str, Any] | None = None,
    retryable: bool = False,
) -> dict[str, Any]:
    return {
        "error": {
            "code": code,
            "message": message,
            "message_ta": message_ta,
            "details": details or {},
            "retryable": retryable,
            "request_id": get_request_id(request),
        }
    }


def register_exception_handlers(app: FastAPI) -> None:
    @app.exception_handler(AppError)
    async def handle_app_error(request: Request, exc: AppError) -> JSONResponse:
        return JSONResponse(
            status_code=exc.status_code,
            content=make_error_body(
                request,
                code=exc.code,
                message=exc.message,
                message_ta=exc.message_ta,
                details=exc.details,
                retryable=exc.retryable,
            ),
        )

    @app.exception_handler(HTTPException)
    async def handle_http_exception(request: Request, exc: HTTPException) -> JSONResponse:
        detail = exc.detail if isinstance(exc.detail, str) else "Request failed"
        return JSONResponse(
            status_code=exc.status_code,
            content=make_error_body(
                request,
                code=f"HTTP_{exc.status_code}",
                message=detail,
                message_ta="கோரிக்கையை நிறைவேற்ற முடியவில்லை. மீண்டும் முயற்சிக்கவும்.",
                details={},
                retryable=exc.status_code >= 500,
            ),
        )

    @app.exception_handler(RequestValidationError)
    async def handle_validation_error(
        request: Request,
        exc: RequestValidationError,
    ) -> JSONResponse:
        return JSONResponse(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            content=make_error_body(
                request,
                code="VALIDATION_ERROR",
                message="Invalid request payload.",
                message_ta="உள்ளீட்டுத் தரவு தவறானது. சரிபார்க்கவும்.",
                details={"errors": exc.errors()},
                retryable=False,
            ),
        )

    @app.exception_handler(RateLimitExceeded)
    async def handle_rate_limit(request: Request, exc: RateLimitExceeded) -> JSONResponse:
        return JSONResponse(
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            content=make_error_body(
                request,
                code="RATE_LIMITED",
                message=f"Rate limit exceeded: {exc.detail}",
                message_ta="அதிக முயற்சிகள். சற்று நேரம் கழித்து மீண்டும் முயற்சிக்கவும்.",
                details={},
                retryable=True,
            ),
        )


def parse_semver(version: str) -> tuple[int, int, int] | None:
    match = _SEMVER_RE.match(version.strip())
    if match is None:
        return None
    return (int(match.group(1)), int(match.group(2)), int(match.group(3)))


def check_app_version(app_version: str | None) -> None:
    """Enforce minimum supported mobile app version (docs/17 §3)."""
    if app_version is None or not app_version.strip():
        return
    parsed = parse_semver(app_version)
    if parsed is None:
        raise AppError(
            code="INVALID_APP_VERSION",
            message=f"Unrecognized app_version '{app_version}'.",
            message_ta="செயலி பதிப்பு எண் தவறானது.",
            status_code=status.HTTP_400_BAD_REQUEST,
            details={"app_version": app_version},
        )
    if parsed < MIN_APP_VERSION:
        raise AppError(
            code="UPGRADE_REQUIRED",
            message=(
                f"App version {app_version} is outdated. Please upgrade to "
                f"{MIN_APP_VERSION_STR} or newer."
            ),
            message_ta=(
                f"உங்கள் செயலி பதிப்பு ({app_version}) பழையது. "
                f"{MIN_APP_VERSION_STR} அல்லது புதிய பதிப்பிற்கு மேம்படுத்தவும்."
            ),
            status_code=status.HTTP_426_UPGRADE_REQUIRED,
            details={"min_version": MIN_APP_VERSION_STR, "received": app_version},
        )


def require_idempotency_key(request: Request) -> str:
    """Require non-empty Idempotency-Key header on non-sync POST endpoints (docs/05 §1)."""
    key = request.headers.get("Idempotency-Key", "").strip()
    if not key:
        raise AppError(
            code="IDEMPOTENCY_KEY_REQUIRED",
            message="Idempotency-Key header is required for this endpoint.",
            message_ta="இந்த கோரிக்கைக்கு Idempotency-Key தலைப்பு அவசியம்.",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
        )
    return key


async def lookup_idempotency(
    db: AsyncSession,
    *,
    key: str,
    route: str,
) -> tuple[int, dict[str, Any]] | None:
    stmt = select(IdempotencyRecord).where(IdempotencyRecord.key == key)
    row = (await db.execute(stmt)).scalar_one_or_none()
    if row is None:
        return None
    if row.route != route:
        raise AppError(
            code="IDEMPOTENCY_KEY_CONFLICT",
            message="Idempotency-Key was already used for a different route.",
            message_ta="இந்த Idempotency-Key வேறு செயல்பாட்டிற்கு ஏற்கனவே பயன்படுத்தப்பட்டது.",
            status_code=status.HTTP_409_CONFLICT,
            details={"route": route},
        )
    return row.status_code, json.loads(row.response_json)


async def store_idempotency(
    db: AsyncSession,
    *,
    key: str,
    route: str,
    status_code: int,
    payload: dict[str, Any],
) -> None:
    record = IdempotencyRecord(
        key=key,
        route=route,
        status_code=status_code,
        response_json=json.dumps(payload, separators=(",", ":"), sort_keys=True),
        created_at=int(time.time() * 1000),
    )
    db.add(record)
