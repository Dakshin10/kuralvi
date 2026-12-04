from __future__ import annotations

import json
import uuid
from datetime import UTC, date, datetime

from fastapi import status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth.deps import CurrentUser
from app.dashboard.schemas import (
    DashboardActivityItemOut,
    DashboardAllocationLineOut,
    DashboardAllocationVersionOut,
    DashboardAnnouncementIn,
    DashboardAnnouncementOut,
    DashboardAnnouncementsOut,
    DashboardAuditOut,
    DashboardDailyProgressPointOut,
    DashboardGroupOut,
    DashboardKpisOut,
    DashboardMemberItemOut,
    DashboardMembersOut,
    DashboardOrderDetailOut,
    DashboardOrdersOut,
    DashboardOrderSummaryOut,
    DashboardProgressRowOut,
    DashboardProposalItemOut,
    DashboardSummaryOut,
)
from app.domain.forecast import MemberProgress, forecast_order
from app.domain.money import Err
from app.errors import AppError
from app.ledger.service import append_server_audit_log
from app.models import (
    AllocationLine,
    Announcement,
    AnnouncementReceipt,
    AuditLog,
    Consent,
    Device,
    Group,
    Ledger,
    LedgerLine,
    Member,
    OpsApplied,
    Order,
    PayoutBatch,
    ProgressEntry,
    Proposal,
    SyncChange,
)
from app.sync.service import serialize_row

ACTIVE_ORDER_STATUSES = {"draft", "confirmed", "allocated", "inProgress", "delayed", "ready"}


def _member_map(members: list[Member]) -> dict[str, Member]:
    return {m.id: m for m in members}


def _forecast_for_order(
    *,
    order: Order,
    active_allocs: list[AllocationLine],
    progress_rows: list[ProgressEntry],
    members_by_id: dict[str, Member],
    today: date,
) -> tuple[list[DashboardProgressRowOut], int, int]:
    completed_by_member: dict[str, int] = {}
    last_report_by_member: dict[str, date] = {}
    for p in progress_rows:
        completed_by_member[p.member_id] = completed_by_member.get(p.member_id, 0) + p.units
        try:
            p_date = date.fromisoformat(p.work_date)
            prev = last_report_by_member.get(p.member_id)
            if prev is None or p_date > prev:
                last_report_by_member[p.member_id] = p_date
        except ValueError:
            pass

    created_d = datetime.fromtimestamp(order.created_at / 1000, tz=UTC).date()
    days_elapsed = max(1, (today - created_d).days)
    try:
        deadline_d = date.fromisoformat(order.deadline)
        days_remaining = max(0, (deadline_d - today).days)
    except ValueError:
        days_remaining = 0

    forecast_inputs: list[MemberProgress] = []
    for alloc in active_allocs:
        last_rep = last_report_by_member.get(alloc.member_id, created_d)
        forecast_inputs.append(
            MemberProgress(
                member_id=alloc.member_id,
                allocated_units=alloc.units,
                completed_units=completed_by_member.get(alloc.member_id, 0),
                days_since_last_report=max(0, (today - last_rep).days),
            )
        )

    fc_map: dict[str, tuple[int | None, bool, bool]] = {}
    if forecast_inputs:
        res = forecast_order(
            members=forecast_inputs,
            days_elapsed=days_elapsed,
            days_remaining=days_remaining,
        )
        if not isinstance(res, Err):
            for mf in res.value.members:
                fc_map[mf.member_id] = (mf.eta_days, mf.at_risk, mf.no_report_flag)

    rows: list[DashboardProgressRowOut] = []
    for alloc in active_allocs:
        mem = members_by_id.get(alloc.member_id)
        done = completed_by_member.get(alloc.member_id, 0)
        rem = max(0, alloc.units - done)
        eta_days, at_risk, no_report = fc_map.get(alloc.member_id, (0, False, False))
        risk = "behind" if (at_risk or no_report) else "on_track"
        rows.append(
            DashboardProgressRowOut(
                member_id=alloc.member_id,
                display_name=mem.display_name if mem else alloc.member_id,
                display_name_ta=mem.display_name_ta if mem else alloc.member_id,
                order_id=order.id,
                product_name=order.product_name,
                assigned_units=alloc.units,
                completed_units=done,
                daily_rate_units=mem.daily_rate_units if mem else 2,
                remaining_units=rem,
                days_remaining=days_remaining,
                eta_days=eta_days,
                risk=risk,
            )
        )
    rows.sort(key=lambda r: (0 if r.risk != "on_track" else 1, -r.remaining_units))
    return rows, days_elapsed, days_remaining


