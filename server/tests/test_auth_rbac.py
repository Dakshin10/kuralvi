from __future__ import annotations

import time
from typing import Any

import pytest
from httpx import AsyncClient
from sqlalchemy import text
from sqlalchemy.exc import DBAPIError
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.auth.service import create_access_token
from app.groups.qr_bundle import MAX_QR_BUNDLE_BYTES, verify_offline_join_qr_bundle
from app.models import AuditLog, Group, Ledger, LedgerLine, Member


async def _bootstrap_group(
    http: AsyncClient,
    session_factory: async_sessionmaker[AsyncSession],
) -> dict[str, Any]:
    otp_req = await http.post("/v1/auth/otp/request", json={"phone_e164": "+919876500001"})
    assert otp_req.status_code == 200
    otp_body = otp_req.json()
    assert otp_body["mode"] == "Simulated"
    assert "Simulated" in otp_body["disclaimer"]

    verify = await http.post(
        "/v1/auth/otp/verify",
        json={
            "phone_e164": "+919876500001",
            "otp": "123456",
            "device_id": "dev_leader",
            "app_version": "0.1.0",
        },
    )
    assert verify.status_code == 200
    onboarding_token = verify.json()["access_token"]

    grp_resp = await http.post(
        "/v1/groups",
        headers={
            "Authorization": f"Bearer {onboarding_token}",
            "Idempotency-Key": "grp-create-1",
        },
        json={
            "name": "Mullai SHG",
            "village": "Thondamuthur",
            "district": "Coimbatore",
            "leader_name": "Kavitha",
            "leader_name_ta": "கவிதா",
        },
    )
    assert grp_resp.status_code == 201
    grp_data = grp_resp.json()
    group_id = grp_data["group"]["id"]
    leader_id = grp_data["leader"]["id"]

    now_ms = int(time.time() * 1000)
    async with session_factory() as db:
        db.add_all(
            [
                Member(
                    id="mem_approver_selvi",
                    group_id=group_id,
                    display_name="Selvi",
                    display_name_ta="செல்வி",
                    phone_e164="+919876500002",
                    role="approver",
                    daily_rate_units=2,
                    created_at=now_ms,
                    updated_at=now_ms,
                    origin_device_id="dev_leader",
                ),
                Member(
                    id="mem_a_meena",
                    group_id=group_id,
                    display_name="Meena",
                    display_name_ta="மீனா",
                    phone_e164="+919876500003",
                    role="member",
                    daily_rate_units=2,
                    created_at=now_ms,
                    updated_at=now_ms,
                    origin_device_id="dev_leader",
                ),
                Member(
                    id="mem_b_revathi",
                    group_id=group_id,
                    display_name="Revathi",
                    display_name_ta="ரேவதி",
                    phone_e164="+919876500004",
                    role="member",
                    daily_rate_units=2,
                    created_at=now_ms,
                    updated_at=now_ms,
                    origin_device_id="dev_leader",
                ),
            ]
        )
        await db.commit()

    return {
        "group_id": group_id,
        "leader_id": leader_id,
        "leader_token": grp_data["access_token"],
        "refresh_token": grp_data["refresh_token"],
        "join_qr_bundle": grp_data["join_qr_bundle"],
    }


@pytest.mark.asyncio
async def test_alembic_audit_log_immutability(
    client: tuple[AsyncClient, async_sessionmaker[AsyncSession]],
) -> None:
    _, session_factory = client
    now_ms = int(time.time() * 1000)
    async with session_factory() as db:
        db.add(
            AuditLog(
                id="aud_immutable_1",
                group_id="grp_test",
                at=now_ms,
                actor_profile_id="mem_1",
                actor_kind="leader",
                action="create",
                entity="order",
                entity_id="ord_1",
                before_json=None,
                after_json='{"id":"ord_1"}',
                proposal_id=None,
                device_id="dev_1",
                prev_hash="0" * 64,
                row_hash="a" * 64,
            )
        )
        await db.commit()

        with pytest.raises(DBAPIError, match="append-only"):
            await db.execute(
                text("UPDATE audit_log SET action = 'tampered' WHERE id = 'aud_immutable_1'")
            )
        await db.rollback()

        with pytest.raises(DBAPIError, match="append-only"):
            await db.execute(text("DELETE FROM audit_log WHERE id = 'aud_immutable_1'"))
        await db.rollback()


