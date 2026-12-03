from __future__ import annotations

import json
import time

import pytest
from httpx import AsyncClient
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.auth.service import create_access_token
from app.models import Group, Member, OpsApplied, ProgressEntry
from app.observability import _redact_pii


async def _seed_sync_group(session_factory: async_sessionmaker[AsyncSession]) -> str:
    group_id = "grp_sync_mullai"
    now_ms = int(time.time() * 1000)
    async with session_factory() as db:
        db.add(
            Group(
                id=group_id,
                name="Mullai Sync SHG",
                village="Thondamuthur",
                district="Coimbatore",
                state="TN",
                settings_json="{}",
                created_at=now_ms,
                updated_at=now_ms,
                origin_device_id="seed",
            )
        )
        db.add_all(
            [
                Member(
                    id="mem_kavitha",
                    group_id=group_id,
                    display_name="Kavitha",
                    display_name_ta="கவிதா",
                    phone_e164="+919800000001",
                    role="leader",
                    daily_rate_units=2,
                    created_at=now_ms,
                    updated_at=now_ms,
                    origin_device_id="seed",
                ),
                Member(
                    id="mem_meena",
                    group_id=group_id,
                    display_name="Meena",
                    display_name_ta="மீனா",
                    phone_e164="+919800000002",
                    role="member",
                    daily_rate_units=2,
                    created_at=now_ms,
                    updated_at=now_ms,
                    origin_device_id="seed",
                ),
                Member(
                    id="mem_revathi",
                    group_id=group_id,
                    display_name="Revathi",
                    display_name_ta="ரேவதி",
                    phone_e164="+919800000003",
                    role="member",
                    daily_rate_units=2,
                    created_at=now_ms,
                    updated_at=now_ms,
                    origin_device_id="seed",
                ),
            ]
        )
        await db.commit()
    return group_id


def _progress_op(
    op_id: str,
    entity_id: str,
    member_id: str,
    units: int,
    now_ms: int,
) -> dict[str, object]:
    return {
        "op_id": op_id,
        "entity": "progress_entry",
        "entity_id": entity_id,
        "base_version": 0,
        "op_type": "create",
        "payload": {
            "order_id": "ord_sync_1",
            "member_id": member_id,
            "work_date": "2026-12-03",
            "units": units,
            "channel": "voice",
        },
        "created_at": now_ms,
    }


@pytest.mark.asyncio
async def test_t_sync_1_duplicate_batch_idempotent(
    client: tuple[AsyncClient, async_sessionmaker[AsyncSession]],
) -> None:
    http, session_factory = client
    group_id = await _seed_sync_group(session_factory)
    meena_token = create_access_token(
        profile_id="mem_meena",
        group_id=group_id,
        role="member",
        device_id="dev_meena",
    )
    now_ms = int(time.time() * 1000)
    batch = {
        "device_id": "dev_meena",
        "ops": [_progress_op("op_dup_1", "prg_dup_1", "mem_meena", 4, now_ms)],
    }

    first = await http.post(
        "/v1/sync/push",
        headers={"Authorization": f"Bearer {meena_token}"},
        json=batch,
    )
    assert first.status_code == 200
    r1 = first.json()["results"][0]
    assert r1["status"] == "applied"
    assert isinstance(r1["server_seq"], int)

    replay = await http.post(
        "/v1/sync/push",
        headers={"Authorization": f"Bearer {meena_token}"},
        json=batch,
    )
    assert replay.status_code == 200
    r2 = replay.json()["results"][0]
    assert r2["status"] == "duplicate"
    assert r2["server_seq"] == r1["server_seq"]

    async with session_factory() as db:
        prg_count = await db.scalar(select(func.count()).select_from(ProgressEntry))
        ops_count = await db.scalar(select(func.count()).select_from(OpsApplied))
    assert prg_count == 1
    assert ops_count == 1


