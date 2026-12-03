from __future__ import annotations

from dataclasses import dataclass, field
from enum import StrEnum
from typing import NoReturn


class Role(StrEnum):
    LEADER = "leader"
    MEMBER = "member"
    APPROVER = "approver"
    OPERATOR = "operator"


class OrderStatus(StrEnum):
    DRAFT = "draft"
    CONFIRMED = "confirmed"
    ALLOCATED = "allocated"
    IN_PROGRESS = "inProgress"
    COMPLETED = "completed"
    LEDGER_READY = "ledgerReady"
    APPROVED = "approved"
    PAID = "paid"
    CANCELLED = "cancelled"


class SyncState(StrEnum):
    SAVED_LOCALLY = "savedLocally"
    QUEUED = "queued"
    SYNCED = "synced"
    DELIVERED = "delivered"


class DomainErrorCode(StrEnum):
    INFEASIBLE = "INFEASIBLE"
    VALIDATION = "VALIDATION"
    STALE_VERSION = "STALE_VERSION"
    NOT_AUTHORISED = "NOT_AUTHORISED"
    LEDGER_MISMATCH = "LEDGER_MISMATCH"
    QUORUM_NOT_MET = "QUORUM_NOT_MET"


@dataclass(frozen=True)
class DomainError:
    code: DomainErrorCode
    message: str
    details: dict[str, int | str] = field(default_factory=dict)


@dataclass(frozen=True)
class Ok[T]:
    _value: T

    @property
    def is_ok(self) -> bool:
        return True

    @property
    def is_err(self) -> bool:
        return False

    @property
    def value(self) -> T:
        return self._value

    @property
    def error(self) -> NoReturn:
        raise AttributeError("Ok has no error")


@dataclass(frozen=True)
class Err:
    _error: DomainError

    @property
    def is_ok(self) -> bool:
        return False

    @property
    def is_err(self) -> bool:
        return True

    @property
    def value(self) -> NoReturn:
        raise AttributeError("Err has no value")

    @property
    def error(self) -> DomainError:
        return self._error


type Result[T] = Ok[T] | Err


def floor_to_rupee(paise: int) -> int:
    """Floor integer paise to whole integer rupees (100 paise)."""
    return (paise // 100) * 100


def ceil_to_rupee(paise: int) -> int:
    """Ceiling integer paise to whole integer rupees (100 paise)."""
    if paise >= 0:
        return ((paise + 99) // 100) * 100
    return (paise // 100) * 100


@dataclass(frozen=True, order=True)
class Paise:
    """Immutable integer-paise money value type. Rejects non-int values."""

    v: int

    def __post_init__(self) -> None:
        if isinstance(self.v, bool) or not isinstance(self.v, int):
            raise TypeError("Paise requires an integer value")

    @classmethod
    def from_rupees(cls, rupees: int) -> Paise:
        if isinstance(rupees, bool) or not isinstance(rupees, int):
            raise TypeError("Rupees must be an integer")
        return cls(rupees * 100)

    def __add__(self, other: Paise) -> Paise:
        return Paise(self.v + other.v)

    def __sub__(self, other: Paise) -> Paise:
        return Paise(self.v - other.v)

    def __mul__(self, factor: int) -> Paise:
        if isinstance(factor, bool) or not isinstance(factor, int):
            raise TypeError("Paise can only be multiplied by an integer")
        return Paise(self.v * factor)

    def __rmul__(self, factor: int) -> Paise:
        return self.__mul__(factor)