@pytest.mark.asyncio
async def test_otp_rate_limit_and_t_sec_3_lockout(
    client: tuple[AsyncClient, async_sessionmaker[AsyncSession]],
) -> None:
    http, _ = client
    phone = "+919876511111"
    for _ in range(5):
        resp = await http.post("/v1/auth/otp/request", json={"phone_e164": phone})
        assert resp.status_code == 200
        assert resp.json()["mode"] == "Simulated"

    blocked = await http.post("/v1/auth/otp/request", json={"phone_e164": phone})
    assert blocked.status_code == 429
    err = blocked.json()["error"]
    assert err["code"] == "RATE_LIMITED"
    assert err["message_ta"]
    assert err["retryable"] is True

    # T-SEC-3: 3 wrong attempts -> 30s lockout (even a valid OTP fails while locked)
    lock_phone = "+919876522222"
    for attempt in range(2):
        bad = await http.post(
            "/v1/auth/otp/verify",
            json={"phone_e164": lock_phone, "otp": "000000", "device_id": "dev_lock"},
        )
        assert bad.status_code == 401
        assert bad.json()["error"]["code"] == "INVALID_OTP"
        assert bad.json()["error"]["details"]["attempts_remaining"] == 2 - attempt

    third_bad = await http.post(
        "/v1/auth/otp/verify",
        json={"phone_e164": lock_phone, "otp": "000000", "device_id": "dev_lock"},
    )
    assert third_bad.status_code == 429
    assert third_bad.json()["error"]["code"] == "OTP_LOCKED"
    assert third_bad.json()["error"]["details"]["retry_after_seconds"] == 30

    valid_while_locked = await http.post(
        "/v1/auth/otp/verify",
        json={"phone_e164": lock_phone, "otp": "123456", "device_id": "dev_lock"},
    )
    assert valid_while_locked.status_code == 429
    assert valid_while_locked.json()["error"]["code"] == "OTP_LOCKED"


@pytest.mark.asyncio
async def test_jwt_expiry_and_refresh_rotation_and_device_binding(
    client: tuple[AsyncClient, async_sessionmaker[AsyncSession]],
) -> None:
    http, _ = client
    otp_res = await http.post(
        "/v1/auth/otp/verify",
        json={"phone_e164": "+919876533333", "otp": "123456", "device_id": "dev_phone_1"},
    )
    assert otp_res.status_code == 200
    tokens = otp_res.json()
    assert tokens["expires_in_seconds"] == 1800

    # Expired JWT fails with 401 + Tamil message
    expired_jwt = create_access_token(
        profile_id="mem_x",
        group_id="grp_x",
        role="leader",
        device_id="dev_phone_1",
        ttl_seconds=-10,
    )
    me_expired = await http.get(
        "/v1/groups/me",
        headers={"Authorization": f"Bearer {expired_jwt}"},
    )
    assert me_expired.status_code == 401
    assert me_expired.json()["error"]["code"] == "TOKEN_EXPIRED"
    assert me_expired.json()["error"]["message_ta"]

    # Refresh token rejects wrong device_id
    wrong_dev = await http.post(
        "/v1/auth/refresh",
        json={"refresh_token": tokens["refresh_token"], "device_id": "dev_attacker"},
    )
    assert wrong_dev.status_code == 401
    assert wrong_dev.json()["error"]["code"] == "DEVICE_MISMATCH"

    # Valid refresh rotates token
    rotated = await http.post(
        "/v1/auth/refresh",
        json={"refresh_token": tokens["refresh_token"], "device_id": "dev_phone_1"},
    )
    assert rotated.status_code == 200
    new_refresh = rotated.json()["refresh_token"]
    assert new_refresh != tokens["refresh_token"]

    # Replaying already-used old refresh token fails and revokes rotated token too
    replayed = await http.post(
        "/v1/auth/refresh",
        json={"refresh_token": tokens["refresh_token"], "device_id": "dev_phone_1"},
    )
    assert replayed.status_code == 401
    assert replayed.json()["error"]["code"] == "REFRESH_TOKEN_REUSED"

    after_theft = await http.post(
        "/v1/auth/refresh",
        json={"refresh_token": new_refresh, "device_id": "dev_phone_1"},
    )
    assert after_theft.status_code == 401


