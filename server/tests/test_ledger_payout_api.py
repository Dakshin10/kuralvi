from __future__ import annotations

import hashlib
import json
import time
import uuid
from pathlib import Path
from typing import Any

import pytest
from httpx import AsyncClient
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.auth.service import create_access_token
from app.domain.ledger import (
    DeductionInput,
    LedgerMemberInput,
    canonical_ledger_hash,
    compute_ledger,
)
from app.domain.ledger import (
    PayoutRule as DomainPayoutRule,
)
from app.domain.money import Err
from app.models import (
    Approval,
    Dispute,
    Group,
    Ledger,
    LedgerLine,
    Member,
    Order,
    PayoutBatch,
    PayoutRule,
    PayoutTxn,
    ProgressEntry,
)
from app.payouts.simulated_upi import SimulatedUpiAdapter, UpiTransferRequest

GOLDEN_DIR = Path(__file__).resolve().parents[2] / "shared" / "fixtures" / "golden"


async def _seed_fixture_order(
    session_factory: async_sessionmaker[AsyncSession],
    fixture_data: dict[str, Any],
    *,
    group_id: str,
    order_id: str,
    ledger_id: str,
    rule_id: str,
    device_hash_override: str | None = None,
) -> tuple[str, int, str]:
    inp = fixture_data["input"]
    rule_raw = inp["rule"]
    members_raw = inp["members"]
    now_ms = int(time.time() * 1000)

    domain_members = [
        LedgerMemberInput(
            member_id=str(m["member_id"]),
            name=str(m["name"]),
            accepted_units=int(m["accepted_units"]),
            allocated_units=int(m["allocated_units"]),
            deductions=[
                DeductionInput(
                    type=str(d["type"]),
                    amount_paise=int(d["amount_paise"]),
                    approval_id=d.get("approval_id"),
                )
                for d in m.get("deductions", [])
            ],
            bonus_paise=int(m.get("bonus_paise", 0)),
        )
        for m in members_raw
    ]
    domain_rule = DomainPayoutRule(
        rule_type=str(rule_raw["rule_type"]),
        rule_version=int(rule_raw["rule_version"]),
        rate_paise=int(rule_raw["rate_paise"]),
        group_fund_pct=int(rule_raw["group_fund_pct"]),
        deductions_allowed=tuple(rule_raw.get("deductions_allowed", ["advance"])),
        include_zero_unit_members=bool(rule_raw.get("include_zero_unit_members", False)),
    )
    res = compute_ledger(
        order_value_paise=int(inp["order_value_paise"]),
        materials_paise=int(inp["materials_paise"]),
        other_expenses_paise=int(inp["other_expenses_paise"]),
        leader_stipend_paise=int(inp["leader_stipend_paise"]),
        rule=domain_rule,
        members=domain_members,
    )
    assert not isinstance(res, Err)
    computed = res.value
    device_hash = device_hash_override or canonical_ledger_hash(computed)

    member_adjustments = {
        str(m["member_id"]): {
            "deductions": m.get("deductions", []),
            "bonus_paise": int(m.get("bonus_paise", 0)),
        }
        for m in members_raw
        if m.get("deductions") or int(m.get("bonus_paise", 0)) > 0
    }
    rule_json = {
        "rule_type": rule_raw["rule_type"],
        "rule_version": rule_raw["rule_version"],
        "rate_paise": rule_raw["rate_paise"],
        "group_fund_pct": rule_raw["group_fund_pct"],
        "deductions_allowed": rule_raw.get("deductions_allowed", ["advance"]),
        "include_zero_unit_members": rule_raw.get("include_zero_unit_members", False),
        "materials_paise": inp["materials_paise"],
        "other_expenses_paise": inp["other_expenses_paise"],
        "leader_stipend_paise": inp["leader_stipend_paise"],
        "member_adjustments": member_adjustments,
    }

    async with session_factory() as db:
        existing_group = (
            await db.execute(select(Group).where(Group.id == group_id))
        ).scalar_one_or_none()
        if existing_group is None:
            db.add(
                Group(
                    id=group_id,
                    name="Mullai SHG",
                    village="Thondamuthur",
                    district="Coimbatore",
                    state="TN",
                    settings_json=json.dumps({"dispute_window_seconds": 120}),
                    created_at=now_ms,
                    updated_at=now_ms,
                    origin_device_id="seed",
                )
            )
        db.add(
            Member(
                id=f"ldr_{order_id}",
                group_id=group_id,
                display_name="Kavitha",
                display_name_ta="கவிதா",
                phone_e164=f"+9191{abs(hash(order_id)) % 100000000:08d}",
                role="leader",
                daily_rate_units=2,
                created_at=now_ms,
                updated_at=now_ms,
                origin_device_id="seed",
            )
        )
        for idx, m in enumerate(members_raw):
            mid = f"{order_id}_{m['member_id']}"
            # Preserve exact member_id when distinct across single-fixture setup
            member_pk = str(m["member_id"]) if group_id == "grp_single" else mid
            db.add(
                Member(
                    id=member_pk,
                    group_id=group_id,
                    display_name=str(m["name"]),
                    display_name_ta=str(m["name"]),
                    phone_e164=f"+9198{abs(hash((order_id, idx))) % 100000000:08d}",
                    role="member",
                    daily_rate_units=2,
                    created_at=now_ms,
                    updated_at=now_ms,
                    origin_device_id="seed",
                )
            )
            db.add(
                ProgressEntry(
                    id=f"prg_{order_id}_{idx}",
                    group_id=group_id,
                    order_id=order_id,
                    member_id=str(m["member_id"]),
                    work_date="2026-12-09",
                    units=int(m["accepted_units"]),
                    accepted_units=int(m["accepted_units"]),
                    channel="voice",
                    reported_by_profile_id=str(m["member_id"]),
                    created_at=now_ms,
                    updated_at=now_ms,
                    origin_device_id="seed",
                )
            )

        db.add(
            Order(
                id=order_id,
                group_id=group_id,
                product_name="Cloth Tote Bags",
                product_name_ta="துணிப் பைகள்",
                quantity=max(1, sum(int(m["allocated_units"]) for m in members_raw)),
                order_value_paise=int(inp["order_value_paise"]),
                rate_paise_per_unit=int(rule_raw["rate_paise"]),
                deadline="2026-12-20",
                status="completed",
                intake_channel="voice",
                costing_snapshot_json=json.dumps(
                    {
                        "materials_paise": inp["materials_paise"],
                        "other_expenses_paise": inp["other_expenses_paise"],
                        "leader_stipend_paise": inp["leader_stipend_paise"],
                    }
                ),
                created_at=now_ms,
                updated_at=now_ms,
                origin_device_id="seed",
            )
        )
        db.add(
            PayoutRule(
                id=rule_id,
                group_id=group_id,
                order_id=order_id,
                rule_json=json.dumps(rule_json),
                rule_version=int(rule_raw["rule_version"]),
                agreed_at=now_ms,
                agreed_by_profile_id=f"ldr_{order_id}",
                created_at=now_ms,
                updated_at=now_ms,
                origin_device_id="seed",
            )
        )
        db.add(
            Ledger(
                id=ledger_id,
                group_id=group_id,
                order_id=order_id,
                rule_version=int(rule_raw["rule_version"]),
                pool_paise=computed.pool_paise,
                total_gross_paise=computed.total_gross_paise,
                total_net_paise=computed.total_net_paise,
                residual_to_fund_paise=computed.residual_to_fund_paise,
                input_hash=hashlib.sha256(order_id.encode()).hexdigest(),
                device_result_hash=device_hash,
                server_result_hash=None,
                verified=False,
                status="published",
                published_at=now_ms - 180_000,
                dispute_window_ends_at=now_ms - 60_000,
                created_at=now_ms,
                updated_at=now_ms,
                origin_device_id="seed",
            )
        )
        for line_idx, line in enumerate(computed.lines):
            db.add(
                LedgerLine(
                    id=f"ll_{ledger_id}_{line_idx}",
                    group_id=group_id,
                    ledger_id=ledger_id,
                    member_id=line.member_id,
                    kind=line.kind,
                    units=line.units,
                    rate_paise=line.rate_paise,
                    amount_paise=line.amount_paise,
                    explanation_ta=line.explanation_ta,
                    explanation_en=line.explanation_en,
                    created_at=now_ms,
                    updated_at=now_ms,
                    origin_device_id="seed",
                )
            )
        await db.commit()
    return f"ldr_{order_id}", computed.total_net_paise, canonical_ledger_hash(computed)


