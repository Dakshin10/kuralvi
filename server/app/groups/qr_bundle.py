from __future__ import annotations

import base64
import hashlib
import hmac
import json
import time
from typing import Any

from app.config import get_settings

MAX_QR_BUNDLE_BYTES = 1024
DEFAULT_QR_TTL_SECONDS = 7 * 24 * 60 * 60


def _b64url_encode(raw: bytes) -> str:
    return base64.urlsafe_b64encode(raw).decode("ascii").rstrip("=")


def _b64url_decode(encoded: str) -> bytes:
    padding = "=" * (-len(encoded) % 4)
    return base64.urlsafe_b64decode(encoded + padding)


def _sign_body(body_b64: str, secret: str) -> str:
    digest = hmac.new(
        secret.encode("utf-8"),
        body_b64.encode("ascii"),
        hashlib.sha256,
    ).digest()
    return _b64url_encode(digest[:16])


def build_offline_join_qr_bundle(
    *,
    group_id: str,
    group_name: str,
    language: str = "ta",
    ttl_seconds: int = DEFAULT_QR_TTL_SECONDS,
    now_s: int | None = None,
) -> str:
    """Create a compact HMAC-signed offline-join QR bundle (< 1024 bytes)."""
    settings = get_settings()
    issued_s = int(time.time()) if now_s is None else now_s
    payload: dict[str, Any] = {
        "v": 1,
        "gid": group_id,
        "gn": group_name[:80],
        "lang": language,
        "exp": issued_s + ttl_seconds,
    }
    raw_json = json.dumps(payload, separators=(",", ":"), sort_keys=True).encode("utf-8")
    body_b64 = _b64url_encode(raw_json)
    sig_b64 = _sign_body(body_b64, settings.jwt_secret)
    token = f"KV1.{body_b64}.{sig_b64}"
    if len(token.encode("utf-8")) > MAX_QR_BUNDLE_BYTES:
        raise ValueError("Offline-join QR bundle exceeded maximum 1024-byte limit")
    return token


def verify_offline_join_qr_bundle(
    token: str,
    *,
    now_s: int | None = None,
) -> dict[str, Any]:
    """Verify signature and expiry of a compact offline-join QR bundle."""
    settings = get_settings()
    parts = token.split(".")
    if len(parts) != 3 or parts[0] != "KV1":
        raise ValueError("Invalid offline-join QR bundle prefix")
    _, body_b64, sig_b64 = parts
    expected_sig = _sign_body(body_b64, settings.jwt_secret)
    if not hmac.compare_digest(sig_b64, expected_sig):
        raise ValueError("Invalid offline-join QR bundle signature")
    payload = json.loads(_b64url_decode(body_b64).decode("utf-8"))
    check_now = int(time.time()) if now_s is None else now_s
    if int(payload.get("exp", 0)) <= check_now:
        raise ValueError("Offline-join QR bundle expired")
    return dict(payload)
