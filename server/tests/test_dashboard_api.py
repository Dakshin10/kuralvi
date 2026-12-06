from __future__ import annotations

import json
import time
import uuid

import pytest
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.auth.service import create_access_token
from app.models import AuditLog, Consent, Proposal
from scripts.seed_demo import seed_demo_world


def _headers(
    profile_id: str, group_id: str, role: str, *, idem: str | None = None
) -> dict[str, str]:
    token = create_access_token(
        profile_id=profile_id,
        group_id=group_id,
        role=role,
        device_id="dev_web_dash",
        phone_e164="+919000001000",
    )
    h = {
        "Authorization": f"Bearer {token}",
        "X-App-Version": "0.1.0",
    }
    if idem is not None:
        h["Idempotency-Key"] = idem
    return h


@pytest.mark.asyncio
async def test_dashboard_summary_orders_members_audit_on_seeded_demo(
    client: tuple[AsyncClient, async_sessionmaker[AsyncSession]],
) -> None:
    http_client, session_factory = client
    async with session_factory() as db:
        await seed_demo_world(db)
        now_ms = int(time.time() * 1000)
        db.add(
            Consent(
                id=f"con_{uuid.uuid4().hex[:12]}",
                group_id="grp_mullai",
                member_id="mem_kavitha",
                purpose="cloud_ai",
                granted=True,
                method="voice",
                witness_profile_id=None,
                transcript_hash="sha256:consent",
                granted_at=now_ms,
                revoked_at=None,
                version=1,
                created_at=now_ms,
                updated_at=now_ms,
                deleted_at=None,
                origin_device_id="seed",
            )
        )
        db.add(
            Proposal(
                id="prop_dash_001",
                group_id="grp_mullai",
                order_id="ord_mullai_001",
                kind="reassignment",
                payload_json=json.dumps({"from": "mem_jaya", "to": "mem_lakshmi", "units": 12}),
                reasons_json=json.dumps(
                    {"ta": "ஜெயா பின்தங்கியுள்ளார்", "en": "Jaya is behind schedule"}
                ),
                status="pending",
                created_by="agent",
                decided_by_profile_id=None,
                decided_at=None,
                expires_at=now_ms + 3600_000,
                version=1,
                created_at=now_ms,
                updated_at=now_ms,
                deleted_at=None,
                origin_device_id="seed",
            )
        )
        db.add(
            AuditLog(
                id=f"aud_{uuid.uuid4().hex[:12]}",
                group_id="grp_mullai",
                at=now_ms,
                actor_profile_id="mem_kavitha",
                actor_kind="human",
                action="approve_allocation",
                entity="order",
                entity_id="ord_mullai_001",
                before_json=None,
                after_json=json.dumps({"allocation_version": 1}),
                proposal_id=None,
                device_id="seed",
                prev_hash="0" * 64,
                row_hash="a" * 64,
            )
        )
        await db.commit()

    # Member role cannot access web dashboard endpoints
    mem_res = await http_client.get(
        "/v1/dashboard/summary",
        headers=_headers("mem_meena", "grp_mullai", "member"),
    )
    assert mem_res.status_code == 403

    # Operator can read summary ("Assisted mode"), orders, members, audit
    op_res = await http_client.get(
        "/v1/dashboard/summary",
        headers=_headers("mem_selvi", "grp_mullai", "operator"),
    )
    assert op_res.status_code == 200

    # Leader gets full summary with 15 members, ~68% progress (340/500), behind Jaya
    ldr_headers = _headers("mem_kavitha", "grp_mullai", "leader")
    sum_res = await http_client.get("/v1/dashboard/summary", headers=ldr_headers)
    assert sum_res.status_code == 200
    summary = sum_res.json()
    assert summary["group"]["id"] == "grp_mullai"
    assert summary["group"]["cloud_ai_consented"] is True
    assert summary["kpis"]["active_orders_count"] >= 1
    assert summary["kpis"]["group_progress_pct"] == 68
    assert len(summary["production_progress"]) == 15
    assert any(
        r["member_id"] == "mem_jaya" and r["risk"] in {"behind", "at_risk"}
        for r in summary["production_progress"]
    )
    assert len(summary["agent_inbox"]) == 1
    assert len(summary["recent_activity"]) >= 1

    # Orders list & detail tabs
    orders_res = await http_client.get("/v1/dashboard/orders", headers=ldr_headers)
    assert orders_res.status_code == 200
    orders = orders_res.json()["items"]
    assert len(orders) >= 1
    assert orders[0]["completed_units"] == 340

    det_res = await http_client.get(
        "/v1/dashboard/orders/ord_mullai_001", headers=ldr_headers
    )
    assert det_res.status_code == 200
    detail = det_res.json()
    assert len(detail["allocation_versions"]) == 1
    assert detail["allocation_versions"][0]["version"] == 1
    assert len(detail["daily_progress"]) >= 1
    assert detail["daily_progress"][-1]["cumulative_units"] == 340

    # Members list minimizes phone numbers
    mem_list_res = await http_client.get("/v1/dashboard/members", headers=ldr_headers)
    assert mem_list_res.status_code == 200
    members = mem_list_res.json()["items"]
    assert len(members) == 15
    assert all("phone" not in json.dumps(m).lower() for m in members)

    # Audit endpoint
    aud_res = await http_client.get("/v1/dashboard/audit", headers=ldr_headers)
    assert aud_res.status_code == 200
    assert any(a["action"] == "approve_allocation" for a in aud_res.json()["items"])

    # Announcements post + get
    ann_post = await http_client.post(
        "/v1/dashboard/announcements",
        headers=_headers("mem_kavitha", "grp_mullai", "leader", idem="idem_ann_web"),
        json={"text_ta": "நாளை கூட்டம்", "text_en": "Meeting tomorrow"},
    )
    assert ann_post.status_code == 201
    ann_get = await http_client.get("/v1/dashboard/announcements", headers=ldr_headers)
    assert ann_get.status_code == 200
    assert any(a["text_en"] == "Meeting tomorrow" for a in ann_get.json()["items"])