@pytest.mark.asyncio
@pytest.mark.parametrize("fixture_num", range(1, 9))
async def test_t_led_1_to_8_end_to_end_via_api(
    client: tuple[AsyncClient, async_sessionmaker[AsyncSession]],
    fixture_num: int,
) -> None:
    """T-LED-1..8 verified end-to-end against server ledger verification & GET API."""
    http, session_factory = client
    fixture_data = json.loads(
        (GOLDEN_DIR / f"ledger_{fixture_num:02d}.json").read_text(encoding="utf-8")
    )
    group_id = "grp_single"
    order_id = f"ord_led_{fixture_num}"
    ledger_id = f"led_{fixture_num}"
    leader_id, _, dev_hash = await _seed_fixture_order(
        session_factory,
        fixture_data,
        group_id=group_id,
        order_id=order_id,
        ledger_id=ledger_id,
        rule_id=f"rule_{fixture_num}",
    )
    leader_token = create_access_token(
        profile_id=leader_id,
        group_id=group_id,
        role="leader",
        device_id="dev_ldr",
    )

    resp = await http.post(
        f"/v1/ledgers/{ledger_id}/verify",
        headers={
            "Authorization": f"Bearer {leader_token}",
            "Idempotency-Key": f"idem-verify-{fixture_num}-1",
        },
    )
    assert resp.status_code == 200, resp.text
    body = resp.json()
    assert body["verified"] is True
    assert body["device_result_hash"] == dev_hash
    assert body["server_result_hash"] == dev_hash

    expected = fixture_data["expected"]
    assert body["pool_paise"] == expected["pool_paise"]
    assert body["total_gross_paise"] == expected["total_gross_paise"]
    assert body["total_net_paise"] == expected["total_net_paise"]
    assert body["residual_to_fund_paise"] == expected["residual_to_fund_paise"]
    if "canonical_hash" in expected:
        assert body["server_result_hash"] == expected["canonical_hash"]

    # Idempotent replay returns same verification result
    resp2 = await http.post(
        f"/v1/ledgers/{ledger_id}/verify",
        headers={
            "Authorization": f"Bearer {leader_token}",
            "Idempotency-Key": f"idem-verify-{fixture_num}-2",
        },
    )
    assert resp2.status_code == 200
    assert resp2.json()["verified"] is True

    # GET /v1/orders/{id}/ledger exposes expected lines for leader
    get_resp = await http.get(
        f"/v1/orders/{order_id}/ledger",
        headers={"Authorization": f"Bearer {leader_token}"},
    )
    assert get_resp.status_code == 200
    ledger_view = get_resp.json()
    assert ledger_view["verified"] is True
    assert len(ledger_view["lines"]) == len(expected["lines"])


