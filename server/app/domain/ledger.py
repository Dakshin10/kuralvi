from __future__ import annotations

import hashlib
import json
from dataclasses import dataclass

from app.domain.money import (
    DomainError,
    DomainErrorCode,
    Err,
    Ok,
    Result,
    floor_to_rupee,
)


@dataclass(frozen=True)
class DeductionInput:
    type: str
    amount_paise: int
    approval_id: str | None


@dataclass(frozen=True)
class LedgerMemberInput:
    member_id: str
    name: str
    accepted_units: int
    allocated_units: int
    deductions: list[DeductionInput] = ()  # type: ignore[assignment]
    bonus_paise: int = 0


@dataclass(frozen=True)
class PayoutRule:
    rule_type: str
    rule_version: int
    rate_paise: int
    group_fund_pct: int = 0
    deductions_allowed: tuple[str, ...] = ("advance",)
    include_zero_unit_members: bool = False


@dataclass(frozen=True)
class LedgerLine:
    member_id: str | None
    kind: str
    units: int | None
    rate_paise: int | None
    amount_paise: int
    explanation_ta: str
    explanation_en: str


@dataclass(frozen=True)
class LedgerResult:
    pool_paise: int
    group_fund_paise: int
    leader_stipend_paise: int
    total_gross_paise: int
    total_net_paise: int
    residual_to_fund_paise: int
    rounding_paise: int
    rule_version: int
    lines: list[LedgerLine]


def _format_rupees(paise: int) -> str:
    rupees = paise // 100
    rem = paise % 100
    if rem == 0:
        return str(rupees)
    return f"{rupees}.{rem:02d}"


