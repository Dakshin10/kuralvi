# 04 — Data Model

**Source of truth:** device SQLite for unsynced work; server Postgres for synced shared state. Same logical schema on both (server adds `group_id` tenant scoping + server sequence). All money in **integer paise**. All IDs **UUIDv7** generated on device (time-ordered, collision-safe offline).

## 1. Entity relationship

```mermaid
erDiagram
    GROUP ||--o{ MEMBER : has
    GROUP ||--o{ ORDER : receives
    GROUP ||--o{ ANNOUNCEMENT : sends
    MEMBER ||--o{ AVAILABILITY : blocks
    MEMBER ||--o{ CONSENT : gives
    ORDER ||--o{ BOM_LINE : costs
    ORDER ||--|| PAYOUT_RULE : "governed by"
    ORDER ||--o{ ALLOCATION_LINE : splits
    ORDER ||--o{ PROGRESS_ENTRY : tracks
    ORDER ||--o{ DELAY_ALERT : raises
    ORDER ||--o{ PROPOSAL : has
    ORDER ||--o| LEDGER : settles
    LEDGER ||--o{ LEDGER_LINE : contains
    LEDGER_LINE ||--o{ DISPUTE : "may have"
    LEDGER ||--o{ APPROVAL : "needs"
    LEDGER ||--o{ PAYOUT_TXN : "paid via"
    CLIENT ||--o{ ORDER : places
    ORDER ||--o{ BUYER_PAYMENT : receives
    GROUP ||--o{ CHAT_CHANNEL : has
    CHAT_CHANNEL ||--o{ CHAT_MESSAGE : contains
    MEMBER ||--o{ ALLOCATION_LINE : assigned
    MEMBER ||--o{ PROGRESS_ENTRY : reports
    MEMBER ||--o{ LEDGER_LINE : earns
```

## 2. Tables

Common columns on every mutable table: `id UUID PK`, `group_id UUID NOT NULL`, `version INT NOT NULL DEFAULT 1`, `created_at`, `updated_at`, `deleted_at NULL` (soft delete), `origin_device_id`.

