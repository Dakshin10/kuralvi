from __future__ import annotations

from typing import Any, Literal

from pydantic import BaseModel, Field

MAX_SYNC_OPS_PER_BATCH = 200
MAX_SYNC_BATCH_BYTES = 512 * 1024


class SyncPushOp(BaseModel):
    op_id: str = Field(min_length=1, max_length=64)
    entity: str = Field(min_length=1, max_length=64)
    entity_id: str = Field(min_length=1, max_length=64)
    base_version: int = Field(ge=0)
    op_type: Literal["create", "update", "delete"]
    payload: dict[str, Any] = Field(default_factory=dict)
    created_at: int = Field(ge=0)


class SyncPushRequest(BaseModel):
    device_id: str = Field(min_length=1, max_length=64)
    ops: list[SyncPushOp]


class SyncOpResult(BaseModel):
    op_id: str
    status: Literal["applied", "duplicate", "stale_version", "rejected"]
    server_seq: int | None = None
    new_version: int | None = None
    error_code: str | None = None
    message: str | None = None
    current_version: int | None = None
    current_data: dict[str, Any] | None = None


class SyncPushResponse(BaseModel):
    results: list[SyncOpResult]
    server_time_ms: int


class SyncPullChange(BaseModel):
    server_seq: int
    entity: str
    entity_id: str
    version: int
    data: dict[str, Any]
    deleted: bool


class SyncPullResponse(BaseModel):
    changes: list[SyncPullChange]
    next_cursor: int
    has_more: bool
    server_time_ms: int


class SyncAckItem(BaseModel):
    entity: str = Field(min_length=1, max_length=64)
    entity_id: str = Field(min_length=1, max_length=64)
    delivered_at: int | None = Field(default=None, ge=0)


class SyncAckRequest(BaseModel):
    device_id: str = Field(min_length=1, max_length=64)
    cursor: int = Field(default=0, ge=0)
    acks: list[SyncAckItem] = Field(default_factory=list, max_length=200)


class SyncAckResponse(BaseModel):
    acked: int
    server_time_ms: int