@pytest.mark.asyncio
async def test_idempotency_app_version_and_qr_bundle(
    client: tuple[AsyncClient, async_sessionmaker[AsyncSession]],
) -> None:
    http, session_factory = client

    # Outdated app version fails loudly with 426 + Tamil guidance
    old_ver = await http.post(
        "/v1/auth/otp/request",
        json={"phone_e164": "+919876544444", "app_version": "0.0.9"},
    )
    assert old_ver.status_code == 426
    assert old_ver.json()["error"]["code"] == "UPGRADE_REQUIRED"
    assert old_ver.json()["error"]["message_ta"]

    ctx = await _bootstrap_group(http, session_factory)

    # QR bundle fits well inside 1024 bytes and verifies HMAC signature
    qr = ctx["join_qr_bundle"]
    assert len(qr.encode("utf-8")) <= MAX_QR_BUNDLE_BYTES
    verified = verify_offline_join_qr_bundle(qr)
    assert verified["gid"] == ctx["group_id"]
    with pytest.raises(ValueError, match="signature"):
        verify_offline_join_qr_bundle(f"{qr[:-2]}aa")

    # Non-sync POST without Idempotency-Key fails with 422
    no_idem = await http.post(
        "/v1/devices/register",
        headers={"Authorization": f"Bearer {ctx['leader_token']}"},
        json={"device_id": "dev_leader", "app_version": "0.1.0", "profile_ids": [ctx["leader_id"]]},
    )
    assert no_idem.status_code == 422
    assert no_idem.json()["error"]["code"] == "IDEMPOTENCY_KEY_REQUIRED"

    # With Idempotency-Key succeeds and replays identically
    first = await http.post(
        "/v1/devices/register",
        headers={
            "Authorization": f"Bearer {ctx['leader_token']}",
            "Idempotency-Key": "dev-reg-1",
        },
        json={"device_id": "dev_leader", "app_version": "0.1.0", "profile_ids": [ctx["leader_id"]]},
    )
    assert first.status_code == 201
    replay = await http.post(
        "/v1/devices/register",
        headers={
            "Authorization": f"Bearer {ctx['leader_token']}",
            "Idempotency-Key": "dev-reg-1",
        },
        json={"device_id": "dev_leader", "app_version": "0.1.0", "profile_ids": [ctx["leader_id"]]},
    )
    assert replay.status_code == 201
    assert replay.json() == first.json()

    # Reusing key on another route triggers conflict
    cross_route = await http.post(
        "/v1/groups",
        headers={
            "Authorization": f"Bearer {ctx['leader_token']}",
            "Idempotency-Key": "dev-reg-1",
        },
        json={"name": "Conflict", "village": "V", "district": "D"},
    )
    assert cross_route.status_code == 409
    assert cross_route.json()["error"]["code"] == "IDEMPOTENCY_KEY_CONFLICT"