@pytest.mark.asyncio
async def test_t_sync_2_stale_version_conflict_and_current_state(
    client: tuple[AsyncClient, async_sessionmaker[AsyncSession]],
) -> None:
    http, session_factory = client
    group_id = await _seed_sync_group(session_factory)
    leader_p1 = create_access_token(
        profile_id="mem_kavitha",
        group_id=group_id,
        role="leader",
        device_id="dev_phone_1",
    )
    leader_p2 = create_access_token(
        profile_id="mem_kavitha",
        group_id=group_id,
        role="leader",
        device_id="dev_phone_2",
    )
    now_ms = int(time.time() * 1000)

    # Phone 1 creates order v1 and updates quantity 40 -> 35 (v2)
    create_resp = await http.post(
        "/v1/sync/push",
        headers={"Authorization": f"Bearer {leader_p1}"},
        json={
            "device_id": "dev_phone_1",
            "ops": [
                {
                    "op_id": "op_ord_c1",
                    "entity": "order",
                    "entity_id": "ord_conflict",
                    "base_version": 0,
                    "op_type": "create",
                    "payload": {
                        "product_name": "Tote Bags",
                        "product_name_ta": "துணிப் பைகள்",
                        "quantity": 35,
                        "order_value_paise": 350000,
                        "deadline": "2026-12-20",
                        "status": "confirmed",
                        "intake_channel": "voice",
                    },
                    "created_at": now_ms,
                }
            ],
        },
    )
    assert create_resp.status_code == 200
    assert create_resp.json()["results"][0]["new_version"] == 1

    update_p1 = await http.post(
        "/v1/sync/push",
        headers={"Authorization": f"Bearer {leader_p1}"},
        json={
            "device_id": "dev_phone_1",
            "ops": [
                {
                    "op_id": "op_ord_u1",
                    "entity": "order",
                    "entity_id": "ord_conflict",
                    "base_version": 1,
                    "op_type": "update",
                    "payload": {"quantity": 35, "status": "allocated"},
                    "created_at": now_ms + 100,
                }
            ],
        },
    )
    assert update_p1.json()["results"][0]["new_version"] == 2

    # Phone 2 offline with base_version=1 attempts conflicting update quantity=40 -> STALE_VERSION
    stale_p2 = await http.post(
        "/v1/sync/push",
        headers={"Authorization": f"Bearer {leader_p2}"},
        json={
            "device_id": "dev_phone_2",
            "ops": [
                {
                    "op_id": "op_ord_u2_stale",
                    "entity": "order",
                    "entity_id": "ord_conflict",
                    "base_version": 1,
                    "op_type": "update",
                    "payload": {"quantity": 40},
                    "created_at": now_ms + 200,
                }
            ],
        },
    )
    stale_res = stale_p2.json()["results"][0]
    assert stale_res["status"] == "stale_version"
    assert stale_res["error_code"] == "STALE_VERSION"
    assert stale_res["current_version"] == 2
    assert stale_res["current_data"]["quantity"] == 35
    assert stale_res["current_data"]["status"] == "allocated"

    # Phone 2 retries against current_version=2 -> succeeds v3
    resolved_p2 = await http.post(
        "/v1/sync/push",
        headers={"Authorization": f"Bearer {leader_p2}"},
        json={
            "device_id": "dev_phone_2",
            "ops": [
                {
                    "op_id": "op_ord_u2_resolved",
                    "entity": "order",
                    "entity_id": "ord_conflict",
                    "base_version": 2,
                    "op_type": "update",
                    "payload": {"quantity": 40},
                    "created_at": now_ms + 300,
                }
            ],
        },
    )
    assert resolved_p2.json()["results"][0]["status"] == "applied"
    assert resolved_p2.json()["results"][0]["new_version"] == 3


