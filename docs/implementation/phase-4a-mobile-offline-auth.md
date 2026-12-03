# Phase 4A (M4 Mobile Core) — Offline-First Encrypted Storage, Audit Chain, PIN Auth & Consent

**Commit:** `3b5d74f` (`feat(mobile): add SQLCipher Drift schema, OpWriter hash chain, PIN auth, consent, and RBAC`)

## 1. Objective
Make the mobile device the encrypted source of truth for offline SHG work (`ADR-02`) with a tamper-evident single write path (`OpWriter`), shared-phone profile security (`PinAuthService`), explicit DPDP consent logs (`ConsentService`), and role-scoped data isolation.

## 2. Tech Added
- **Local Encrypted Database:** `drift: ^2.22.1`, `drift_dev: ^2.22.1`, `sqlcipher_flutter_libs: ^0.6.4`, `sqlite3: ^2.4.7`, `flutter_secure_storage: ^9.2.2`.
- **Key Management (`apps/mobile/lib/core/db/secure_key_store.dart`):** Android Keystore-backed `SecureKeyStore` & `DatabaseKeyProvider` configuring `PRAGMA key`, `PRAGMA synchronous = FULL`, and `PRAGMA foreign_keys = ON`.
- **Cryptography:** Pure-Dart RFC 9106 **Argon2id** (`apps/mobile/lib/core/auth/argon2id.dart`) + UUIDv7 generator (`apps/mobile/lib/core/oplog/uuidv7.dart`) + benchmark script `apps/mobile/tool/bench_pin.dart`.

## 3. Features & Modules Added
- **25-Table Drift Schema (`tables.dart`, `kuralvi_database.dart`):** All doc 04 entities (integer paise money, soft-delete, `version`) plus device-only tables (`op_logs`, `sync_cursors`, `model_registries`, `local_metrics`) and doc 04 indexes.
- **Single-Write-Path `OpWriter` & Immutable Audit Chain (`op_writer.dart`, `audit_chain.dart`):** Every mutation executes inside one transaction (`version += 1`, insert `op_log` with `savedLocally`, insert `audit_log` linked by `prev_hash`/`row_hash`, `PRAGMA synchronous = FULL`, then notify sync worker). `oplog_audit_test.dart` statically guarantees no core file outside `kuralvi_database.dart` bypasses `OpWriter`.
- **Shared-Phone Profiles & PIN Security (`pin_auth_service.dart`, `docs/PIN_TUNING.md`):** Per-profile 4-digit PIN hashed with `Argon2id` (default `m=16384 KiB, t=3, p=1`), 3-wrong-PIN `30 s` lockout (`T-SEC-3`), leader PIN reset, and re-prompt flows.
- **DPDP Consent Management (`consent_service.dart`):** Tracks `core_records`, `cloud_ai` (explicitly naming Groq and optional Lyzr and what fields are shared per ADR-24), and `share_with_lender` with `voice|tap|assisted` method, witness profile ID, `transcript_hash`, and revocation.
- **RBAC Repositories & Demo Seeding (`role_scoped_repository.dart`, `demo_scenario_generator.dart`):** Enforces member self-only read isolation (`T-SEC-1`) and generates Mullai SHG's 15-member day 1..8 scenario cleanly through `OpWriter`.