def _serialize_activity(
    row: AuditLog, members_by_id: dict[str, Member]
) -> DashboardActivityItemOut:
    actor = members_by_id.get(row.actor_profile_id)
    actor_name = actor.display_name if actor is not None else row.actor_profile_id
    return DashboardActivityItemOut(
        id=row.id,
        at=row.at,
        actor_profile_id=row.actor_profile_id,
        actor_name=actor_name,
        actor_kind=row.actor_kind,
        action=row.action,
        entity=row.entity,
        entity_id=row.entity_id,
        after_json=row.after_json,
    )


async def _load_cloud_ai_consents(
    db: AsyncSession, group_id: str
) -> dict[str, bool]:
    consents = (
        await db.execute(
            select(Consent)
            .where(
                Consent.group_id == group_id,
                Consent.purpose == "cloud_ai",
                Consent.deleted_at.is_(None),
            )
            .order_by(Consent.updated_at.asc())
        )
    ).scalars().all()
    state: dict[str, bool] = {}
    for c in consents:
        state[c.member_id] = bool(c.granted and c.revoked_at is None)
    return state


async def build_dashboard_summary(
    db: AsyncSession, *, user: CurrentUser, now_ms: int
) -> DashboardSummaryOut:
    group = (
        await db.execute(
            select(Group).where(Group.id == user.group_id, Group.deleted_at.is_(None))
        )
    ).scalar_one_or_none()
    if group is None:
        raise AppError(
            code="GROUP_NOT_FOUND",
            message="Group not found.",
            message_ta="குழு காணப்படவில்லை.",
            status_code=status.HTTP_404_NOT_FOUND,
        )

    members = list(
        (
            await db.execute(
                select(Member).where(Member.group_id == user.group_id, Member.deleted_at.is_(None))
            )
        )
        .scalars()
        .all()
    )
    members_by_id = _member_map(members)
    consent_by_member = await _load_cloud_ai_consents(db, user.group_id)
    user_consented = consent_by_member.get(
        user.profile_id,
        any(consent_by_member.get(m.id, False) for m in members if m.role == "leader"),
    )

    orders = list(
        (
            await db.execute(
                select(Order)
                .where(Order.group_id == user.group_id, Order.deleted_at.is_(None))
                .order_by(Order.created_at.desc())
            )
        )
        .scalars()
        .all()
    )
    active_orders = [o for o in orders if o.status in ACTIVE_ORDER_STATUSES]

    today = datetime.now(tz=UTC).date()
    progress_rows: list[DashboardProgressRowOut] = []
    total_qty = 0
    total_done = 0

    for o in active_orders:
        allocs = list(
            (
                await db.execute(
                    select(AllocationLine).where(
                        AllocationLine.group_id == user.group_id,
                        AllocationLine.order_id == o.id,
                        AllocationLine.deleted_at.is_(None),
                    )
                )
            )
            .scalars()
            .all()
        )
        latest_ver = max((a.allocation_version for a in allocs), default=0)
        active_allocs = [a for a in allocs if a.allocation_version == latest_ver]
        p_entries = list(
            (
                await db.execute(
                    select(ProgressEntry).where(
                        ProgressEntry.group_id == user.group_id,
                        ProgressEntry.order_id == o.id,
                        ProgressEntry.deleted_at.is_(None),
                    )
                )
            )
            .scalars()
            .all()
        )
        rows, _, _ = _forecast_for_order(
            order=o,
            active_allocs=active_allocs,
            progress_rows=p_entries,
            members_by_id=members_by_id,
            today=today,
        )
        progress_rows.extend(rows)
        total_qty += o.quantity
        total_done += sum(p.units for p in p_entries)

    group_progress_pct = int((total_done * 100) / total_qty) if total_qty > 0 else 0

    ledgers = list(
        (
            await db.execute(
                select(Ledger).where(Ledger.group_id == user.group_id, Ledger.deleted_at.is_(None))
            )
        )
        .scalars()
        .all()
    )
    batches = list(
        (
            await db.execute(
                select(PayoutBatch).where(PayoutBatch.group_id == user.group_id)
            )
        )
        .scalars()
        .all()
    )
    paid_ledger_ids = {b.ledger_id for b in batches if b.status == "done"}
    total_earnings_month_paise = sum(ln.total_net_paise for ln in ledgers)
    pending_payments_paise = sum(
        ln.total_net_paise for ln in ledgers if ln.id not in paid_ledger_ids
    )

    audits = list(
        (
            await db.execute(
                select(AuditLog)
                .where(AuditLog.group_id == user.group_id)
                .order_by(AuditLog.at.desc(), AuditLog.id.desc())
                .limit(15)
            )
        )
        .scalars()
        .all()
    )
    proposals = list(
        (
            await db.execute(
                select(Proposal)
                .where(
                    Proposal.group_id == user.group_id,
                    Proposal.status == "pending",
                    Proposal.deleted_at.is_(None),
                )
                .order_by(Proposal.created_at.desc())
                .limit(10)
            )
        )
        .scalars()
        .all()
    )
    inbox: list[DashboardProposalItemOut] = []
    for prop in proposals:
        try:
            reasons = json.loads(prop.reasons_json)
        except json.JSONDecodeError:
            reasons = {}
        r_ta = str(reasons.get("ta") or reasons.get("summary") or prop.kind)
        r_en = str(reasons.get("en") or reasons.get("summary") or prop.kind)
        inbox.append(
            DashboardProposalItemOut(
                id=prop.id,
                order_id=prop.order_id,
                kind=prop.kind,
                status=prop.status,
                reason_ta=r_ta,
                reason_en=r_en,
                created_at=prop.created_at,
            )
        )

    latest_op_at = (
        await db.execute(
            select(OpsApplied.applied_at)
            .where(OpsApplied.group_id == user.group_id)
            .order_by(OpsApplied.applied_at.desc())
            .limit(1)
        )
    ).scalar_one_or_none()
    latest_dev_at = (
        await db.execute(
            select(Device.last_seen_at)
            .where(Device.group_id == user.group_id)
            .order_by(Device.last_seen_at.desc())
            .limit(1)
        )
    ).scalar_one_or_none()
    last_synced = max(
        [ts for ts in (latest_op_at, latest_dev_at, group.updated_at) if ts is not None],
        default=now_ms,
    )

    return DashboardSummaryOut(
        group=DashboardGroupOut(
            id=group.id,
            name=group.name,
            village=group.village,
            district=group.district,
            language=group.language,
            cloud_ai_consented=user_consented,
        ),
        kpis=DashboardKpisOut(
            active_orders_count=len(active_orders),
            group_progress_pct=group_progress_pct,
            total_earnings_month_paise=total_earnings_month_paise,
            pending_payments_paise=pending_payments_paise,
        ),
        production_progress=progress_rows,
        recent_activity=[_serialize_activity(a, members_by_id) for a in audits],
        agent_inbox=inbox,
        last_synced_at_ms=last_synced,
        server_time_ms=now_ms,
    )