@pytest.mark.asyncio
async def test_t_sync_3_and_4_concurrent_progress_role_scoped_pull_and_ack(
    client: tuple[AsyncClient, async_sessionmaker[AsyncSession]],
) -> None:
    http, session_factory = client
    group_id = await _seed_sync_group(session_factory)
    kavitha_tok = create_access_token(
        profile_id="mem_kavitha",
        group_id=group_id,
        role="leader",
        device_id="dev_kavitha",
    )
    meena_tok = create_access_token(
        profile_id="mem_meena",
        group_id=group_id,
        role="member",
        device_id="dev_meena",
    )
    revathi_tok = create_access_token(
        profile_id="mem_revathi",
        group_id=group_id,
        role="member",
        device_id="dev_revathi",
    )
    now_ms = int(time.time() * 1000)

    # T-SYNC-3: 3 phones log progress offline concurrently + leader pushes announcement & receipt
    for tok, dev, op in [
        (meena_tok, "dev_meena", _progress_op("op_m1", "prg_m1", "mem_meena", 5, now_ms)),
        (revathi_tok, "dev_revathi", _progress_op("op_r1", "prg_r1", "mem_revathi", 7, now_ms)),
        (
            kavitha_tok,
            "dev_kavitha",
            {
                "op_id": "op_ann_1",
                "entity": "announcement",
                "entity_id": "ann_1",
                "base_version": 0,
                "op_type": "create",
                "payload": {
                    "author_profile_id": "mem_kavitha",
                    "text_ta": "வணக்கம்",
                    "text_en": "Hello",
                },
                "created_at": now_ms,
            },
        ),
        (
            kavitha_tok,
            "dev_kavitha",
            {
                "op_id": "op_rcpt_1",
                "entity": "announcement_receipt",
                "entity_id": "rcpt_meena_1",
                "base_version": 0,
                "op_type": "create",
                "payload": {"announcement_id": "ann_1", "member_id": "mem_meena"},
                "created_at": now_ms,
            },
        ),
        (kavitha_tok, "dev_kavitha", _progress_op("op_k1", "prg_k1", "mem_meena", 3, now_ms)),
    ]:
        res = await http.post(
            "/v1/sync/push",
            headers={"Authorization": f"Bearer {tok}"},
            json={"device_id": dev, "ops": [op]},
        )
        assert res.status_code == 200
        assert res.json()["results"][0]["status"] == "applied"

    # T-SYNC-4: Meena pulls from cursor=0 -> sees announcement, receipt, & ONLY Meena's progress
    pull_meena = await http.get(
        "/v1/sync/pull?cursor=0",
        headers={"Authorization": f"Bearer {meena_tok}"},
    )
    assert pull_meena.status_code == 200
    meena_data = pull_meena.json()
    entity_ids = [c["entity_id"] for c in meena_data["changes"]]
    assert "ann_1" in entity_ids
    assert "prg_m1" in entity_ids
    assert "prg_k1" in entity_ids
    assert "prg_r1" not in entity_ids  # Role-scoped: Revathi's progress excluded!
    seqs = [c["server_seq"] for c in meena_data["changes"]]
    assert seqs == sorted(seqs)

    # Incremental pull returns empty until new changes arrive
    pull_next = await http.get(
        f"/v1/sync/pull?cursor={meena_data['next_cursor']}",
        headers={"Authorization": f"Bearer {meena_tok}"},
    )
    assert pull_next.status_code == 200
    assert pull_next.json()["changes"] == []

    # Ack delivered announcement receipt transitions synced -> delivered for leader pull
    ack = await http.post(
        "/v1/sync/ack",
        headers={"Authorization": f"Bearer {meena_tok}"},
        json={
            "device_id": "dev_meena",
            "cursor": meena_data["next_cursor"],
            "acks": [{"entity": "announcement_receipt", "entity_id": "rcpt_meena_1"}],
        },
    )
    assert ack.status_code == 200
    assert ack.json()["acked"] == 1

    leader_pull = await http.get(
        f"/v1/sync/pull?cursor={meena_data['next_cursor']}",
        headers={"Authorization": f"Bearer {kavitha_tok}"},
    )
    receipt_changes = [
        c for c in leader_pull.json()["changes"] if c["entity_id"] == "rcpt_meena_1"
    ]
    assert len(receipt_changes) == 1
    assert receipt_changes[0]["data"]["delivered_at"] is not None


