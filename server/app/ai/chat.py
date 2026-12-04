"""Re-export coordinator chat service per docs/27 §2."""

from app.ai.coordinator import (
    STATIC_COORDINATOR_MESSAGE_EN,
    STATIC_COORDINATOR_MESSAGE_TA,
    CoordinatorService,
)

__all__ = [
    "CoordinatorService",
    "STATIC_COORDINATOR_MESSAGE_EN",
    "STATIC_COORDINATOR_MESSAGE_TA",
]