@pytest.mark.asyncio
async def test_mismatch_blocks_release_stores_both_and_increments_metric(
    client: tuple[AsyncClient, async_sessionmaker[AsyncSession]],
) -> None:
    """Device/server hash mismatch -> 409 LEDGER_MISMATCH, blocks release, bumps metric."""
    http, session_factory = client
    fixture_data = json.loads((GOLDEN_DIR / "ledger_01.json").read_text(encoding="utf-8"))
    leader_id, _, real_hash = await _seed_fixture_order(
        session_factory,
        fixture_data,
        group_id="grp_single",
        order_id="ord_mismatch",
        ledger_id="led_mismatch",
        rule_id="rule_mismatch",
        device_hash_override="0" * 64,
    )
    leader_token = create_access_token(
        profile_id=leader_id,
        group_id="grp_single",
        role="leader",
        device_id="dev_ldr",
    )

    before_metrics = (await http.get("/metrics")).text
    verify_resp = await http.post(
        "/v1/ledgers/led_mismatch/verify",
        headers={
            "Authorization": f"Bearer {leader_token}",
            "Idempotency-Key": "idem-mismatch-verify",
        },
    )
    assert verify_resp.status_code == 409
    err = verify_resp.json()["error"]
    assert err["code"] == "LEDGER_MISMATCH"
    assert err["message_ta"]
    assert err["details"]["device_result_hash"] == "0" * 64
    assert err["details"]["server_result_hash"] == real_hash

    async with session_factory() as db:
        row = (
            await db.execute(select(Ledger).where(Ledger.id == "led_mismatch"))
        ).scalar_one()
        assert row.verified is False
        assert row.device_result_hash == "0" * 64
        assert row.server_result_hash == real_hash

    after_metrics = (await http.get("/metrics")).text
    assert "ledger_mismatch_total" in after_metrics
    assert after_metrics != before_metrics

    release_resp = await http.post(
        "/v1/ledgers/led_mismatch/release",
        headers={
            "Authorization": f"Bearer {leader_token}",
            "Idempotency-Key": "idem-mismatch-release",
        },
    )
    assert release_resp.status_code == 409
    assert release_resp.json()["error"]["code"] == "LEDGER_MISMATCH"


