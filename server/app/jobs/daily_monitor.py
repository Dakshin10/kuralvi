from __future__ import annotations

import json
import secrets
import time
import uuid
from datetime import UTC, date, datetime, timedelta
from typing import Annotated, Any

from fastapi import APIRouter, Depends, Header, status
from pydantic import BaseModel
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.config import get_settings
from app.db import get_db
from app.domain.forecast import MemberProgress, forecast_order
from app.domain.money import Err
from app.errors import AppError
from app.models import AllocationLine, DelayAlert, Order, ProgressEntry, SyncChange
from app.sync.service import GROUP_LEADER_ONLY_OWNER, serialize_row

router = APIRouter(tags=["jobs"])


class DailyMonitorRequest(BaseModel):
    as_of_date: str | None = None


async def run_daily_monitor(
    db: AsyncSession,
    *,
    as_of: date | None = None,
) -> dict[str, Any]:
    """Scan active orders using domain forecasting and persist/update DelayAlerts."""
    today = as_of or datetime.now(tz=UTC).date()
    now_ms = int(time.time() * 1000)

    orders = (
        await db.execute(
            select(Order).where(
                Order.deleted_at.is_(None),
                Order.status.in_(("confirmed", "allocated", "inProgress")),
            )
        )
    ).scalars().all()

    alerts_created = 0
    alerts_updated = 0
    flagged: list[dict[str, Any]] = []

    for order in orders:
        alloc_rows = (
            await db.execute(
                select(AllocationLine).where(
                    AllocationLine.group_id == order.group_id,
                    AllocationLine.order_id == order.id,
                    AllocationLine.deleted_at.is_(None),
                )
            )
        ).scalars().all()
        if not alloc_rows:
            continue

        latest_ver = max(a.allocation_version for a in alloc_rows)
        active_allocs = [a for a in alloc_rows if a.allocation_version == latest_ver]

        progress_rows = (
            await db.execute(
                select(ProgressEntry).where(
                    ProgressEntry.group_id == order.group_id,
                    ProgressEntry.order_id == order.id,
                    ProgressEntry.deleted_at.is_(None),
                )
            )
        ).scalars().all()

        completed_by_member: dict[str, int] = {}
        last_report_by_member: dict[str, date] = {}
        for entry in progress_rows:
            completed_by_member[entry.member_id] = (
                completed_by_member.get(entry.member_id, 0) + entry.units
            )
            try:
                entry_date = date.fromisoformat(entry.work_date)
                prev_date = last_report_by_member.get(entry.member_id)
                if prev_date is None or entry_date > prev_date:
                    last_report_by_member[entry.member_id] = entry_date
            except ValueError:
                pass

        created_date = datetime.fromtimestamp(order.created_at / 1000, tz=UTC).date()
        days_elapsed = max(1, (today - created_date).days)
        try:
            deadline_date = date.fromisoformat(order.deadline)
            days_remaining = max(0, (deadline_date - today).days)
        except ValueError:
            days_remaining = 0

        member_inputs: list[MemberProgress] = []
        for alloc in active_allocs:
            last_report = last_report_by_member.get(alloc.member_id, created_date)
            days_since = max(0, (today - last_report).days)
            member_inputs.append(
                MemberProgress(
                    member_id=alloc.member_id,
                    allocated_units=alloc.units,
                    completed_units=completed_by_member.get(alloc.member_id, 0),
                    days_since_last_report=days_since,
                )
            )

        forecast_res = forecast_order(
            members=member_inputs,
            days_elapsed=days_elapsed,
            days_remaining=days_remaining,
        )
        if isinstance(forecast_res, Err):
            continue

        forecast = forecast_res.value
        for mf in forecast.members:
            if not mf.at_risk:
                continue
            late_days = mf.days_late if mf.days_late is not None else max(1, days_remaining + 1)
            eta_days = mf.eta_days if mf.eta_days is not None else days_remaining + late_days
            forecast_finish = (today + timedelta(days=eta_days)).isoformat()
            severity = "high" if (late_days >= 3 or mf.no_report_flag) else "medium"

            existing_alert = (
                await db.execute(
                    select(DelayAlert).where(
                        DelayAlert.group_id == order.group_id,
                        DelayAlert.order_id == order.id,
                        DelayAlert.member_id == mf.member_id,
                        DelayAlert.status == "open",
                        DelayAlert.deleted_at.is_(None),
                    )
                )
            ).scalar_one_or_none()

            if existing_alert is None:
                alert = DelayAlert(
                    id=f"alt_{uuid.uuid4().hex[:16]}",
                    group_id=order.group_id,
                    order_id=order.id,
                    member_id=mf.member_id,
                    forecast_finish=forecast_finish,
                    days_late=late_days,
                    severity=severity,
                    status="open",
                    version=1,
                    created_at=now_ms,
                    updated_at=now_ms,
                    deleted_at=None,
                    origin_device_id="server-daily-monitor",
                )
                db.add(alert)
                alerts_created += 1
            else:
                alert = existing_alert
                alert.forecast_finish = forecast_finish
                alert.days_late = late_days
                alert.severity = severity
                alert.version += 1
                alert.updated_at = now_ms
                alerts_updated += 1

            await db.flush()
            db.add(
                SyncChange(
                    group_id=order.group_id,
                    entity="delay_alert",
                    entity_id=alert.id,
                    owner_member_id=GROUP_LEADER_ONLY_OWNER,
                    version=alert.version,
                    data_json=json.dumps(
                        serialize_row(alert), separators=(",", ":"), sort_keys=True
                    ),
                    deleted=False,
                    created_at=now_ms,
                )
            )
            flagged.append(
                {
                    "group_id": order.group_id,
                    "order_id": order.id,
                    "member_id": mf.member_id,
                    "days_late": late_days,
                    "no_report_flag": mf.no_report_flag,
                    "severity": severity,
                }
            )

    await db.commit()
    return {
        "as_of_date": today.isoformat(),
        "orders_scanned": len(orders),
        "alerts_created": alerts_created,
        "alerts_updated": alerts_updated,
        "flagged_members": flagged,
    }


@router.post("/v1/jobs/daily-monitor")
async def trigger_daily_monitor(
    db: Annotated[AsyncSession, Depends(get_db)],
    payload: DailyMonitorRequest | None = None,
    x_job_secret: Annotated[str | None, Header()] = None,
) -> dict[str, Any]:
    settings = get_settings()
    if not x_job_secret or not secrets.compare_digest(x_job_secret, settings.job_secret):
        raise AppError(
            code="FORBIDDEN",
            message="Valid X-Job-Secret header is required.",
            message_ta="சரியான பணி ரகசியக் குறியீடு தேவை.",
            status_code=status.HTTP_403_FORBIDDEN,
        )
    as_of: date | None = None
    if payload is not None and payload.as_of_date:
        as_of = date.fromisoformat(payload.as_of_date)
    return await run_daily_monitor(db, as_of=as_of)
