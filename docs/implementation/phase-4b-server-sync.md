# Phase 4B (M4 Sync & Server) — FastAPI Backend, Sync Protocol, `kuralvi_api` & Mobile SyncWorker

**Commits:** `fd8ff9a` (`feat(server): add Alembic schema, simulated OTP/JWT auth, RBAC groups, sync protocol, and daily monitor`), `bee333d` (`feat(sync): add kuralvi_api client, mobile SyncWorker with WorkManager backoff, L14 conflict handler, and traceability`)

## 1. Objective
Implement the authoritative FastAPI + Postgres backend, simulated OTP/JWT auth and group RBAC, idempotent batched op-log synchronization, Dart API client package, and Android background `SyncWorker` + conflict resolution.

## 2. Tech Added
- **Server (`server/`):** Alembic migrations (`0001_initial_schema.py`), `PyJWT`, `argon2-cffi`, `slowapi` rate limiting, `structlog` JSON logging (PII-free), `prometheus-fastapi-instrumentator` (`/metrics`), `scripts/seed_demo.py`, `jobs/daily_monitor.py`.
- **Shared API Client (`packages/kuralvi_api/`):** `dio: ^5.7.0`, `freezed_annotation: ^2.4.4`, `json_annotation: ^4.9.0`, DTOs (`sync_dto.dart`), auth/request-id/retry interceptors (`interceptors.dart`), Tamil-aware error mapping (`api_error.dart`).
- **Mobile Background Sync (`apps/mobile/`):** `workmanager: ^0.10.10`, `connectivity_plus: ^7.3.2`.

## 3. Features & Modules Added
- **Server Database & Immutability (`server/app/models/entities.py`, `0001_initial_schema.py`):** Full doc 04 Postgres tables including `ops_applied` (`BIGSERIAL server_seq`), `devices`, `ai_calls`, and DB triggers preventing `UPDATE`/`DELETE` on `audit_log`.
- **Auth, RBAC, Tenancy & Offline QR (`server/app/auth/`, `server/app/groups/`):**
  - Simulated OTP login (explicitly labelled demo code) with rate limiting & lockout (`T-SEC-3`).
  - Short-lived JWT access tokens + device-bound refresh token rotation.
  - `group_id` query tenancy & role matrix guards (`T-SEC-1`), `POST /v1/devices/register`, `POST /v1/groups`, `GET /v1/groups/me`, compact signed offline-join QR bundle, required `Idempotency-Key`, `app_version` compatibility check, and Tamil error envelopes (`errors.py`).
- **Sync Protocol & Daily Monitor (`server/app/sync/`, `server/app/jobs/`):**
  - `POST /v1/sync/push` (`<= 200` ops / `512 KB`, per-op transaction, `ON CONFLICT DO NOTHING` replay idempotency for `T-SYNC-1`, optimistic `base_version` returning `STALE_VERSION` with server state for `T-SYNC-2`, commutative append-only progress & adjustment merges for `T-SYNC-3`, partial batch success).
  - `GET /v1/sync/pull?cursor=` (monotonic `server_seq`, role-scoped filtering `T-SYNC-4`) and `POST /v1/sync/ack` (`delivered` announcement tracking).
  - `POST /v1/jobs/daily-monitor` & `scripts/seed_demo.py`.
- **Mobile SyncWorker & L14 Conflict Handler (`sync_worker.dart`, `conflict_handler.dart`):**
  - Batched push, pull cursor progression, 4 visible `SyncVisualState` summaries, `Workmanager` periodic scheduling & exponential backoff, poison op isolation (`attempts >= 5`), sync device metrics recording, and `SyncConflict` (`"Your phone: X / Server: Y - choose"`) resolution choices (`keepLocal` / `acceptServer`).
