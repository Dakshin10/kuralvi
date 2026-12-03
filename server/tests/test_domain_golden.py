from __future__ import annotations

import json
from pathlib import Path

import pytest

from app.domain.allocation import MemberCapacity, propose_allocation
from app.domain.costing import BomLine, cost_order
from app.domain.forecast import MemberProgress, forecast_order
from app.domain.ledger import (
    DeductionInput,
    LedgerMemberInput,
    PayoutRule,
    canonical_ledger_hash,
    canonical_ledger_json,
    compute_ledger,
)
from app.domain.money import DomainErrorCode
from app.domain.quorum import check_quorum
from app.domain.reassignment import (
    ReassignBehindMember,
    ReassignDonor,
    propose_reassignment,
)

GOLDEN_DIR = Path(__file__).resolve().parents[2] / "shared" / "fixtures" / "golden"


def _load(name: str) -> dict:
    return json.loads((GOLDEN_DIR / name).read_text(encoding="utf-8"))


@pytest.mark.parametrize("filename", ["cost_01.json", "cost_02.json", "cost_03.json"])
def test_golden_costing(filename: str) -> None:
    fx = _load(filename)
    inp = fx["input"]
    bom = [
        BomLine(
            item=b["item"],
            qty_per_unit_milli=b["qty_per_unit_milli"],
            unit_price_paise=b["unit_price_paise"],
        )
        for b in inp["bom_lines"]
    ]
    res = cost_order(
        order_value_paise=inp["order_value_paise"],
        quantity=inp["quantity"],
        bom_lines=bom,
        rate_paise_per_unit=inp["rate_paise_per_unit"],
        other_fixed_paise=inp["other_fixed_paise"],
        group_fund_pct=inp["group_fund_pct"],
        min_margin_pct=inp["min_margin_pct"],
        target_margin_pct=inp["target_margin_pct"],
    )
    exp = fx["expected"]
    if not exp["ok"]:
        assert res.is_err
        assert res.error.code.value == exp["error_code"]
        return

    assert res.is_ok
    val = res.value
    ev = exp["value"]
    assert val.unit_material_paise == ev["unit_material_paise"]
    assert val.labour_per_unit_paise == ev["labour_per_unit_paise"]
    assert val.overhead_per_unit_paise == ev["overhead_per_unit_paise"]
    assert val.group_fund_per_unit_paise == ev["group_fund_per_unit_paise"]
    assert val.unit_cost_paise == ev["unit_cost_paise"]
    assert val.offered_per_unit_paise == ev["offered_per_unit_paise"]
    assert val.margin_per_unit_paise == ev["margin_per_unit_paise"]
    assert val.total_cost_paise == ev["total_cost_paise"]
    assert val.shortfall_paise == ev["shortfall_paise"]
    assert val.status.value == ev["status"]
    assert val.suggested_price_per_unit_paise == ev["suggested_price_per_unit_paise"]


@pytest.mark.parametrize(
    "filename",
    ["alloc_01.json", "alloc_02.json", "alloc_03.json", "alloc_04.json", "alloc_05.json"],
)
def test_golden_allocation(filename: str) -> None:
    fx = _load(filename)
    inp = fx["input"]
    members = [
        MemberCapacity(
            member_id=m["member_id"],
            name=m["name"],
            daily_rate_units=m["daily_rate_units"],
            available_days=m["available_days"],
            capacity_units=m["capacity_units"],
            recent_units=m["recent_units"],
            opted_in=m["opted_in"],
        )
        for m in inp["members"]
    ]
    res = propose_allocation(
        members=members,
        quantity=inp["quantity"],
        fairness_cap_bps=inp["fairness_cap_bps"],
    )
    exp = fx["expected"]
    if not exp["ok"]:
        assert res.is_err
        assert res.error.code.value == exp["error_code"]
        assert res.error.details["shortfall"] == exp["shortfall"]
        return

    assert res.is_ok
    prop = res.value
    assert prop.total_allocated == exp["total_allocated"]
    actual = {line.member_id: line.units for line in prop.lines}
    assert actual == exp["allocations"]


@pytest.mark.parametrize("filename", ["forecast_01.json", "forecast_02.json"])
def test_golden_forecast(filename: str) -> None:
    fx = _load(filename)
    inp = fx["input"]
    members = [
        MemberProgress(
            member_id=m["member_id"],
            allocated_units=m["allocated_units"],
            completed_units=m["completed_units"],
            days_since_last_report=m["days_since_last_report"],
        )
        for m in inp["members"]
    ]
    res = forecast_order(
        members=members,
        days_elapsed=inp["days_elapsed"],
        days_remaining=inp["days_remaining"],
    )
    assert res.is_ok
    val = res.value
    exp = fx["expected"]
    assert val.order_days_late == exp["order_days_late"]
    assert val.alert_required == exp["alert_required"]
    for actual_m, exp_m in zip(val.members, exp["members"], strict=True):
        assert actual_m.member_id == exp_m["member_id"]
        assert actual_m.remaining_units == exp_m["remaining_units"]
        assert actual_m.eta_days == exp_m["eta_days"]
        assert actual_m.days_late == exp_m["days_late"]
        assert actual_m.no_report_flag == exp_m["no_report_flag"]
        assert actual_m.at_risk == exp_m["at_risk"]


