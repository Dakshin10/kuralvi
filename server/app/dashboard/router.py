from __future__ import annotations

import time
from typing import Annotated, Any

from fastapi import APIRouter, Depends, Request, Response, status
from fastapi.responses import JSONResponse
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth.deps import CurrentUser, require_roles
from app.dashboard.schemas import (
    CreateMemberIn,
    CreateOrderIn,
    DashboardAnnouncementIn,
    DashboardAnnouncementsOut,
    DashboardAuditOut,
    DashboardGroupOut,
    DashboardMemberItemOut,
    DashboardMembersOut,
    DashboardOrderDetailOut,
    DashboardOrdersOut,
    DashboardOrderSummaryOut,
    DashboardProposalItemOut,
    DashboardSummaryOut,
    DecideProposalIn,
    RecordProgressIn,
    UpdateAllocationIn,
    UpdateGroupIn,
    UpdateMemberIn,
    UpdateOrderIn,
)
from app.dashboard.service import (
    build_dashboard_summary,
    create_dashboard_announcement,
    create_dashboard_member,
    create_dashboard_order,
    decide_dashboard_proposal,
    get_dashboard_order_detail,
    list_dashboard_announcements,
    list_dashboard_audit,
    list_dashboard_members,
    list_dashboard_orders,
    record_dashboard_progress,
    update_dashboard_group,
    update_dashboard_member,
    update_dashboard_order,
    update_order_allocation,
)
from app.db import get_db
from app.errors import (
    check_app_version,
    lookup_idempotency,
    require_idempotency_key,
    store_idempotency,
)

router = APIRouter(tags=["dashboard"])

DashboardReader = Annotated[
    CurrentUser,
    Depends(require_roles("leader", "approver", "operator")),
]
DashboardLeader = Annotated[
    CurrentUser,
    Depends(require_roles("leader")),
]


@router.get("/v1/dashboard/summary", response_model=DashboardSummaryOut)
async def dashboard_summary_endpoint(
    user: DashboardReader,
    db: Annotated[AsyncSession, Depends(get_db)],
) -> DashboardSummaryOut:
    now_ms = int(time.time() * 1000)
    return await build_dashboard_summary(db, user=user, now_ms=now_ms)


@router.get("/v1/dashboard/orders", response_model=DashboardOrdersOut)
async def dashboard_orders_endpoint(
    user: DashboardReader,
    db: Annotated[AsyncSession, Depends(get_db)],
) -> DashboardOrdersOut:
    return await list_dashboard_orders(db, user=user)


@router.get("/v1/dashboard/orders/{order_id}", response_model=DashboardOrderDetailOut)
async def dashboard_order_detail_endpoint(
    order_id: str,
    user: DashboardReader,
    db: Annotated[AsyncSession, Depends(get_db)],
) -> DashboardOrderDetailOut:
    return await get_dashboard_order_detail(db, user=user, order_id=order_id)


@router.get("/v1/dashboard/members", response_model=DashboardMembersOut)
async def dashboard_members_endpoint(
    user: DashboardReader,
    db: Annotated[AsyncSession, Depends(get_db)],
) -> DashboardMembersOut:
    return await list_dashboard_members(db, user=user)


@router.get("/v1/dashboard/audit", response_model=DashboardAuditOut)
async def dashboard_audit_endpoint(
    user: DashboardReader,
    db: Annotated[AsyncSession, Depends(get_db)],
) -> DashboardAuditOut:
    return await list_dashboard_audit(db, user=user)


@router.get("/v1/dashboard/announcements", response_model=DashboardAnnouncementsOut)
async def dashboard_announcements_list_endpoint(
    user: DashboardReader,
    db: Annotated[AsyncSession, Depends(get_db)],
) -> DashboardAnnouncementsOut:
    return await list_dashboard_announcements(db, user=user)


@router.post("/v1/dashboard/announcements", status_code=status.HTTP_201_CREATED)
async def dashboard_announcements_create_endpoint(
    payload: DashboardAnnouncementIn,
    request: Request,
    user: DashboardLeader,
    db: Annotated[AsyncSession, Depends(get_db)],
) -> Response:
    check_app_version(request.headers.get("X-App-Version"))
    idem_key = require_idempotency_key(request)
    route = "/v1/dashboard/announcements"
    cached = await lookup_idempotency(db, key=idem_key, route=route)
    if cached is not None:
        code, body = cached
        return JSONResponse(status_code=code, content=body)

    now_ms = int(time.time() * 1000)
    created = await create_dashboard_announcement(
        db, user=user, payload=payload, now_ms=now_ms
    )
    body_dict: dict[str, Any] = created.model_dump()
    await store_idempotency(
        db,
        key=idem_key,
        route=route,
        status_code=status.HTTP_201_CREATED,
        payload=body_dict,
    )
    await db.commit()
    return JSONResponse(status_code=status.HTTP_201_CREATED, content=body_dict)


