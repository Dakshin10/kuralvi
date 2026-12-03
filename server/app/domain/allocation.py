from __future__ import annotations

from dataclasses import dataclass

from app.domain.money import DomainError, DomainErrorCode, Err, Ok, Result


@dataclass(frozen=True)
class MemberCapacity:
    member_id: str
    name: str
    daily_rate_units: int
    available_days: int
    capacity_units: int
    recent_units: int = 0
    opted_in: bool = True


@dataclass(frozen=True)
class AllocationLine:
    member_id: str
    units: int
    reason_en: str


@dataclass(frozen=True)
class AllocationProposal:
    lines: list[AllocationLine]
    total_allocated: int


def check_capacity_feasible(
    *,
    members: list[MemberCapacity],
    quantity: int,
    safety_pct: int = 110,
) -> bool:
    """Feasible if sum(capacity_i) >= quantity * safety (default 110% = 1.1x)."""
    if quantity <= 0:
        return False
    total_capacity = sum(m.capacity_units for m in members if m.opted_in and m.capacity_units > 0)
    return total_capacity * 100 >= quantity * safety_pct


def propose_allocation(
    *,
    members: list[MemberCapacity],
    quantity: int,
    fairness_cap_bps: int = 1500,
) -> Result[AllocationProposal]:
    """Largest-remainder split with fairness cap & rotation tie-break (docs/03 §5.2)."""
    if quantity < 0 or fairness_cap_bps <= 0 or fairness_cap_bps > 10000:
        return Err(
            DomainError(
                code=DomainErrorCode.VALIDATION,
                message="Invalid allocation quantity or fairness cap.",
            )
        )

    if quantity == 0:
        return Ok(
            AllocationProposal(
                lines=[
                    AllocationLine(
                        member_id=m.member_id,
                        units=0,
                        reason_en=(
                            f"{m.name}: {m.daily_rate_units}/day x "
                            f"{m.available_days} days = {m.capacity_units}; given 0"
                        ),
                    )
                    for m in members
                ],
                total_allocated=0,
            )
        )

    eligible = [m for m in members if m.opted_in and m.capacity_units > 0]
    total_capacity = sum(m.capacity_units for m in eligible)
    if total_capacity == 0:
        return Err(
            DomainError(
                code=DomainErrorCode.INFEASIBLE,
                message="No eligible member capacity available.",
                details={"shortfall": quantity},
            )
        )

    max_fair = (fairness_cap_bps * quantity) // 10000
    caps = {m.member_id: min(m.capacity_units, max_fair) for m in eligible}
    feasible_total = sum(caps.values())
    if feasible_total < quantity:
        return Err(
            DomainError(
                code=DomainErrorCode.INFEASIBLE,
                message="Total capped capacity is below order quantity.",
                details={"shortfall": quantity - feasible_total},
            )
        )

    units: dict[str, int] = {}
    for m in eligible:
        raw_floor = (quantity * m.capacity_units) // total_capacity
        units[m.member_id] = min(raw_floor, caps[m.member_id])

    remaining = quantity - sum(units.values())
    while remaining > 0:
        candidates = [m for m in eligible if units[m.member_id] < caps[m.member_id]]
        best = max(
            candidates,
            key=lambda m: (
                quantity * m.capacity_units - units[m.member_id] * total_capacity,
                -m.recent_units,
            ),
        )
        # Re-select deterministically with explicit tuple comparison:
        best_rem = quantity * best.capacity_units - units[best.member_id] * total_capacity
        tied = [
            m
            for m in candidates
            if (quantity * m.capacity_units - units[m.member_id] * total_capacity) == best_rem
        ]
        chosen = min(tied, key=lambda m: (m.recent_units, m.member_id))
        units[chosen.member_id] += 1
        remaining -= 1

    lines = [
        AllocationLine(
            member_id=m.member_id,
            units=units[m.member_id],
            reason_en=(
                f"{m.name}: {m.daily_rate_units}/day x {m.available_days} days = "
                f"{m.capacity_units}; given {units[m.member_id]}"
            ),
        )
        for m in eligible
    ]
    return Ok(AllocationProposal(lines=lines, total_allocated=sum(line.units for line in lines)))
