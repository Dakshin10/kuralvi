from __future__ import annotations

from dataclasses import dataclass

from app.domain.money import DomainError, DomainErrorCode, Err, Ok, Result


@dataclass(frozen=True)
class MemberProgress:
    member_id: str
    allocated_units: int
    completed_units: int
    days_since_last_report: int


@dataclass(frozen=True)
class MemberForecast:
    member_id: str
    remaining_units: int
    eta_days: int | None
    days_late: int | None
    no_report_flag: bool
    at_risk: bool


@dataclass(frozen=True)
class OrderForecast:
    order_days_late: int
    alert_required: bool
    members: list[MemberForecast]


def forecast_order(
    *,
    members: list[MemberProgress],
    days_elapsed: int,
    days_remaining: int,
) -> Result[OrderForecast]:
    """Deterministic ETA & delay detection with 2-day no-report flag (docs/03 §5.3)."""
    if days_elapsed < 0 or days_remaining < 0:
        return Err(
            DomainError(
                code=DomainErrorCode.VALIDATION,
                message="Days elapsed and days remaining must be non-negative.",
            )
        )

    effective_elapsed = max(1, days_elapsed)
    forecasts: list[MemberForecast] = []
    max_late = 0
    alert_required = False

    for m in members:
        if m.allocated_units < 0 or m.completed_units < 0 or m.days_since_last_report < 0:
            return Err(
                DomainError(
                    code=DomainErrorCode.VALIDATION,
                    message="Progress values must be non-negative.",
                )
            )
        remaining = max(0, m.allocated_units - m.completed_units)
        no_report = remaining > 0 and m.days_since_last_report >= 2

        if remaining == 0:
            eta_days: int | None = 0
            days_late: int | None = 0
            at_risk = False
        elif m.completed_units == 0:
            eta_days = None
            days_late = None
            at_risk = no_report or days_remaining == 0
        else:
            # ceil(remaining / (completed / effective_elapsed))
            eta_days = (remaining * effective_elapsed + m.completed_units - 1) // m.completed_units
            days_late = max(0, eta_days - days_remaining)
            at_risk = days_late >= 1 or no_report
            if days_late > max_late:
                max_late = days_late

        if at_risk:
            alert_required = True

        forecasts.append(
            MemberForecast(
                member_id=m.member_id,
                remaining_units=remaining,
                eta_days=eta_days,
                days_late=days_late,
                no_report_flag=no_report,
                at_risk=at_risk,
            )
        )

    return Ok(
        OrderForecast(
            order_days_late=max_late,
            alert_required=alert_required,
            members=forecasts,
        )
    )