@pytest.mark.asyncio
async def test_partial_success_limits_rate_limit_metrics_and_pii(
    client: tuple[AsyncClient, async_sessionmaker[AsyncSession]],
) -> None:
    http, session_factory = client
    group_id = await _seed_sync_group(session_factory)
    meena_tok = create_access_token(
        profile_id="mem_meena",
        group_id=group_id,
        role="member",
        device_id="dev_meena",
    )
    now_ms = int(time.time() * 1000)

    # Partial success: op 1 valid, op 2 forbidden (member modifying order)
    partial = await http.post(
        "/v1/sync/push",
        headers={
            "Authorization": f"Bearer {meena_tok}",
            "X-Request-Id": "req_trace_42",
        },
        json={
            "device_id": "dev_meena",
            "ops": [
                _progress_op("op_ok_1", "prg_ok_1", "mem_meena", 6, now_ms),
                {
                    "op_id": "op_forbid_1",
                    "entity": "order",
                    "entity_id": "ord_nope",
                    "base_version": 0,
                    "op_type": "create",
                    "payload": {"product_name": "X"},
                    "created_at": now_ms,
                },
            ],
        },
    )
    assert partial.status_code == 200
    assert partial.headers["X-Request-Id"] == "req_trace_42"
    results = partial.json()["results"]
    assert results[0]["status"] == "applied"
    assert results[1]["status"] == "rejected"
    assert results[1]["error_code"] == "FORBIDDEN"

    # Batch > 200 ops rejected cleanly with message_ta
    too_many = await http.post(
        "/v1/sync/push",
        headers={"Authorization": f"Bearer {meena_tok}"},
        json={
            "device_id": "dev_meena",
            "ops": [
                _progress_op(f"op_m_{i}", f"prg_m_{i}", "mem_meena", 1, now_ms)
                for i in range(201)
            ],
        },
    )
    assert too_many.status_code == 422
    assert too_many.json()["error"]["code"] == "TOO_MANY_OPS"
    assert too_many.json()["error"]["message_ta"]

    # Batch > 512 KB rejected with 413 + message_ta
    huge_payload = json.dumps(
        {
            "device_id": "dev_meena",
            "ops": [
                {
                    "op_id": "op_huge",
                    "entity": "progress_entry",
                    "entity_id": "prg_huge",
                    "base_version": 0,
                    "op_type": "create",
                    "payload": {
                        "order_id": "ord_1",
                        "member_id": "mem_meena",
                        "work_date": "2026-12-03",
                        "units": 2,
                        "channel": "voice",
                        "transcript": "x" * 530_000,
                    },
                    "created_at": now_ms,
                }
            ],
        }
    )
    too_large = await http.post(
        "/v1/sync/push",
        headers={"Authorization": f"Bearer {meena_tok}", "Content-Type": "application/json"},
        content=huge_payload,
    )
    assert too_large.status_code == 413
    assert too_large.json()["error"]["code"] == "BATCH_TOO_LARGE"
    assert too_large.json()["error"]["message_ta"]

    # /metrics exposes Prometheus RED + sync counters
    metrics_resp = await http.get("/metrics")
    assert metrics_resp.status_code == 200
    assert "sync_ops_applied_total" in metrics_resp.text
    assert "sync_stale_rejections_total" in metrics_resp.text

    # structlog PII redactor strips sensitive keys
    redacted = _redact_pii(
        None,
        "info",
        {"event": "sync", "phone_e164": "+919999999999", "transcript": "secret", "count": 2},
    )
    assert redacted["phone_e164"] == "[REDACTED]"
    assert redacted["transcript"] == "[REDACTED]"
    assert redacted["count"] == 2

    # Rate limit on /v1/sync/pull (60/min)
    hdrs = {"Authorization": f"Bearer {meena_tok}"}
    for _ in range(60):
        r = await http.get("/v1/sync/pull?cursor=0", headers=hdrs)
        assert r.status_code == 200
    r61 = await http.get("/v1/sync/pull?cursor=0", headers=hdrs)
    assert r61.status_code == 429
    assert r61.json()["error"]["code"] == "RATE_LIMITED"
    assert r61.json()["error"]["message_ta"]