@pytest.mark.asyncio
async def test_leader_only_write_endpoints(
    client: tuple[AsyncClient, async_sessionmaker[AsyncSession]],
) -> None:
    http_client, session_factory = client
    async with session_factory() as db:
        await seed_demo_world(db)

    ldr_headers = _headers("mem_kavitha", "grp_mullai", "leader")
    op_headers = _headers("mem_selvi", "grp_mullai", "operator")

    # Non-leader cannot create an order or member
    forbidden_res = await http_client.post(
        "/v1/dashboard/orders",
        headers=op_headers,
        json={
            "product_name": "Unauthorized",
            "buyer_name": "Test",
            "quantity": 10,
            "rate_paise_per_unit": 5000,
            "order_value_paise": 50000,
            "deadline": "2026-12-30",
        },
    )
    assert forbidden_res.status_code == 403

    # Leader creates order with auto-allocation
    create_res = await http_client.post(
        "/v1/dashboard/orders",
        headers=ldr_headers,
        json={
            "product_name": "Bamboo Baskets",
            "product_name_ta": "மூங்கில் கூடை",
            "buyer_name": "TN Crafts",
            "quantity": 100,
            "rate_paise_per_unit": 8000,
            "order_value_paise": 1000000,
            "materials_paise": 100000,
            "other_expenses_paise": 50000,
            "deadline": "2026-12-30",
            "notes": "Pack in bundles of 10",
            "auto_allocate": True,
        },
    )
    assert create_res.status_code == 201
    new_order = create_res.json()
    new_id = new_order["id"]

    # Leader updates status and allocation
    patch_res = await http_client.patch(
        f"/v1/dashboard/orders/{new_id}",
        headers=ldr_headers,
        json={"status": "inProgress", "notes": "Updated note"},
    )
    assert patch_res.status_code == 200
    assert patch_res.json()["status"] == "inProgress"

    alloc_res = await http_client.post(
        f"/v1/dashboard/orders/{new_id}/allocation",
        headers=ldr_headers,
        json={
            "lines": [
                {"member_id": "mem_meena", "units": 60, "reason_en": "Leader split"},
                {"member_id": "mem_lakshmi", "units": 40, "reason_en": "Leader split"},
            ]
        },
    )
    assert alloc_res.status_code == 200
    assert len(alloc_res.json()["allocation_versions"]) == 2
    assert alloc_res.json()["notes"] == "Updated note"

    # Leader records member progress
    prog_res = await http_client.post(
        f"/v1/dashboard/orders/{new_id}/progress",
        headers=ldr_headers,
        json={"member_id": "mem_meena", "units": 25},
    )
    assert prog_res.status_code == 200
    assert prog_res.json()["order"]["completed_units"] == 25

    # Leader adds & updates member
    mem_add = await http_client.post(
        "/v1/dashboard/members",
        headers=ldr_headers,
        json={
            "display_name": "Subha",
            "display_name_ta": "சுபா",
            "phone_e164": "+919000001099",
            "daily_rate_units": 4,
            "cloud_ai_consented": True,
        },
    )
    assert mem_add.status_code == 201
    subha_id = mem_add.json()["id"]

    mem_patch = await http_client.patch(
        f"/v1/dashboard/members/{subha_id}",
        headers=ldr_headers,
        json={"daily_rate_units": 5, "active": False},
    )
    assert mem_patch.status_code == 200
    assert mem_patch.json()["daily_rate_units"] == 5
    assert mem_patch.json()["active"] is False

    # Leader updates group profile
    grp_patch = await http_client.patch(
        "/v1/dashboard/group",
        headers=ldr_headers,
        json={"village": "Perur"},
    )
    assert grp_patch.status_code == 200
    assert grp_patch.json()["village"] == "Perur"