@pytest.mark.parametrize("filename", ["reassign_01.json", "reassign_02.json", "reassign_03.json"])
def test_golden_reassignment(filename: str) -> None:
    fx = _load(filename)
    inp = fx["input"]
    b = inp["behind_member"]
    behind = ReassignBehindMember(
        member_id=b["member_id"],
        allocated_units=b["allocated_units"],
        completed_units=b["completed_units"],
    )
    donors = [
        ReassignDonor(
            member_id=d["member_id"],
            allocated_units=d["allocated_units"],
            completed_units=d["completed_units"],
            capacity_left=d["capacity_left"],
        )
        for d in inp["donors"]
    ]
    res = propose_reassignment(
        behind=behind,
        donors=donors,
        days_elapsed=inp["days_elapsed"],
        days_remaining=inp["days_remaining"],
    )
    assert res.is_ok
    val = res.value
    exp = fx["expected"]
    assert val.deficit == exp["deficit"]
    assert val.moved_total == exp["moved_total"]
    assert val.unassigned_deficit == exp["unassigned_deficit"]
    assert val.partial == exp["partial"]
    assert val.suggest_buyer_extension == exp["suggest_buyer_extension"]
    assert [
        {"from_member_id": m.from_member_id, "to_member_id": m.to_member_id, "units": m.units}
        for m in val.moves
    ] == exp["moves"]
    assert val.new_allocations == exp["new_allocations"]
    assert sum(val.new_allocations.values()) == exp["total_allocated_after"]


@pytest.mark.parametrize("filename", ["quorum_01.json", "quorum_02.json", "quorum_03.json"])
def test_golden_quorum(filename: str) -> None:
    fx = _load(filename)
    inp = fx["input"]
    res = check_quorum(
        ledger_verified=inp["ledger_verified"],
        open_disputes=inp["open_disputes"],
        dispute_window_closed=inp["dispute_window_closed"],
        leader_id=inp["leader_id"],
        leader_approved=inp["leader_approved"],
        second_approver_id=inp["second_approver_id"],
        second_approver_approved=inp["second_approver_approved"],
        members_with_lines=inp["members_with_lines"],
        acked_member_ids=inp["acked_member_ids"],
        disputing_member_ids=inp["disputing_member_ids"],
    )
    exp = fx["expected"]
    assert res.allowed == exp["allowed"]
    assert res.effective_acks == exp["effective_acks"]
    assert res.required_acks == exp["required_acks"]
    assert res.missing == exp["missing"]


@pytest.mark.parametrize(
    "filename",
    [
        "ledger_01.json",
        "ledger_02.json",
        "ledger_03.json",
        "ledger_04.json",
        "ledger_05.json",
        "ledger_06.json",
        "ledger_07.json",
        "ledger_08.json",
    ],
)
def test_golden_ledger(filename: str) -> None:
    fx = _load(filename)
    inp = fx["input"]
    r = inp["rule"]
    rule = PayoutRule(
        rule_type=r["rule_type"],
        rule_version=r["rule_version"],
        rate_paise=r["rate_paise"],
        group_fund_pct=r["group_fund_pct"],
        deductions_allowed=tuple(r["deductions_allowed"]),
        include_zero_unit_members=r["include_zero_unit_members"],
    )
    members = [
        LedgerMemberInput(
            member_id=m["member_id"],
            name=m["name"],
            accepted_units=m["accepted_units"],
            allocated_units=m["allocated_units"],
            deductions=[
                DeductionInput(
                    type=d["type"],
                    amount_paise=d["amount_paise"],
                    approval_id=d["approval_id"],
                )
                for d in m["deductions"]
            ],
            bonus_paise=m["bonus_paise"],
        )
        for m in inp["members"]
    ]
    res = compute_ledger(
        order_value_paise=inp["order_value_paise"],
        materials_paise=inp["materials_paise"],
        other_expenses_paise=inp["other_expenses_paise"],
        leader_stipend_paise=inp["leader_stipend_paise"],
        rule=rule,
        members=members,
    )
    exp = fx["expected"]
    assert res.is_ok
    val = res.value
    assert val.pool_paise == exp["pool_paise"]
    assert val.group_fund_paise == exp["group_fund_paise"]
    assert val.leader_stipend_paise == exp["leader_stipend_paise"]
    assert val.total_gross_paise == exp["total_gross_paise"]
    assert val.total_net_paise == exp["total_net_paise"]
    assert val.residual_to_fund_paise == exp["residual_to_fund_paise"]
    assert val.rounding_paise == exp["rounding_paise"]

    actual_lines = [
        {
            "member_id": line.member_id,
            "kind": line.kind,
            "units": line.units,
            "rate_paise": line.rate_paise,
            "amount_paise": line.amount_paise,
        }
        for line in val.lines
    ]
    assert actual_lines == exp["lines"]
    # Pool reconciliation invariant
    pool_side = sum(
        line.amount_paise for line in val.lines if line.kind in {"earning", "fund", "rounding"}
    )
    assert pool_side == val.pool_paise

    if "canonical_json" in exp:
        assert canonical_ledger_json(val) == exp["canonical_json"]
    if "canonical_hash" in exp:
        assert canonical_ledger_hash(val) == exp["canonical_hash"]


def test_deduction_without_approval_id_rejected() -> None:
    rule = PayoutRule(
        rule_type="piece_rate",
        rule_version=1,
        rate_paise=7000,
        group_fund_pct=0,
        deductions_allowed=("advance",),
    )
    members = [
        LedgerMemberInput(
            member_id="mem_meena",
            name="Meena",
            accepted_units=10,
            allocated_units=10,
            deductions=[DeductionInput(type="advance", amount_paise=10000, approval_id=None)],
        )
    ]
    res = compute_ledger(
        order_value_paise=100000,
        materials_paise=20000,
        other_expenses_paise=10000,
        leader_stipend_paise=0,
        rule=rule,
        members=members,
    )
    assert res.is_err
    assert res.error.code == DomainErrorCode.VALIDATION