@pytest.mark.asyncio
async def test_sync_auto_recompute_and_dispute_recomputes_only_her_line(
    client: tuple[AsyncClient, async_sessionmaker[AsyncSession]],
) -> None:
    """Syncing progress/dispute auto-recomputes ledger; dispute +5 updates only her line."""
    http, session_factory = client
    fixture_data = json.loads((GOLDEN_DIR / "ledger_06.json").read_text(encoding="utf-8"))
    # Start Jaya at 25 units (pre-dispute) against the 12,00,000 pool -> room for +5 dispute
    fixture_data["input"]["members"][0]["accepted_units"] = 25
    leader_id, _, _ = await _seed_fixture_order(
        session_factory,
        fixture_data,
        group_id="grp_single",
        order_id="ord_recompute",
        ledger_id="led_recompute",
        rule_id="rule_recompute",
    )
    leader_token = create_access_token(
        profile_id=leader_id,
        group_id="grp_single",
        role="leader",
        device_id="dev_ldr",
    )

    # First verify cleanly (matches T-LED-5)
    v1 = await http.post(
        "/v1/ledgers/led_recompute/verify",
        headers={
            "Authorization": f"Bearer {leader_token}",
            "Idempotency-Key": "idem-v1",
        },
    )
    assert v1.status_code == 200

    # Sync pushes +5 adjustment for mem_jaya (25 -> 30 -> T-LED-6)
    now_ms = int(time.time() * 1000)
    push1 = await http.post(
        "/v1/sync/push",
        headers={"Authorization": f"Bearer {leader_token}"},
        json={
            "device_id": "dev_ldr",
            "app_version": "0.1.0",
            "ops": [
                {
                    "op_id": str(uuid.uuid4()),
                    "entity": "adjustment",
                    "entity_id": "prg_adj_jaya",
                    "base_version": 0,
                    "op_type": "create",
                    "payload": {
                        "order_id": "ord_recompute",
                        "member_id": "mem_jaya",
                        "work_date": "2026-12-10",
                        "units": 5,
                        "accepted_units": 5,
                        "channel": "tap",
                    },
                    "created_at": now_ms,
                }
            ],
        },
    )
    assert push1.status_code == 200
    assert push1.json()["results"][0]["status"] == "applied", push1.json()

    # Server automatically recomputed and flagged verified=False until device ledger updates
    g1 = await http.get(
        "/v1/orders/ord_recompute/ledger",
        headers={"Authorization": f"Bearer {leader_token}"},
    )
    assert g1.status_code == 200
    assert g1.json()["verified"] is False

    # Compute expected T-LED-6 updated ledger where ONLY mem_jaya went 25 -> 30
    updated_res = compute_ledger(
        order_value_paise=1200000,
        materials_paise=288000,
        other_expenses_paise=72000,
        leader_stipend_paise=0,
        rule=DomainPayoutRule(
            rule_type="piece_rate",
            rule_version=1,
            rate_paise=7000,
            group_fund_pct=0,
            deductions_allowed=("advance",),
            include_zero_unit_members=False,
        ),
        members=[
            LedgerMemberInput(
                member_id="mem_jaya",
                name="Jaya",
                accepted_units=30,
                allocated_units=40,
            ),
            LedgerMemberInput(
                member_id="mem_meena",
                name="Meena",
                accepted_units=48,
                allocated_units=40,
            ),
            LedgerMemberInput(
                member_id="mem_revathi",
                name="Revathi",
                accepted_units=42,
                allocated_units=35,
            ),
        ],
    )
    assert not isinstance(updated_res, Err)
    new_hash = canonical_ledger_hash(updated_res.value)

    # Device pushes updated ledger version -> server auto-recomputes -> verified=True
    push2 = await http.post(
        "/v1/sync/push",
        headers={"Authorization": f"Bearer {leader_token}"},
        json={
            "device_id": "dev_ldr",
            "app_version": "0.1.0",
            "ops": [
                {
                    "op_id": str(uuid.uuid4()),
                    "entity": "ledger",
                    "entity_id": "led_recompute",
                    "base_version": 2,
                    "op_type": "update",
                    "payload": {
                        "total_gross_paise": updated_res.value.total_gross_paise,
                        "total_net_paise": updated_res.value.total_net_paise,
                        "residual_to_fund_paise": updated_res.value.residual_to_fund_paise,
                        "device_result_hash": new_hash,
                    },
                    "created_at": now_ms + 10,
                }
            ],
        },
    )
    assert push2.status_code == 200
    assert push2.json()["results"][0]["status"] == "applied"

    g2 = await http.get(
        "/v1/orders/ord_recompute/ledger",
        headers={"Authorization": f"Bearer {leader_token}"},
    )
    assert g2.status_code == 200
    data = g2.json()
    assert data["verified"] is True
    assert data["server_result_hash"] == new_hash
    by_member = {ln["member_id"]: ln for ln in data["lines"]}
    # Meena (336000) & Revathi (294000) unchanged; Jaya increased 175000 -> 210000
    assert by_member["mem_meena"]["amount_paise"] == 336000
    assert by_member["mem_revathi"]["amount_paise"] == 294000
    assert by_member["mem_jaya"]["amount_paise"] == 210000
    assert by_member["mem_jaya"]["units"] == 30


