from __future__ import annotations

from dataclasses import dataclass

from app.domain.money import DomainError, DomainErrorCode, Err, Ok, Result


@dataclass(frozen=True)
class ReassignBehindMember:
    member_id: str
    allocated_units: int
    completed_units: int


@dataclass(frozen=True)
class ReassignDonor:
    member_id: str
    allocated_units: int
    completed_units: int
    capacity_left: int


@dataclass(frozen=True)
class ReassignMove:
    from_member_id: str
    to_member_id: str
    units: int


@dataclass(frozen=True)
class ReassignmentProposal:
    deficit: int
    moved_total: int
    unassigned_deficit: int
    partial: bool
    suggest_buyer_extension: bool
    moves: list[ReassignMove]
    new_allocations: dict[str, int]


def propose_reassignment(
    *,
    behind: ReassignBehindMember,
    donors: list[ReassignDonor],
    days_elapsed: int,
    days_remaining: int,
) -> Result[ReassignmentProposal]:
    """Greedy reassignment from behind member to donors with spare capacity (docs/03 §5.4)."""
    if (
        days_elapsed < 0
        or days_remaining < 0
        or behind.allocated_units < 0
        or behind.completed_units < 0
    ):
        return Err(
            DomainError(
                code=DomainErrorCode.VALIDATION,
                message="Reassignment inputs must be non-negative.",
            )
        )

    effective_elapsed = max(1, days_elapsed)
    remaining_behind = max(0, behind.allocated_units - behind.completed_units)
    expected_output = (behind.completed_units * days_remaining) // effective_elapsed
    deficit = max(0, remaining_behind - expected_output)

    donor_spares: list[tuple[int, str, ReassignDonor]] = []
    for d in donors:
        if d.member_id == behind.member_id:
            continue
        donor_remaining = max(0, d.allocated_units - d.completed_units)
        spare = max(0, d.capacity_left - donor_remaining)
        if spare > 0:
            donor_spares.append((spare, d.member_id, d))

    # Sort by spare descending, then member_id ascending for determinism
    donor_spares.sort(key=lambda item: (-item[0], item[1]))

    new_allocations: dict[str, int] = {behind.member_id: behind.allocated_units}
    for d in donors:
        new_allocations[d.member_id] = d.allocated_units

    moves: list[ReassignMove] = []
    to_move = deficit
    moved_total = 0

    for spare, donor_id, _donor in donor_spares:
        if to_move <= 0:
            break
        take = min(to_move, spare)
        if take > 0:
            moves.append(
                ReassignMove(
                    from_member_id=behind.member_id,
                    to_member_id=donor_id,
                    units=take,
                )
            )
            new_allocations[behind.member_id] -= take
            new_allocations[donor_id] += take
            to_move -= take
            moved_total += take

    unassigned_deficit = deficit - moved_total
    partial = unassigned_deficit > 0

    return Ok(
        ReassignmentProposal(
            deficit=deficit,
            moved_total=moved_total,
            unassigned_deficit=unassigned_deficit,
            partial=partial,
            suggest_buyer_extension=partial,
            moves=moves,
            new_allocations=new_allocations,
        )
    )