```
TABLE groups
├── id, name, village, district, state, language ('ta'), timezone ('Asia/Kolkata')
├── settings_json        -- dispute_window_h, quorum_pct, fairness_cap, min_margin_pct, cloud_ai_enabled
└── upi_vpa_masked       -- display only; real VPA never stored in prototype

TABLE members
├── id, group_id, display_name, display_name_ta, phone_e164 (unique per group), role (leader|member|approver|operator)
├── skills TEXT[]          -- stitching, cutting, finishing, packing
├── daily_rate_units INT   -- self-reported/leader-set capacity per product type (default)
├── pin_hash TEXT          -- argon2id, device-side profile unlock
├── voice_name_audio_ref NULL  -- optional recorded name for TTS of rare names
├── upi_id NULL            -- member-confirmed VPA (read back); change needs member PIN + leader approval + 24 h
├── display_name_initials, avatar_color
└── active BOOL

TABLE availability         -- blocked dates (festival, harvest, illness, family)
├── member_id, date_from, date_to, reason_code (no free text health details)

TABLE consents
├── member_id, purpose ('core_records'|'cloud_ai'|'share_with_lender'), granted BOOL,
├── method ('voice'|'tap'|'assisted'), witness_profile_id NULL, transcript_hash, granted_at, revoked_at NULL

TABLE clients
├── id, group_id, name, city, phone NULL, email NULL, notes NULL, gstin NULL

TABLE products            -- templates with default BOM + image
├── id, group_id, name, name_ta, category, image_ref NULL, default_bom_json, default_rate_paise

TABLE buyer_payments
├── order_id, amount_paise, kind ('advance'|'balance'), method, reference, received_at, recorded_by

TABLE orders
├── id, group_id, order_code ('ORD-0108', unique per group), client_id NULL, product_id NULL, product_name, product_name_ta, quantity INT CHECK (quantity > 0)
├── order_value_paise BIGINT, rate_paise_per_unit BIGINT NULL
├── description NULL, client_notes NULL, deadline DATE, status (03 §3), buyer_payment_status, payout_status
├── intake_channel ('voice'|'form'|'assisted'), intake_transcript TEXT NULL, intake_confidence REAL NULL
└── costing_snapshot_json     -- result of costing at confirmation (for audit)

TABLE bom_lines
├── order_id, item ('cloth'|'thread'|'zip'|'label'|'packing'|'other'), qty_per_unit NUMERIC(10,3), unit_price_paise

TABLE payout_rules
├── order_id UNIQUE, rule_json (03 §6.1), rule_version INT, agreed_at, agreed_by_profile_id

TABLE allocation_lines
├── order_id, member_id, units INT CHECK (units >= 0), reason_ta, reason_en, allocation_version INT
└── UNIQUE (order_id, member_id, allocation_version)

TABLE progress_entries
├── order_id, member_id, work_date DATE, units INT CHECK (units > 0)
├── accepted_units INT NULL     -- set by leader/QC; NULL = pending (prototype treats as accepted on close)
├── channel ('voice'|'tap'|'assisted'), transcript TEXT NULL, stt_confidence REAL NULL
├── reported_by_profile_id      -- equals member unless assisted
└── INDEX (order_id, member_id, work_date)

TABLE delay_alerts
├── order_id, member_id NULL, forecast_finish DATE, days_late INT, severity, status (open|resolved|dismissed)

TABLE proposals
├── order_id, kind ('allocation'|'reassignment'|'buyer_extension'|'payout'), payload_json,
├── reasons_json, status, created_by ('agent'|profile_id), decided_by_profile_id NULL, decided_at NULL, expires_at

TABLE ledgers
├── order_id UNIQUE, rule_version, pool_paise, total_gross_paise, total_net_paise, residual_to_fund_paise
├── input_hash TEXT, device_result_hash TEXT, server_result_hash TEXT NULL, verified BOOL DEFAULT false
├── status ('draft'|'published'|'approved'|'paid'), published_at, dispute_window_ends_at

TABLE ledger_lines
├── ledger_id, member_id NULL (NULL = group fund/rounding line), kind ('earning'|'deduction'|'bonus'|'fund'|'rounding')
├── units INT NULL, rate_paise NULL, amount_paise BIGINT, explanation_ta, explanation_en
└── UNIQUE (ledger_id, member_id, kind)

TABLE disputes
├── ledger_line_id, raised_by_member_id, reason_code ('units_wrong'|'rate_wrong'|'deduction_wrong'|'other'),
├── voice_transcript NULL, claimed_units NULL, status (open|accepted|rejected), resolution_note, resolved_by, resolved_at

TABLE approvals
├── ledger_id, profile_id, role_at_approval ('leader'|'approver'|'member_ack'), decision ('approve'|'reject'|'ack'),
├── pin_verified BOOL, decided_at
└── UNIQUE (ledger_id, profile_id, role_at_approval)

TABLE payout_txns      (member payments; created only after ledger approved)
├── id, ledger_id, member_id, amount_paise, kind ('full'|'partial'|'balance'|'advance'),
├── method ('upi_intent'|'upi_qr'|'cash'|'bank'|'simulated'), upi_app NULL ('gpay'|'phonepe'|'paytm'|'other'),
├── txn_ref NULL (UTR / intent txnRef), intent_status NULL, status ('recorded'|'confirmed_by_member'|'disputed'),
├── recorded_by_profile_id, recorded_at, idempotency_key UNIQUE, receipt_ref NULL, receipt_spoken_at NULL
└── CHECK Σ amount per (ledger, member) ≤ net owed (enforced in service + trigger)

TABLE chat_channels
├── group_id, kind ('group'|'order'|'leaders'), order_id NULL, title

TABLE chat_messages
├── channel_id, author_profile_id, kind ('text'|'voice'|'announcement'|'system'), text NULL, audio_ref NULL,
├── transcript NULL, pinned BOOL, created_at   -- voice notes kept 30 days, then transcript only

TABLE goals
├── group_id, month DATE, target_units INT

TABLE announcements
├── group_id, author_profile_id, text_ta, text_en, audio_ref NULL, created_at

TABLE announcement_receipts
├── announcement_id, member_id, delivered_at NULL, heard_at NULL

TABLE audit_log   (append-only; no UPDATE/DELETE grants)
├── id, group_id, at, actor_profile_id NULL, actor_kind ('human'|'agent'|'system'), action, entity, entity_id,
├── before_json NULL, after_json NULL, proposal_id NULL, device_id, prev_hash, row_hash   -- hash chain for tamper evidence

TABLE case_memory  (agent memory, per order)
├── order_id, turn_no, role ('user'|'agent'|'tool'), content_json, created_at
```

