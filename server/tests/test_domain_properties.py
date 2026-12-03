from __future__ import annotations

from pathlib import Path

from hypothesis import given, settings
from hypothesis import strategies as st

from app.domain.allocation import MemberCapacity, propose_allocation
from app.domain.ledger import LedgerMemberInput, PayoutRule, compute_ledger

DOMAIN_DIR = Path(__file__).resolve().parents[1] / "app" / "domain"


@st.composite
def allocation_cases(draw: st.DrawFn) -> tuple[list[MemberCapacity], int, int]:
    n_members = draw(st.integers(min_value=1, max_value=30))
    capacities = draw(
        st.lists(st.integers(min_value=1, max_value=100), min_size=n_members, max_size=n_members)
    )
    recents = draw(
        st.lists(st.integers(min_value=0, max_value=200), min_size=n_members, max_size=n_members)
    )
    members = [
        MemberCapacity(
            member_id=f"m_{i:02d}",
            name=f"Member {i}",
            daily_rate_units=max(1, cap // 20),
            available_days=20,
            capacity_units=cap,
            recent_units=rec,
            opted_in=True,
        )
        for i, (cap, rec) in enumerate(zip(capacities, recents, strict=True))
    ]
    total_cap = sum(capacities)
    quantity = draw(st.integers(min_value=1, max_value=total_cap + 20))
    fairness_cap_bps = draw(st.sampled_from([1500, 2500, 5000, 10000]))
    return members, quantity, fairness_cap_bps


@settings(max_examples=1000, deadline=None)
@given(case=allocation_cases())
def test_allocation_properties(case: tuple[list[MemberCapacity], int, int]) -> None:
    members, quantity, fairness_cap_bps = case
    res1 = propose_allocation(members=members, quantity=quantity, fairness_cap_bps=fairness_cap_bps)
    res2 = propose_allocation(members=members, quantity=quantity, fairness_cap_bps=fairness_cap_bps)

    # Determinism: identical input -> identical output
    assert res1 == res2

    cap_by_id = {m.member_id: m.capacity_units for m in members}
    max_fair = (fairness_cap_bps * quantity) // 10000
    expected_feasible_cap = sum(min(m.capacity_units, max_fair) for m in members)

    if expected_feasible_cap < quantity:
        assert res1.is_err
        assert res1.error.details["shortfall"] == quantity - expected_feasible_cap
    else:
        assert res1.is_ok
        prop = res1.value
        assert prop.total_allocated == quantity
        assert sum(line.units for line in prop.lines) == quantity
        for line in prop.lines:
            assert line.units <= cap_by_id[line.member_id]
            assert line.units <= max_fair


@settings(max_examples=300, deadline=None)
@given(
    units_list=st.lists(st.integers(min_value=0, max_value=50), min_size=1, max_size=20),
    rate=st.integers(min_value=100, max_value=20000),
    extra_pool=st.integers(min_value=0, max_value=50000),
)
def test_ledger_sum_lines_equals_pool(units_list: list[int], rate: int, extra_pool: int) -> None:
    total_gross = sum(u * rate for u in units_list)
    pool_target = total_gross + extra_pool
    materials = 10000
    other = 5000
    order_value = pool_target + materials + other
    rule = PayoutRule(rule_type="piece_rate", rule_version=1, rate_paise=rate)
    members = [
        LedgerMemberInput(
            member_id=f"m_{i:02d}",
            name=f"Member {i}",
            accepted_units=u,
            allocated_units=u,
        )
        for i, u in enumerate(units_list)
    ]
    res = compute_ledger(
        order_value_paise=order_value,
        materials_paise=materials,
        other_expenses_paise=other,
        leader_stipend_paise=0,
        rule=rule,
        members=members,
    )
    assert res.is_ok
    val = res.value
    assert val.pool_paise == pool_target
    assert sum(line.amount_paise for line in val.lines) == val.pool_paise


def test_no_floats_in_domain_module() -> None:
    """Acceptance invariant: no float/double usage or true division in server/app/domain."""
    import ast

    for py_file in DOMAIN_DIR.glob("*.py"):
        src = py_file.read_text(encoding="utf-8")
        tree = ast.parse(src, filename=str(py_file))
        for node in ast.walk(tree):
            assert not isinstance(node, ast.Div), f"True division '/' in {py_file.name}"
            if isinstance(node, ast.Constant) and isinstance(node.value, float):
                raise AssertionError(f"Float literal {node.value} in {py_file.name}")
            if isinstance(node, ast.Name) and node.id == "float":
                raise AssertionError(f"Reference to 'float' in {py_file.name}")