async def list_dashboard_orders(db: AsyncSession, *, user: CurrentUser) -> DashboardOrdersOut:
    orders = list(
        (
            await db.execute(
                select(Order)
                .where(Order.group_id == user.group_id, Order.deleted_at.is_(None))
                .order_by(Order.created_at.desc())
            )
        )
        .scalars()
        .all()
    )
    items: list[DashboardOrderSummaryOut] = []
    for o in orders:
        p_entries = list(
            (
                await db.execute(
                    select(ProgressEntry).where(
                        ProgressEntry.group_id == user.group_id,
                        ProgressEntry.order_id == o.id,
                        ProgressEntry.deleted_at.is_(None),
                    )
                )
            )
            .scalars()
            .all()
        )
        done = sum(p.units for p in p_entries)
        pct = min(100, int((done * 100) / o.quantity)) if o.quantity > 0 else 0
        items.append(
            DashboardOrderSummaryOut(
                id=o.id,
                product_name=o.product_name,
                product_name_ta=o.product_name_ta,
                quantity=o.quantity,
                completed_units=done,
                progress_pct=pct,
                order_value_paise=o.order_value_paise,
                rate_paise_per_unit=o.rate_paise_per_unit,
                buyer_name=o.buyer_name or "Buyer",
                deadline=o.deadline,
                status=o.status,
                created_at=o.created_at,
            )
        )
    return DashboardOrdersOut(items=items)