@pytest.mark.asyncio
async def test_t_q_1_t_q_2_t_sec_2_t_pay_1_t_sec_1_and_dashboard_read_models(
    client: tuple[AsyncClient, async_sessionmaker[AsyncSession]],
) -> None:
    """Covers T-Q-1, T-Q-2, T-SEC-2, T-PAY-1, T-SEC-1 (API), and W06/W07 read models."""
    http, session_factory = client
    fixture_data = json.loads((GOLDEN_DIR / "ledger_08.json").read_text(encoding="utf-8"))
    # ledger_08 has mem_revathi and mem_meena (2 members -> ceil(0.5*2) = 1 ack required)
    leader_id, _, _ = await _seed_fixture_order(
        session_factory,
        fixture_data,
        group_id="grp_single",
        order_id="ord_quorum",
        ledger_id="led_quorum",
        rule_id="rule_quorum",
    )
    now_ms = int(time.time() * 1000)

    # Seed approver Selvi + keep dispute window open initially
    async with session_factory() as db:
        db.add(
            Member(
                id="mem_selvi",
                group_id="grp_single",
                display_name="Selvi",
                display_name_ta="செல்வி",
                phone_e164="+919900009999",
                role="approver",
                daily_rate_units=2,
                created_at=now_ms,
                updated_at=now_ms,
                origin_device_id="seed",
            )
        )
        led = (await db.execute(select(Ledger).where(Ledger.id == "led_quorum"))).scalar_one()
        led.dispute_window_ends_at = now_ms + 120_000
        await db.commit()

    leader_token = create_access_token(
        profile_id=leader_id, group_id="grp_single", role="leader", device_id="dev_ldr"
    )
    meena_token = create_access_token(
        profile_id="mem_meena", group_id="grp_single", role="member", device_id="dev_m"
    )

    # T-SEC-1 (API side): Meena reads only her own lines via GET /v1/orders/{id}/ledger
    meena_ledger = await http.get(
        "/v1/orders/ord_quorum/ledger",
        headers={"Authorization": f"Bearer {meena_token}"},
    )
    assert meena_ledger.status_code == 200
    member_ids_seen = {ln["member_id"] for ln in meena_ledger.json()["lines"]}
    assert member_ids_seen == {"mem_meena"}

    # T-SEC-1 explicit peer line attempt -> 403 FORBIDDEN
    peer_attempt = await http.get(
        "/v1/ledgers/led_quorum/lines/mem_revathi",
        headers={"Authorization": f"Bearer {meena_token}"},
    )
    assert peer_attempt.status_code == 403
    assert peer_attempt.json()["error"]["code"] == "FORBIDDEN"

    # Member cannot release or verify -> 403 FORBIDDEN
    assert (
        await http.post(
            "/v1/ledgers/led_quorum/release",
            headers={
                "Authorization": f"Bearer {meena_token}",
                "Idempotency-Key": "idem-forbid",
            },
        )
    ).status_code == 403

    # Missing Idempotency-Key -> 422
    assert (
        await http.post(
            "/v1/ledgers/led_quorum/release",
            headers={"Authorization": f"Bearer {leader_token}"},
        )
    ).status_code == 422

    # Verify ledger
    assert (
        await http.post(
            "/v1/ledgers/led_quorum/verify",
            headers={
                "Authorization": f"Bearer {leader_token}",
                "Idempotency-Key": "idem-q-verify",
            },
        )
    ).status_code == 200

    # Release fails while window open + approvals/acks missing -> 409 QUORUM_NOT_MET
    rel_early = await http.post(
        "/v1/ledgers/led_quorum/release",
        headers={
            "Authorization": f"Bearer {leader_token}",
            "Idempotency-Key": "idem-rel-early",
        },
    )
    assert rel_early.status_code == 409
    err_early = rel_early.json()["error"]
    assert err_early["code"] == "QUORUM_NOT_MET"
    assert "dispute_window_open" in err_early["details"]["missing"]
    assert "leader_approval" in err_early["details"]["missing"]
    assert "second_approver" in err_early["details"]["missing"]
    assert any(m.startswith("member_acks: 0/1") for m in err_early["details"]["missing"])

    # T-Q-1: Leader tries to approve as both leader and second approver + close window
    async with session_factory() as db:
        led = (await db.execute(select(Ledger).where(Ledger.id == "led_quorum"))).scalar_one()
        led.dispute_window_ends_at = now_ms - 1_000
        db.add_all(
            [
                Approval(
                    id="apr_ldr_1",
                    group_id="grp_single",
                    ledger_id="led_quorum",
                    profile_id=leader_id,
                    role_at_approval="leader",
                    decision="approve",
                    pin_verified=True,
                    decided_at=now_ms,
                    created_at=now_ms,
                    updated_at=now_ms,
                    origin_device_id="seed",
                ),
                Approval(
                    id="apr_ldr_fake2",
                    group_id="grp_single",
                    ledger_id="led_quorum",
                    profile_id=leader_id,
                    role_at_approval="approver",
                    decision="approve",
                    pin_verified=True,
                    decided_at=now_ms,
                    created_at=now_ms,
                    updated_at=now_ms,
                    origin_device_id="seed",
                ),
                # Meena acks, then opens dispute -> T-Q-2 withdraws ack!
                Approval(
                    id="apr_meena_ack",
                    group_id="grp_single",
                    ledger_id="led_quorum",
                    profile_id="mem_meena",
                    role_at_approval="member_ack",
                    decision="ack",
                    pin_verified=True,
                    decided_at=now_ms,
                    created_at=now_ms,
                    updated_at=now_ms,
                    origin_device_id="seed",
                ),
                Dispute(
                    id="dsp_meena_1",
                    group_id="grp_single",
                    ledger_line_id="ll_led_quorum_0",
                    raised_by_member_id="mem_meena",
                    reason_code="units_wrong",
                    voice_transcript="Count is wrong",
                    claimed_units=12,
                    status="open",
                    created_at=now_ms,
                    updated_at=now_ms,
                    origin_device_id="seed",
                ),
            ]
        )
        await db.commit()

    rel_tq = await http.post(
        "/v1/ledgers/led_quorum/release",
        headers={
            "Authorization": f"Bearer {leader_token}",
            "Idempotency-Key": "idem-rel-tq",
        },
    )
    assert rel_tq.status_code == 409
    missing_tq = rel_tq.json()["error"]["details"]["missing"]
    assert "second_approver" in missing_tq  # T-Q-1: same profile != second approver
    assert "open_disputes" in missing_tq
    assert any(m.startswith("member_acks: 0/1") for m in missing_tq)  # T-Q-2: ack withdrawn

    # Resolve dispute, add Selvi (different second approver), keep Meena ack valid
    async with session_factory() as db:
        dsp = (await db.execute(select(Dispute).where(Dispute.id == "dsp_meena_1"))).scalar_one()
        dsp.status = "rejected"
        dsp.resolution_note = "Verified bundle sheet"
        dsp.resolved_by = leader_id
        dsp.resolved_at = now_ms
        db.add(
            Approval(
                id="apr_selvi_2",
                group_id="grp_single",
                ledger_id="led_quorum",
                profile_id="mem_selvi",
                role_at_approval="approver",
                decision="approve",
                pin_verified=True,
                decided_at=now_ms,
                created_at=now_ms,
                updated_at=now_ms,
                origin_device_id="seed",
            )
        )
        await db.commit()

    # Successful release -> SIMULATED_UPI
    rel_ok = await http.post(
        "/v1/ledgers/led_quorum/release",
        headers={
            "Authorization": f"Bearer {leader_token}",
            "Idempotency-Key": "idem-rel-ok-1",
        },
    )
    assert rel_ok.status_code == 200, rel_ok.text
    rel_body = rel_ok.json()
    assert rel_body["provider"] == "SIMULATED_UPI"
    assert rel_body["status"] == "done"
    assert "Simulated" in rel_body["disclaimer"]
    assert "no real money moved" in rel_body["disclaimer"].lower()
    batch_id = rel_body["batch_id"]
    assert len(rel_body["txns"]) == 2
    assert all(t["provider_ref"].startswith("SIM_UPI_") for t in rel_body["txns"])

    # T-PAY-1: Release twice (different Idempotency-Key too!) -> one batch
    rel_twice = await http.post(
        "/v1/ledgers/led_quorum/release",
        headers={
            "Authorization": f"Bearer {leader_token}",
            "Idempotency-Key": "idem-rel-ok-2",
        },
    )
    assert rel_twice.status_code == 200
    assert rel_twice.json()["batch_id"] == batch_id

    async with session_factory() as db:
        batches = list(
            (await db.execute(select(PayoutBatch).where(PayoutBatch.ledger_id == "led_quorum")))
            .scalars()
            .all()
        )
        txns = list(
            (await db.execute(select(PayoutTxn).where(PayoutTxn.batch_id == batch_id)))
            .scalars()
            .all()
        )
        assert len(batches) == 1
        assert len(txns) == 2

    # GET /v1/payout-batches/{id}
    batch_get = await http.get(
        f"/v1/payout-batches/{batch_id}",
        headers={"Authorization": f"Bearer {leader_token}"},
    )
    assert batch_get.status_code == 200
    assert batch_get.json()["provider"] == "SIMULATED_UPI"
    assert "Simulated" in batch_get.json()["disclaimer"]

    # W06/W07 Dashboard read model
    dash_ledgers = await http.get(
        "/v1/dashboard/ledgers",
        headers={"Authorization": f"Bearer {leader_token}"},
    )
    assert dash_ledgers.status_code == 200
    items = dash_ledgers.json()["items"]
    assert len(items) == 1
    item = items[0]
    assert item["status"] == "paid"
    assert item["waterfall"]["order_value_paise"] == 200000
    assert item["waterfall"]["pool_paise"] == 140000
    assert item["quorum"]["effective_acks"] == 1
    assert item["payout_batch"]["batch_id"] == batch_id


