from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True)
class QuorumResult:
    allowed: bool
    effective_acks: int
    required_acks: int
    missing: list[str]


def check_quorum(
    *,
    ledger_verified: bool,
    open_disputes: int,
    dispute_window_closed: bool,
    leader_id: str,
    leader_approved: bool,
    second_approver_id: str | None,
    second_approver_approved: bool,
    members_with_lines: int,
    acked_member_ids: list[str],
    disputing_member_ids: list[str],
) -> QuorumResult:
    """Group payout approval quorum gate (docs/03 §6.6)."""
    disputing_set = set(disputing_member_ids)
    effective_acks = len(set(acked_member_ids) - disputing_set)
    required_acks = (max(0, members_with_lines) + 1) // 2

    missing: list[str] = []
    if not ledger_verified:
        missing.append("ledger_not_verified")
    if open_disputes > 0 or len(disputing_set) > 0:
        missing.append("open_disputes")
    if not dispute_window_closed:
        missing.append("dispute_window_open")
    if not leader_approved:
        missing.append("leader_approval")
    second_ok = (
        second_approver_approved
        and second_approver_id is not None
        and second_approver_id != ""
        and second_approver_id != leader_id
    )
    if not second_ok:
        missing.append("second_approver")
    if effective_acks < required_acks:
        missing.append("member_acks")

    return QuorumResult(
        allowed=len(missing) == 0,
        effective_acks=effective_acks,
        required_acks=required_acks,
        missing=missing,
    )