async def get_dashboard_order_detail(
    db: AsyncSession, *, user: CurrentUser, order_id: str
) -> DashboardOrderDetailOut:
    order = (
        await db.execute(
            select(Order).where(
                Order.id == order_id, Order.group_id == user.group_id, Order.deleted_at.is_(None)
            )
        )
    ).scalar_one_or_none()
    if order is None:
        raise AppError(
            code="ORDER_NOT_FOUND",
            message="Order not found.",
            message_ta="ஆர்டர் காணப்படவில்லை.",
            status_code=status.HTTP_404_NOT_FOUND,
        )

    members = list(
        (
            await db.execute(
                select(Member).where(Member.group_id == user.group_id, Member.deleted_at.is_(None))
            )
        )
        .scalars()
        .all()
    )
    members_by_id = _member_map(members)
    leader_name = next((m.display_name for m in members if m.role == "leader"), "Leader")

    allocs = list(
        (
            await db.execute(
                select(AllocationLine)
                .where(
                    AllocationLine.group_id == user.group_id,
                    AllocationLine.order_id == order.id,
                    AllocationLine.deleted_at.is_(None),
                )
                .order_by(AllocationLine.allocation_version.asc(), AllocationLine.member_id.asc())
            )
        )
        .scalars()
        .all()
    )
    by_version: dict[int, list[AllocationLine]] = {}
    for a in allocs:
        by_version.setdefault(a.allocation_version, []).append(a)

    versions_out: list[DashboardAllocationVersionOut] = []
    prev_map: dict[str, int] = {}
    for ver in sorted(by_version):
        lines_ver = by_version[ver]
        lines_out: list[DashboardAllocationLineOut] = []
        for ln in lines_ver:
            mem = members_by_id.get(ln.member_id)
            prev_u = prev_map.get(ln.member_id) if ver > 1 else None
            delta = ln.units - (prev_u or 0) if ver > 1 else 0
            lines_out.append(
                DashboardAllocationLineOut(
                    member_id=ln.member_id,
                    member_name=mem.display_name if mem else ln.member_id,
                    units=ln.units,
                    prev_units=prev_u,
                    delta=delta,
                    reason_en=ln.reason_en,
                    reason_ta=ln.reason_ta,
                )
            )
        prev_map = {ln.member_id: ln.units for ln in lines_ver}
        versions_out.append(
            DashboardAllocationVersionOut(
                version=ver,
                created_at=min(ln.created_at for ln in lines_ver),
                approved_by_name=leader_name,
                lines=lines_out,
            )
        )

    p_entries = list(
        (
            await db.execute(
                select(ProgressEntry)
                .where(
                    ProgressEntry.group_id == user.group_id,
                    ProgressEntry.order_id == order.id,
                    ProgressEntry.deleted_at.is_(None),
                )
                .order_by(ProgressEntry.work_date.asc(), ProgressEntry.created_at.asc())
            )
        )
        .scalars()
        .all()
    )
    by_day: dict[str, int] = {}
    for p in p_entries:
        by_day[p.work_date] = by_day.get(p.work_date, 0) + p.units
    daily_points: list[DashboardDailyProgressPointOut] = []
    cumulative = 0
    for d in sorted(by_day):
        cumulative += by_day[d]
        daily_points.append(
            DashboardDailyProgressPointOut(
                work_date=d, daily_units=by_day[d], cumulative_units=cumulative
            )
        )

    latest_ver = max(by_version.keys(), default=0)
    active_allocs = by_version.get(latest_ver, [])
    member_rows, days_elapsed, days_remaining = _forecast_for_order(
        order=order,
        active_allocs=active_allocs,
        progress_rows=p_entries,
        members_by_id=members_by_id,
        today=datetime.now(tz=UTC).date(),
    )

    try:
        snap = json.loads(order.costing_snapshot_json)
    except json.JSONDecodeError:
        snap = {}

    audits = list(
        (
            await db.execute(
                select(AuditLog)
                .where(AuditLog.group_id == user.group_id, AuditLog.entity_id == order.id)
                .order_by(AuditLog.at.desc())
                .limit(30)
            )
        )
        .scalars()
        .all()
    )

    pct = min(100, int((cumulative * 100) / order.quantity)) if order.quantity > 0 else 0
    return DashboardOrderDetailOut(
        order=DashboardOrderSummaryOut(
            id=order.id,
            product_name=order.product_name,
            product_name_ta=order.product_name_ta,
            quantity=order.quantity,
            completed_units=cumulative,
            progress_pct=pct,
            order_value_paise=order.order_value_paise,
            rate_paise_per_unit=order.rate_paise_per_unit,
            buyer_name=order.buyer_name or "Buyer",
            deadline=order.deadline,
            status=order.status,
            created_at=order.created_at,
        ),
        materials_paise=int(snap.get("materials_paise", 0)),
        other_expenses_paise=int(snap.get("other_expenses_paise", 0)),
        days_elapsed=days_elapsed,
        days_remaining=days_remaining,
        allocation_versions=versions_out,
        daily_progress=daily_points,
        member_progress=member_rows,
        activity=[_serialize_activity(a, members_by_id) for a in audits],
    )