@router.post(
    "/v1/dashboard/orders",
    response_model=DashboardOrderSummaryOut,
    status_code=status.HTTP_201_CREATED,
)
async def dashboard_orders_create_endpoint(
    payload: CreateOrderIn,
    request: Request,
    user: DashboardLeader,
    db: Annotated[AsyncSession, Depends(get_db)],
) -> DashboardOrderSummaryOut:
    check_app_version(request.headers.get("X-App-Version"))
    now_ms = int(time.time() * 1000)
    return await create_dashboard_order(db, user=user, payload=payload, now_ms=now_ms)


@router.patch("/v1/dashboard/orders/{order_id}", response_model=DashboardOrderSummaryOut)
async def dashboard_orders_update_endpoint(
    order_id: str,
    payload: UpdateOrderIn,
    request: Request,
    user: DashboardLeader,
    db: Annotated[AsyncSession, Depends(get_db)],
) -> DashboardOrderSummaryOut:
    check_app_version(request.headers.get("X-App-Version"))
    now_ms = int(time.time() * 1000)
    return await update_dashboard_order(
        db, user=user, order_id=order_id, payload=payload, now_ms=now_ms
    )


@router.post(
    "/v1/dashboard/orders/{order_id}/allocation",
    response_model=DashboardOrderDetailOut,
)
async def dashboard_order_allocation_endpoint(
    order_id: str,
    payload: UpdateAllocationIn,
    request: Request,
    user: DashboardLeader,
    db: Annotated[AsyncSession, Depends(get_db)],
) -> DashboardOrderDetailOut:
    check_app_version(request.headers.get("X-App-Version"))
    now_ms = int(time.time() * 1000)
    return await update_order_allocation(
        db, user=user, order_id=order_id, payload=payload, now_ms=now_ms
    )


@router.post(
    "/v1/dashboard/orders/{order_id}/progress",
    response_model=DashboardOrderDetailOut,
)
async def dashboard_order_progress_endpoint(
    order_id: str,
    payload: RecordProgressIn,
    request: Request,
    user: DashboardLeader,
    db: Annotated[AsyncSession, Depends(get_db)],
) -> DashboardOrderDetailOut:
    check_app_version(request.headers.get("X-App-Version"))
    now_ms = int(time.time() * 1000)
    return await record_dashboard_progress(
        db, user=user, order_id=order_id, payload=payload, now_ms=now_ms
    )


@router.post(
    "/v1/dashboard/members",
    response_model=DashboardMemberItemOut,
    status_code=status.HTTP_201_CREATED,
)
async def dashboard_members_create_endpoint(
    payload: CreateMemberIn,
    request: Request,
    user: DashboardLeader,
    db: Annotated[AsyncSession, Depends(get_db)],
) -> DashboardMemberItemOut:
    check_app_version(request.headers.get("X-App-Version"))
    now_ms = int(time.time() * 1000)
    return await create_dashboard_member(db, user=user, payload=payload, now_ms=now_ms)


@router.patch("/v1/dashboard/members/{member_id}", response_model=DashboardMemberItemOut)
async def dashboard_members_update_endpoint(
    member_id: str,
    payload: UpdateMemberIn,
    request: Request,
    user: DashboardLeader,
    db: Annotated[AsyncSession, Depends(get_db)],
) -> DashboardMemberItemOut:
    check_app_version(request.headers.get("X-App-Version"))
    now_ms = int(time.time() * 1000)
    return await update_dashboard_member(
        db, user=user, member_id=member_id, payload=payload, now_ms=now_ms
    )


@router.post(
    "/v1/dashboard/proposals/{proposal_id}/decide",
    response_model=DashboardProposalItemOut,
)
async def dashboard_proposal_decide_endpoint(
    proposal_id: str,
    payload: DecideProposalIn,
    request: Request,
    user: DashboardLeader,
    db: Annotated[AsyncSession, Depends(get_db)],
) -> DashboardProposalItemOut:
    check_app_version(request.headers.get("X-App-Version"))
    now_ms = int(time.time() * 1000)
    return await decide_dashboard_proposal(
        db, user=user, proposal_id=proposal_id, payload=payload, now_ms=now_ms
    )


@router.patch("/v1/dashboard/group", response_model=DashboardGroupOut)
async def dashboard_group_update_endpoint(
    payload: UpdateGroupIn,
    request: Request,
    user: DashboardLeader,
    db: Annotated[AsyncSession, Depends(get_db)],
) -> DashboardGroupOut:
    check_app_version(request.headers.get("X-App-Version"))
    now_ms = int(time.time() * 1000)
    return await update_dashboard_group(db, user=user, payload=payload, now_ms=now_ms)