def test_simulated_upi_adapter_retries_three_times_and_tracks_failures() -> None:
    """SimulatedUpiAdapter retries 3x with same idempotency_key, handles failures & 10s timeout."""
    seen_keys: list[str] = []
    calls = {"count": 0}

    def flaky_transport(
        req: UpiTransferRequest, attempt: int
    ) -> tuple[bool, str | None, str | None]:
        seen_keys.append(req.idempotency_key)
        calls["count"] += 1
        if attempt < 3:
            return (False, None, "UPSTREAM_TIMEOUT_10S")
        return (True, f"SIM_UPI_{req.member_id}_OK", None)

    adapter = SimulatedUpiAdapter(
        timeout_seconds=10.0,
        max_retries=3,
        failure_rate=0.0,
        transport=flaky_transport,
    )
    res = adapter.execute_batch(
        idempotency_key="led_1:1",
        items=[( "mem_1", 70000 )],
    )
    assert calls["count"] == 3
    assert seen_keys == ["led_1:1:mem_1", "led_1:1:mem_1", "led_1:1:mem_1"]
    assert res.status == "done"
    assert res.txns[0].status == "done"
    assert res.txns[0].attempts == 3
    assert "Simulated" in res.disclaimer

    # Configured 100% failure rate -> status = failed
    fail_adapter = SimulatedUpiAdapter(failure_rate=1.0, max_retries=3)
    fail_res = fail_adapter.execute_batch(
        idempotency_key="led_2:1",
        items=[("mem_1", 70000), ("mem_2", 70000)],
    )
    assert fail_res.status == "failed"
    assert all(t.status == "failed" and t.attempts == 3 for t in fail_res.txns)
