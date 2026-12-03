import logging
import sys
from typing import Any

import structlog
from fastapi import FastAPI
from prometheus_client import Counter
from prometheus_fastapi_instrumentator import Instrumentator

_PII_KEYS = frozenset(
    {
        "phone",
        "phone_e164",
        "buyer_phone",
        "pin",
        "pin_hash",
        "otp",
        "code",
        "transcript",
        "intake_transcript",
        "voice_transcript",
        "access_token",
        "refresh_token",
        "token",
        "authorization",
        "password",
        "secret",
    }
)


def _redact_pii(
    _logger: Any,
    _method_name: str,
    event_dict: structlog.types.EventDict,
) -> structlog.types.EventDict:
    for key in list(event_dict.keys()):
        if key.lower() in _PII_KEYS:
            event_dict[key] = "[REDACTED]"
    return event_dict


def configure_logging() -> None:
    """Configure structlog for structured JSON logging (no PII/transcripts)."""
    structlog.configure(
        processors=[
            structlog.contextvars.merge_contextvars,
            _redact_pii,
            structlog.processors.add_log_level,
            structlog.processors.TimeStamper(fmt="iso", key="ts"),
            structlog.processors.StackInfoRenderer(),
            structlog.processors.format_exc_info,
            structlog.processors.JSONRenderer(),
        ],
        wrapper_class=structlog.make_filtering_bound_logger(logging.INFO),
        context_class=dict,
        logger_factory=structlog.PrintLoggerFactory(file=sys.stdout),
        cache_logger_on_first_use=True,
    )


def get_logger(name: str = "kuralvi") -> structlog.stdlib.BoundLogger:
    return structlog.get_logger(name)


SYNC_OPS_APPLIED_TOTAL = Counter(
    "sync_ops_applied_total",
    "Total sync operations processed by server",
    ["result"],
)

SYNC_STALE_REJECTIONS_TOTAL = Counter(
    "sync_stale_rejections_total",
    "Total sync operations rejected due to stale base_version",
)


def configure_metrics(app: FastAPI) -> None:
    """Attach Prometheus RED HTTP metrics and expose /metrics."""
    Instrumentator(
        should_group_status_codes=True,
        should_ignore_untemplated=True,
        excluded_handlers=["/metrics"],
    ).instrument(app).expose(app, endpoint="/metrics", include_in_schema=False)
