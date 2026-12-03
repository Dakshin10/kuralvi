from __future__ import annotations

import pytest
from httpx import AsyncClient
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.config import get_settings
from app.models import AllocationLine, DelayAlert, Member, ProgressEntry
from scripts.seed_demo import seed_demo_world


@pytest.mark.asyncio
async def test_seed_demo_world_and_daily_monitor_endpoint(
    client: tuple[AsyncClient, async_sessionmaker[AsyncSession]],
) -> None:
    http, session_factory = client
    async with session_factory() as db:
        summary1 = await seed_demo_world(db)
        assert summary1["status"] == "seeded"
        assert summary1["member_count"] == 15
        assert summary1["total_allocated"] == 500
        assert summary1["total_completed"] == 340

        # Idempotent second call does not duplicate rows
        summary2 = await seed_demo_world(db)
        assert summary2["status"] == "already_seeded"

        members_count = await db.scalar(select(func.count()).select_from(Member))
        alloc_count = await db.scalar(select(func.count()).select_from(AllocationLine))
        prog_total = await db.scalar(select(func.sum(ProgressEntry.units)))
    assert members_count == 15
    assert alloc_count == 15
    assert prog_total == 340

    # Secret protection on /v1/jobs/daily-monitor
    denied = await http.post("/v1/jobs/daily-monitor", headers={"X-Job-Secret": "wrong-secret"})
    assert denied.status_code == 403
    assert denied.json()["error"]["code"] == "FORBIDDEN"

    settings = get_settings()
    ok = await http.post(
        "/v1/jobs/daily-monitor",
        headers={"X-Job-Secret": settings.job_secret},
    )
    assert ok.status_code == 200
    body = ok.json()
    assert body["orders_scanned"] == 1
    assert body["alerts_created"] >= 1

    flagged_ids = {m["member_id"]: m for m in body["flagged_members"]}
    assert "mem_jaya" in flagged_ids
    assert flagged_ids["mem_jaya"]["days_late"] == 12
    assert flagged_ids["mem_jaya"]["severity"] == "high"

    # Re-running updates existing open DelayAlert cleanly rather than creating duplicates
    rerun = await http.post(
        "/v1/jobs/daily-monitor",
        headers={"X-Job-Secret": settings.job_secret},
    )
    assert rerun.status_code == 200
    assert rerun.json()["alerts_created"] == 0
    assert rerun.json()["alerts_updated"] >= 1

    async with session_factory() as db:
        jaya_alerts = await db.scalar(
            select(func.count())
            .select_from(DelayAlert)
            .where(DelayAlert.member_id == "mem_jaya")
        )
    assert jaya_alerts == 1