async def list_dashboard_members(db: AsyncSession, *, user: CurrentUser) -> DashboardMembersOut:
    members = list(
        (
            await db.execute(
                select(Member)
                .where(Member.group_id == user.group_id, Member.deleted_at.is_(None))
                .order_by(Member.created_at.asc())
            )
        )
        .scalars()
        .all()
    )
    consents = await _load_cloud_ai_consents(db, user.group_id)

    allocs = list(
        (
            await db.execute(
                select(AllocationLine).where(
                    AllocationLine.group_id == user.group_id, AllocationLine.deleted_at.is_(None)
                )
            )
        )
        .scalars()
        .all()
    )
    latest_by_order: dict[str, int] = {}
    for a in allocs:
        latest_by_order[a.order_id] = max(
            latest_by_order.get(a.order_id, 0), a.allocation_version
        )
    assigned_by_member: dict[str, int] = {}
    for a in allocs:
        if a.allocation_version == latest_by_order.get(a.order_id):
            assigned_by_member[a.member_id] = assigned_by_member.get(a.member_id, 0) + a.units

    p_entries = list(
        (
            await db.execute(
                select(ProgressEntry).where(
                    ProgressEntry.group_id == user.group_id, ProgressEntry.deleted_at.is_(None)
                )
            )
        )
        .scalars()
        .all()
    )
    done_by_member: dict[str, int] = {}
    for p in p_entries:
        done_by_member[p.member_id] = done_by_member.get(p.member_id, 0) + p.units

    ledger_lines = list(
        (
            await db.execute(
                select(LedgerLine).where(
                    LedgerLine.group_id == user.group_id, LedgerLine.deleted_at.is_(None)
                )
            )
        )
        .scalars()
        .all()
    )
    earned_by_member: dict[str, int] = {}
    for ln in ledger_lines:
        if ln.member_id is not None:
            earned_by_member[ln.member_id] = (
                earned_by_member.get(ln.member_id, 0) + ln.amount_paise
            )

    devices = list(
        (
            await db.execute(select(Device).where(Device.group_id == user.group_id))
        )
        .scalars()
        .all()
    )
    last_seen_by_member: dict[str, int] = {}
    for d in devices:
        try:
            pids = json.loads(d.profile_ids_json)
        except json.JSONDecodeError:
            pids = []
        if isinstance(pids, list):
            for pid in pids:
                spid = str(pid)
                prev = last_seen_by_member.get(spid)
                if prev is None or d.last_seen_at > prev:
                    last_seen_by_member[spid] = d.last_seen_at

    return DashboardMembersOut(
        items=[
            DashboardMemberItemOut(
                id=m.id,
                display_name=m.display_name,
                display_name_ta=m.display_name_ta,
                role=m.role,
                daily_rate_units=m.daily_rate_units,
                active=m.active,
                assigned_units=assigned_by_member.get(m.id, 0),
                completed_units=done_by_member.get(m.id, 0),
                total_earned_paise=earned_by_member.get(m.id, 0),
                cloud_ai_consented=consents.get(m.id, False),
                last_seen_at=last_seen_by_member.get(m.id),
            )
            for m in members
        ]
    )


