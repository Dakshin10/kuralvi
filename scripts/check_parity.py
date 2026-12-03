#!/usr/bin/env python3
"""Verify byte-for-byte parity between Dart (kuralvi_domain) and Python (server/app/domain)."""

from __future__ import annotations

import json
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "server"))

from app.domain.allocation import MemberCapacity, propose_allocation  # noqa: E402
from app.domain.costing import BomLine, cost_order  # noqa: E402
from app.domain.forecast import MemberProgress, forecast_order  # noqa: E402
from app.domain.ledger import (  # noqa: E402
    DeductionInput,
    LedgerMemberInput,
    PayoutRule,
    canonical_ledger_hash,
    canonical_ledger_json,
    compute_ledger,
)
from app.domain.quorum import check_quorum  # noqa: E402
from app.domain.reassignment import (  # noqa: E402
    ReassignBehindMember,
    ReassignDonor,
    propose_reassignment,
)

GOLDEN_DIR = ROOT / "shared" / "fixtures" / "golden"


def run_python_fixtures() -> dict[str, object]:
    outputs: dict[str, object] = {}
    for path in sorted(GOLDEN_DIR.glob("*.json")):
        name = path.name
        fx = json.loads(path.read_text(encoding="utf-8"))
        inp = fx["input"]

        if name.startswith("cost_"):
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
            if res.is_err:
                outputs[name] = {"ok": False, "error_code": res.error.code.value}
            else:
                v = res.value
                outputs[name] = {
                    "ok": True,
                    "group_fund_per_unit_paise": v.group_fund_per_unit_paise,
                    "labour_per_unit_paise": v.labour_per_unit_paise,
                    "margin_per_unit_paise": v.margin_per_unit_paise,
                    "offered_per_unit_paise": v.offered_per_unit_paise,
                    "overhead_per_unit_paise": v.overhead_per_unit_paise,
                    "shortfall_paise": v.shortfall_paise,
                    "status": v.status.value,
                    "suggested_price_per_unit_paise": v.suggested_price_per_unit_paise,
                    "total_cost_paise": v.total_cost_paise,
                    "unit_cost_paise": v.unit_cost_paise,
                    "unit_material_paise": v.unit_material_paise,
                }
        elif name.startswith("alloc_"):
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
            if res.is_err:
                outputs[name] = {
                    "ok": False,
                    "error_code": res.error.code.value,
                    "shortfall": res.error.details["shortfall"],
                }
            else:
                v = res.value
                outputs[name] = {
                    "ok": True,
                    "allocations": {ln.member_id: ln.units for ln in v.lines},
                    "total_allocated": v.total_allocated,
                }
        elif name.startswith("forecast_"):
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
            if res.is_err:
                outputs[name] = {"ok": False, "error_code": res.error.code.value}
            else:
                v = res.value
                outputs[name] = {
                    "ok": True,
                    "alert_required": v.alert_required,
                    "members": [
                        {
                            "at_risk": m.at_risk,
                            "days_late": m.days_late,
                            "eta_days": m.eta_days,
                            "member_id": m.member_id,
                            "no_report_flag": m.no_report_flag,
                            "remaining_units": m.remaining_units,
                        }
                        for m in v.members
                    ],
                    "order_days_late": v.order_days_late,
                }
        elif name.startswith("reassign_"):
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
            if res.is_err:
                outputs[name] = {"ok": False, "error_code": res.error.code.value}
            else:
                v = res.value
                outputs[name] = {
                    "ok": True,
                    "deficit": v.deficit,
                    "moved_total": v.moved_total,
                    "moves": [
                        {
                            "from_member_id": m.from_member_id,
                            "to_member_id": m.to_member_id,
                            "units": m.units,
                        }
                        for m in v.moves
                    ],
                    "new_allocations": v.new_allocations,
                    "partial": v.partial,
                    "suggest_buyer_extension": v.suggest_buyer_extension,
                    "unassigned_deficit": v.unassigned_deficit,
                }
        elif name.startswith("quorum_"):
            q = check_quorum(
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
            outputs[name] = {
                "allowed": q.allowed,
                "effective_acks": q.effective_acks,
                "missing": q.missing,
                "required_acks": q.required_acks,
            }
        elif name.startswith("ledger_"):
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
            if res.is_err:
                outputs[name] = {"ok": False, "error_code": res.error.code.value}
            else:
                v = res.value
                outputs[name] = {
                    "ok": True,
                    "canonical_hash": canonical_ledger_hash(v),
                    "canonical_json": canonical_ledger_json(v),
                    "group_fund_paise": v.group_fund_paise,
                    "leader_stipend_paise": v.leader_stipend_paise,
                    "pool_paise": v.pool_paise,
                    "residual_to_fund_paise": v.residual_to_fund_paise,
                    "rounding_paise": v.rounding_paise,
                    "total_gross_paise": v.total_gross_paise,
                    "total_net_paise": v.total_net_paise,
                }
    return outputs


def main() -> int:
    dart_bin = shutil.which("dart") or "dart"
    proc = subprocess.run(
        [dart_bin, "run", "packages/kuralvi_domain/tool/parity_dump.dart"],
        cwd=ROOT,
        capture_output=True,
        text=True,
        encoding="utf-8",
        check=False,
    )
    if proc.returncode != 0:
        print(f"Dart parity runner failed:\n{proc.stderr}", file=sys.stderr)
        return 1

    dart_raw = json.loads(proc.stdout)
    py_raw = run_python_fixtures()

    dart_canonical = json.dumps(dart_raw, sort_keys=True, separators=(",", ":"), ensure_ascii=False)
    py_canonical = json.dumps(py_raw, sort_keys=True, separators=(",", ":"), ensure_ascii=False)

    if dart_canonical != py_canonical:
        for key in sorted(set(dart_raw) | set(py_raw)):
            d_val = json.dumps(dart_raw.get(key), sort_keys=True)
            p_val = json.dumps(py_raw.get(key), sort_keys=True)
            if d_val != p_val:
                print(f"PARITY MISMATCH on {key}:", file=sys.stderr)
                print(f"  Dart:   {d_val}", file=sys.stderr)
                print(f"  Python: {p_val}", file=sys.stderr)
        return 1

    print(f"Parity check passed ({len(py_raw)} fixtures matched byte-for-byte between Dart and Python).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