### Device-only tables
```
TABLE op_log
├── op_id UUIDv7 PK, device_id, profile_id, entity, entity_id, base_version, op_type ('create'|'update'|'delete'|'action'),
├── payload_json, created_at, state ('savedLocally'|'queued'|'synced'|'rejected'), attempts, last_error, server_seq NULL

TABLE sync_cursor   (single row) last_pull_seq BIGINT, last_push_at, last_pull_at
TABLE model_registry  name, kind ('stt'|'slm'|'tts'), version, sha256, path, size_bytes, status
TABLE local_metrics   ts, name, value, tags_json   -- uploaded in batches, opt-in
```

### Server-only tables
```
TABLE ops_applied  op_id PK, group_id, device_id, server_seq BIGSERIAL UNIQUE, applied_at, result ('applied'|'rejected'|'duplicate')
TABLE devices      id, group_id, profile_ids, app_version, last_seen_at
TABLE ai_calls     id, group_id, kind, provider, model, latency_ms, tokens_in, tokens_out, cost_paise, fallback BOOL, at
```

## 3. Indexes (reason for each)

| Index | Serves |
|---|---|
| `orders(group_id, status, deadline)` | Leader home, dashboard "due soon" |
| `allocation_lines(order_id, allocation_version DESC)` | Current allocation lookup |
| `progress_entries(order_id, member_id, work_date)` | Forecast + member history |
| `ledger_lines(ledger_id, member_id)` | Member earnings screen |
| `approvals(ledger_id)` | Quorum check |
| `ops_applied(group_id, server_seq)` | Pull since cursor |
| `audit_log(group_id, at DESC)` | Audit viewer |
| `op_log(state, created_at)` (device) | Sync worker batch pick |

## 4. Uniqueness, idempotency, consistency
- **Idempotency key for every write = `op_id`.** Server `INSERT … ON CONFLICT (op_id) DO NOTHING` then returns previous result → safe retries.
- **Optimistic concurrency:** op carries `base_version`; server applies only if `current.version == base_version` (or op is commutative, e.g. new progress entry); else `STALE_VERSION`.
- **Payment idempotency:** `payout_txns.idempotency_key` = client UUID per Pay action (double-tap and retry safe).
- **Consistency model:** device = read-your-writes immediately; cross-device = eventual (seconds after connectivity). Money release = **strong** (server-only, single transaction, after verification).

## 5. Derived / read models (server)
- `v_member_earnings(member_id, order_id, net_paise, status)`.
- `v_order_progress(order_id, member_id, allocated, completed, pct, forecast_finish, days_late)` — materialised on progress apply (cheap at our scale; plain view is fine for MVP).

## 6. Retention & archival
| Data | Retention |
|---|---|
| Raw audio | **Not stored** by default; if member opts in for dispute evidence: 30 days, then delete |
| Transcripts | With the record (needed to explain) |
| Audit log | Life of group + 7 years (financial record); export on request |
| AI call logs | 90 days (no transcript content, only metadata) |
| Deleted member | PII nulled; ledger amounts retained pseudonymously for group accounting integrity |

## 7. Seed data (demo)
**Thendral Women SHG, Ariyalur** (matches the new mockups). 15 members in three capacity tiers (5 × 40, 5 × 35, 5 × 25 units over 20 days) — reproduces the reconciled ₹35,000 example. Leader **Meena R.**; members incl. **Meena K., Lakshmi S., Revathi V., Kalyani A., Selvi P.** (second approver), **Kavitha** (behind schedule in demo), Kamatchi, Dhanalakshmi. 5 clients (TN Handicrafts Emporium, Poompuhar Retail, Kalanjiyam Exports, Tamil Nadu Textiles Corp., Namma Oor Crafts), 8 orders incl. **ORD-0108 Jute Bags (Handicraft), 500 units, ₹70/unit to members, deadline 20 Dec**, 6 months of history for analytics charts.