def compute_ledger(
    *,
    order_value_paise: int,
    materials_paise: int,
    other_expenses_paise: int,
    leader_stipend_paise: int,
    rule: PayoutRule,
    members: list[LedgerMemberInput],
) -> Result[LedgerResult]:
    """Deterministic ledger computation (docs/03 §6.2-6.3)."""
    if (
        order_value_paise < 0
        or materials_paise < 0
        or other_expenses_paise < 0
        or leader_stipend_paise < 0
        or rule.rate_paise < 0
        or rule.group_fund_pct < 0
        or rule.group_fund_pct >= 100
    ):
        return Err(
            DomainError(
                code=DomainErrorCode.VALIDATION,
                message="Ledger monetary inputs must be non-negative.",
            )
        )

    if rule.rule_type not in {"piece_rate", "pool_proportional"}:
        return Err(
            DomainError(
                code=DomainErrorCode.VALIDATION,
                message=f"Unsupported rule_type: {rule.rule_type}",
            )
        )

    group_fund_paise = (order_value_paise * rule.group_fund_pct) // 100
    pool_paise = (
        order_value_paise
        - materials_paise
        - other_expenses_paise
        - group_fund_paise
        - leader_stipend_paise
    )
    if pool_paise < 0:
        return Err(
            DomainError(
                code=DomainErrorCode.VALIDATION,
                message="Distributable pool cannot be negative.",
            )
        )

    total_accepted = sum(m.accepted_units for m in members)
    lines: list[LedgerLine] = []
    total_gross_paise = 0
    total_net_paise = 0

    for m in members:
        if m.accepted_units < 0 or m.bonus_paise < 0:
            return Err(
                DomainError(
                    code=DomainErrorCode.VALIDATION,
                    message="Accepted units and bonus must be non-negative.",
                )
            )
        for ded in m.deductions:
            if ded.amount_paise < 0:
                return Err(
                    DomainError(
                        code=DomainErrorCode.VALIDATION,
                        message="Deduction amount must be non-negative.",
                    )
                )
            if ded.type not in rule.deductions_allowed or not ded.approval_id:
                return Err(
                    DomainError(
                        code=DomainErrorCode.VALIDATION,
                        message="Deduction must be an allowed type with a valid approval_id.",
                    )
                )

        if rule.rule_type == "piece_rate":
            gross_i = m.accepted_units * rule.rate_paise
            rate_field: int | None = rule.rate_paise
        else:
            if total_accepted == 0:
                gross_i = 0
            else:
                exact_i = (pool_paise * m.accepted_units) // total_accepted
                gross_i = floor_to_rupee(exact_i)
            rate_field = None

        requested_ded = sum(d.amount_paise for d in m.deductions)
        applied_ded = min(requested_ded, gross_i + m.bonus_paise)
        net_i = max(0, gross_i - requested_ded + m.bonus_paise)

        total_gross_paise += gross_i
        total_net_paise += net_i

        include_member = (
            m.accepted_units > 0
            or m.bonus_paise > 0
            or applied_ded > 0
            or rule.include_zero_unit_members
        )
        if not include_member:
            continue

        rate_str = _format_rupees(rule.rate_paise) if rate_field is not None else "-"
        gross_str = _format_rupees(gross_i)
        ded_str = _format_rupees(applied_ded)
        net_str = _format_rupees(net_i)

        exp_ta = (
            f"நீங்கள் {m.accepted_units} பைகள் செய்தீர்கள். ஒரு பைக்கு ₹{rate_str}. "
            f"மொத்தம் ₹{gross_str}. முன்பணம் ₹{ded_str} கழிக்கப்பட்டது. உங்களுக்கு ₹{net_str}."
        )
        exp_en = (
            f"You made {m.accepted_units} bags. ₹{rate_str} per bag. "
            f"Total ₹{gross_str}. Advance ₹{ded_str} deducted. You get ₹{net_str}."
        )

        lines.append(
            LedgerLine(
                member_id=m.member_id,
                kind="earning",
                units=m.accepted_units,
                rate_paise=rate_field,
                amount_paise=gross_i,
                explanation_ta=exp_ta,
                explanation_en=exp_en,
            )
        )
        if applied_ded > 0:
            lines.append(
                LedgerLine(
                    member_id=m.member_id,
                    kind="deduction",
                    units=None,
                    rate_paise=None,
                    amount_paise=-applied_ded,
                    explanation_ta=f"அனுமதிக்கப்பட்ட கழிவு ₹{ded_str}.",
                    explanation_en=f"Approved deduction ₹{ded_str}.",
                )
            )
        if m.bonus_paise > 0:
            bonus_str = _format_rupees(m.bonus_paise)
            lines.append(
                LedgerLine(
                    member_id=m.member_id,
                    kind="bonus",
                    units=None,
                    rate_paise=None,
                    amount_paise=m.bonus_paise,
                    explanation_ta=f"ஊக்கத்தொகை ₹{bonus_str}.",
                    explanation_en=f"Bonus ₹{bonus_str}.",
                )
            )

    if total_gross_paise > pool_paise:
        return Err(
            DomainError(
                code=DomainErrorCode.VALIDATION,
                message="Total member gross exceeds distributable pool.",
            )
        )

    if rule.rule_type == "pool_proportional" and total_accepted > 0:
        rounding_paise = pool_paise - total_gross_paise
        residual_to_fund_paise = 0
        if rounding_paise > 0:
            rnd_str = _format_rupees(rounding_paise)
            lines.append(
                LedgerLine(
                    member_id=None,
                    kind="rounding",
                    units=None,
                    rate_paise=None,
                    amount_paise=rounding_paise,
                    explanation_ta=f"குழு நிதிக்கு முழுமையாக்கல் மீதி ₹{rnd_str}.",
                    explanation_en=f"Rounding to group fund ₹{rnd_str}.",
                )
            )
    else:
        rounding_paise = 0
        residual_to_fund_paise = pool_paise - total_gross_paise
        if residual_to_fund_paise > 0:
            res_str = _format_rupees(residual_to_fund_paise)
            lines.append(
                LedgerLine(
                    member_id=None,
                    kind="fund",
                    units=None,
                    rate_paise=None,
                    amount_paise=residual_to_fund_paise,
                    explanation_ta=f"குழு நிதி மீதி ₹{res_str}.",
                    explanation_en=f"Residual to group fund ₹{res_str}.",
                )
            )

    lines.sort(key=lambda ln: (ln.member_id is None, ln.member_id or "", ln.kind))

    return Ok(
        LedgerResult(
            pool_paise=pool_paise,
            group_fund_paise=group_fund_paise,
            leader_stipend_paise=leader_stipend_paise,
            total_gross_paise=total_gross_paise,
            total_net_paise=total_net_paise,
            residual_to_fund_paise=residual_to_fund_paise,
            rounding_paise=rounding_paise,
            rule_version=rule.rule_version,
            lines=lines,
        )
    )


def canonical_ledger_json(ledger: LedgerResult) -> str:
    """Canonical JSON (sorted keys, no whitespace) for cross-language ledger verification."""
    payload = {
        "group_fund_paise": ledger.group_fund_paise,
        "leader_stipend_paise": ledger.leader_stipend_paise,
        "lines": [
            {
                "amount_paise": line.amount_paise,
                "kind": line.kind,
                "member_id": line.member_id,
                "rate_paise": line.rate_paise,
                "units": line.units,
            }
            for line in ledger.lines
        ],
        "pool_paise": ledger.pool_paise,
        "residual_to_fund_paise": ledger.residual_to_fund_paise,
        "rounding_paise": ledger.rounding_paise,
        "rule_version": ledger.rule_version,
        "total_gross_paise": ledger.total_gross_paise,
        "total_net_paise": ledger.total_net_paise,
    }
    return json.dumps(payload, sort_keys=True, separators=(",", ":"), ensure_ascii=False)


def canonical_ledger_hash(ledger: LedgerResult) -> str:
    """SHA-256 hex digest of canonical_ledger_json."""
    return hashlib.sha256(canonical_ledger_json(ledger).encode("utf-8")).hexdigest()