async def list_dashboard_audit(db: AsyncSession, *, user: CurrentUser) -> DashboardAuditOut:
    members = list(
        (
            await db.execute(
                select(Member).where(Member.group_id == user.group_id, Member.deleted_at.is_(None))
            )
        )
        .scalars()
        .all()
    )
    members_by_id = _member_map(members)
    rows = list(
        (
            await db.execute(
                select(AuditLog)
                .where(AuditLog.group_id == user.group_id)
                .order_by(AuditLog.at.desc(), AuditLog.id.desc())
                .limit(200)
            )
        )
        .scalars()
        .all()
    )
    return DashboardAuditOut(items=[_serialize_activity(r, members_by_id) for r in rows])


async def list_dashboard_announcements(
    db: AsyncSession, *, user: CurrentUser
) -> DashboardAnnouncementsOut:
    rows = list(
        (
            await db.execute(
                select(Announcement)
                .where(Announcement.group_id == user.group_id, Announcement.deleted_at.is_(None))
                .order_by(Announcement.created_at.desc())
                .limit(50)
            )
        )
        .scalars()
        .all()
    )
    return DashboardAnnouncementsOut(
        items=[
            DashboardAnnouncementOut(
                id=r.id,
                author_profile_id=r.author_profile_id,
                text_ta=r.text_ta,
                text_en=r.text_en,
                created_at=r.created_at,
            )
            for r in rows
        ]
    )


async def create_dashboard_announcement(
    db: AsyncSession,
    *,
    user: CurrentUser,
    payload: DashboardAnnouncementIn,
    now_ms: int,
) -> DashboardAnnouncementOut:
    ann_id = f"ann_{uuid.uuid4().hex[:16]}"
    row = Announcement(
        id=ann_id,
        group_id=user.group_id,
        author_profile_id=user.profile_id,
        text_ta=payload.text_ta.strip(),
        text_en=payload.text_en.strip(),
        audio_ref=None,
        version=1,
        created_at=now_ms,
        updated_at=now_ms,
        deleted_at=None,
        origin_device_id=user.device_id,
    )
    db.add(row)
    db.add(
        SyncChange(
            group_id=user.group_id,
            entity="announcement",
            entity_id=row.id,
            owner_member_id=None,
            version=1,
            data_json=json.dumps(serialize_row(row), separators=(",", ":"), sort_keys=True),
            deleted=False,
            created_at=now_ms,
        )
    )

    members = list(
        (
            await db.execute(
                select(Member).where(Member.group_id == user.group_id, Member.deleted_at.is_(None))
            )
        )
        .scalars()
        .all()
    )
    for m in members:
        rec = AnnouncementReceipt(
            id=f"rec_{uuid.uuid4().hex[:16]}",
            group_id=user.group_id,
            announcement_id=row.id,
            member_id=m.id,
            delivered_at=None,
            heard_at=None,
            version=1,
            created_at=now_ms,
            updated_at=now_ms,
            deleted_at=None,
            origin_device_id=user.device_id,
        )
        db.add(rec)
        db.add(
            SyncChange(
                group_id=user.group_id,
                entity="announcement_receipt",
                entity_id=rec.id,
                owner_member_id=m.id,
                version=1,
                data_json=json.dumps(serialize_row(rec), separators=(",", ":"), sort_keys=True),
                deleted=False,
                created_at=now_ms,
            )
        )

    await append_server_audit_log(
        db,
        group_id=user.group_id,
        now_ms=now_ms,
        actor_profile_id=user.profile_id,
        actor_kind="human",
        action="publish_announcement",
        entity="announcement",
        entity_id=row.id,
        before_data=None,
        after_data={"text_en": row.text_en, "text_ta": row.text_ta},
        device_id=user.device_id,
    )
    await db.commit()
    return DashboardAnnouncementOut(
        id=row.id,
        author_profile_id=row.author_profile_id,
        text_ta=row.text_ta,
        text_en=row.text_en,
        created_at=row.created_at,
    )