@pytest.mark.asyncio
async def test_t_sec_1_rbac_and_group_tenancy(
    client: tuple[AsyncClient, async_sessionmaker[AsyncSession]],
) -> None:
    http, session_factory = client
    ctx = await _bootstrap_group(http, session_factory)
    group_id = ctx["group_id"]
    now_ms = int(time.time() * 1000)

    # Seed ledger and lines for Meena and Revathi + second tenant group
    async with session_factory() as db:
        db.add(
            Ledger(
                id="led_1",
                group_id=group_id,
                order_id="ord_1",
                rule_version=1,
                pool_paise=3500000,
                total_gross_paise=3500000,
                total_net_paise=3500000,
                residual_to_fund_paise=0,
                input_hash="h1",
                device_result_hash="h2",
                status="published",
                version=1,
                created_at=now_ms,
                updated_at=now_ms,
                origin_device_id="dev_leader",
            )
        )
        db.add_all(
            [
                LedgerLine(
                    id="ll_meena",
                    group_id=group_id,
                    ledger_id="led_1",
                    member_id="mem_a_meena",
                    kind="base",
                    units=40,
                    rate_paise=7000,
                    amount_paise=280000,
                    explanation_ta="40 பைகள் x ₹70 = ₹2,800",
                    explanation_en="40 units x Rs 70 = Rs 2800",
                    created_at=now_ms,
                    updated_at=now_ms,
                    origin_device_id="dev_leader",
                ),
                LedgerLine(
                    id="ll_revathi",
                    group_id=group_id,
                    ledger_id="led_1",
                    member_id="mem_b_revathi",
                    kind="base",
                    units=35,
                    rate_paise=7000,
                    amount_paise=245000,
                    explanation_ta="35 பைகள் x ₹70 = ₹2,450",
                    explanation_en="35 units x Rs 70 = Rs 2450",
                    created_at=now_ms,
                    updated_at=now_ms,
                    origin_device_id="dev_leader",
                ),
                Group(
                    id="grp_other",
                    name="Other SHG",
                    village="V",
                    district="D",
                    state="TN",
                    settings_json="{}",
                    created_at=now_ms,
                    updated_at=now_ms,
                    origin_device_id="dev_other",
                ),
            ]
        )
        await db.commit()

    meena_token = create_access_token(
        profile_id="mem_a_meena",
        group_id=group_id,
        role="member",
        device_id="dev_meena",
    )
    revathi_token = create_access_token(
        profile_id="mem_b_revathi",
        group_id=group_id,
        role="member",
        device_id="dev_revathi",
    )
    approver_token = create_access_token(
        profile_id="mem_approver_selvi",
        group_id=group_id,
        role="approver",
        device_id="dev_selvi",
    )
    operator_token = create_access_token(
        profile_id="op_support_1",
        group_id=group_id,
        role="operator",
        device_id="dev_ops",
    )
    other_leader_token = create_access_token(
        profile_id="mem_other_leader",
        group_id="grp_other",
        role="leader",
        device_id="dev_other",
    )

    # T-SEC-1: Member B requesting Member A's ledger line gets 403 Forbidden
    forbidden = await http.get(
        "/v1/ledger-lines/ll_meena",
        headers={"Authorization": f"Bearer {revathi_token}"},
    )
    assert forbidden.status_code == 403
    assert forbidden.json()["error"]["code"] == "FORBIDDEN"

    # Member A reading her own ledger line succeeds
    own = await http.get(
        "/v1/ledger-lines/ll_meena",
        headers={"Authorization": f"Bearer {meena_token}"},
    )
    assert own.status_code == 200
    assert own.json()["member_id"] == "mem_a_meena"

    # GET /v1/orders/ord_1/ledger returns only own lines to member, all lines to leader/approver
    member_ledger = await http.get(
        "/v1/orders/ord_1/ledger",
        headers={"Authorization": f"Bearer {meena_token}"},
    )
    assert member_ledger.status_code == 200
    assert [line["id"] for line in member_ledger.json()["lines"]] == ["ll_meena"]

    approver_ledger = await http.get(
        "/v1/orders/ord_1/ledger",
        headers={"Authorization": f"Bearer {approver_token}"},
    )
    assert approver_ledger.status_code == 200
    assert len(approver_ledger.json()["lines"]) == 2

    # Operator role cannot view member PII, ledgers, or access group sync endpoints (403)
    op_hdrs = {"Authorization": f"Bearer {operator_token}"}
    assert (await http.get("/v1/groups/me", headers=op_hdrs)).status_code == 403
    assert (await http.get("/v1/orders/ord_1/ledger", headers=op_hdrs)).status_code == 403
    assert (await http.get("/v1/ledger-lines/ll_meena", headers=op_hdrs)).status_code == 403
    assert (
        await http.post(
            "/v1/sync/push",
            headers=op_hdrs,
            json={"device_id": "dev_ops", "ops": []},
        )
    ).status_code == 403
    assert (await http.get("/v1/sync/pull?cursor=0", headers=op_hdrs)).status_code == 403
    assert (
        await http.post(
            "/v1/sync/ack",
            headers=op_hdrs,
            json={"device_id": "dev_ops", "cursor": 0, "acks": []},
        )
    ).status_code == 403

    # Member cannot create groups (403); approver & leader see full roster + join QR
    member_grp_post = await http.post(
        "/v1/groups",
        headers={"Authorization": f"Bearer {meena_token}", "Idempotency-Key": "mem-grp-deny"},
        json={"name": "MemberDenied", "village": "V", "district": "D"},
    )
    assert member_grp_post.status_code == 403

    approver_group = await http.get(
        "/v1/groups/me",
        headers={"Authorization": f"Bearer {approver_token}"},
    )
    assert approver_group.status_code == 200
    assert approver_group.json()["join_qr_bundle"] is not None
    assert len(approver_group.json()["members"]) == 4

    # Member role on /v1/groups/me sees only self and no join_qr_bundle
    meena_group = await http.get(
        "/v1/groups/me",
        headers={"Authorization": f"Bearer {meena_token}"},
    )
    assert meena_group.status_code == 200
    assert meena_group.json()["join_qr_bundle"] is None
    assert [m["id"] for m in meena_group.json()["members"]] == ["mem_a_meena"]

    # Tenancy isolation: Group 2 leader cannot see Group 1's ledger or group
    cross_tenant = await http.get(
        "/v1/orders/ord_1/ledger",
        headers={"Authorization": f"Bearer {other_leader_token}"},
    )
    assert cross_tenant.status_code == 404
