# Traceability Matrix — Kuralvi (குரல்வி)

Maps every Functional Requirement (`01-product-spec.md` §3) to screens (`12`–`14`), typed tools (`07-agent-design.md` §3), acceptance tests (`18-build-plan-and-tests.md` §3), and delivery phase. Tests and phases are updated as work lands.

## 1. Functional Requirements (FR-01..FR-18)

| ID | Requirement Summary | Priority | Screens (`12`–`14`) | Tools (`07` §3) | Tests (`18` §3) | Phase |
|---|---|---|---|---|---|---|
| **FR-01** | Leader creates order by voice or form + read-back confirm | Must | L02, L03 | `create_order_draft`, `confirm_order` | `number_test.dart` (T-NLU-1..2), `nlu_grammar_test.dart` (T-NLU-1,2,4,5), `slm_extractor_test.dart` (T-NLU-3, Gemma lazy/idle/OOM, disabled parity), `voice_pipeline_test.dart`, `m05_voice_modal_test.dart` | M2 (Voice/Rules+SLM NLU) |
| **FR-02** | Feasibility & costing + BOM + loss warning | Must | L04 | `check_feasibility`, `cost_order` | `cost_01..03.json` (T-COST-1..3: `test_domain_golden.py`, `golden_test.dart`) | M1 (domain) |
| **FR-03** | Fair allocation proposal with reasons; leader edits & approves | Must | L05, M03 | `propose_allocation` | `alloc_01..05.json` (T-ALLOC-1..5) + 1,000-case property (`test_domain_properties.py`, `property_test.dart`) | M1 (domain) |
| **FR-04** | Member reports progress by voice or tap + read-back | Must | M04, M05 | `record_progress` | `number_test.dart`, `nlu_grammar_test.dart` (T-NLU-1,2,4,5; consent-off), `slm_extractor_test.dart` (T-NLU-3, Gemma lazy/idle/OOM, disabled parity), `voice_pipeline_test.dart` (recorder/VAD, STT retry->keypad, TTS, ModelRegistry), `m05_voice_modal_test.dart` | M2 (Voice/Rules+SLM NLU) |
| **FR-05** | Delay detection & forecast finish per member/order | Must | L06, L07, W04 | `monitor_order` | `forecast_01..02.json` (T-FC-1..2: `test_domain_golden.py`, `golden_test.dart`), `test_jobs_seed.py` (`daily-monitor`) | M4B (domain + job) |
| **FR-06** | Reassignment proposal to spare-capacity members | Must | L07 | `propose_reassignment`, `draft_buyer_extension` | `reassign_01..03.json` (T-RE-1..3: `test_domain_golden.py`, `golden_test.dart`) | M1 (domain) |
| **FR-07** | Deterministic ledger from group-agreed rules | Must | L08, W06 | `compute_ledger`, `publish_ledger` | `ledger_01..08.json` (T-LED-1..8) + property + `check_parity.py` | M1 (domain) |
| **FR-08** | Member earnings view + spoken explanation + "Why?" | Must | M06, M07 | `explain_line` | `number_test.dart` (T-VOICE-1: `speak_numbers`), `components_test.dart` (`MoneyCard`) | M2 (UI/L10n) |
| **FR-09** | Dispute ledger line within window; leader resolves | Must | M08, L08 | `open_dispute`, `resolve_dispute` | `ledger_06.json` (T-LED-6), `quorum_02.json` (T-Q-2) | M1 (domain) |
| **FR-10** | Group payout approval (leader + 2nd approver + ack quorum) + simulated UPI | Must | M09, L09, W07 | `record_approval`, `request_release` | `quorum_01..03.json` (T-Q-1..2), `order_state_machine_test.dart`, `components_test.dart` (`QuorumChecklist`); T-SEC-2, T-PAY-1 pending | M2 (UI) |
| **FR-11** | Offline operation + sync with 4 visible states | Must | S07, L14, all badges | — (SyncWorker / OpWriter) | `oplog_audit_test.dart`, `components_test.dart` (`SyncStateIcon`), `test_sync_api.py` (T-SYNC-1..4), `kuralvi_api_test.dart`, `sync_worker_test.dart` (airplane mode, 2-device sync, replay, poison op, L14 conflict, metrics) | M4 (Complete) |
| **FR-12** | Shared-phone profiles with 4-digit PIN + RBAC | Must | M01, S03 | — (auth / RBAC) | `auth_consent_test.dart` (Argon2id, T-SEC-3, leader reset, re-prompt), `rbac_demo_test.dart` (T-SEC-1 device), `test_auth_rbac.py` (OTP/JWT/refresh/RBAC/T-SEC-1/T-SEC-3/tenancy/QR), `navigation_test.dart`, `components_test.dart` | M4 (Complete) |
| **FR-13** | Assisted mode (bookkeeper / JanAI Café operator) + consent | Should | L13 | `record_progress` | `auth_consent_test.dart` (assisted consent requires `witness_profile_id`) | M4A (partial) |
| **FR-14** | Voice consent capture in Tamil at onboarding + consent log | Must | S04 | — (consent log) | `auth_consent_test.dart` (`core_records`, `cloud_ai` Groq/Lyzr disclosure, `share_with_lender`, revocable, `transcript_hash`); T-GROQ-6 pending | M4A (Consent) |
| **FR-15** | Web dashboard (leader/admin) + AI coordinator chat | Should | W01–W11 | — (dashboard read models + chat) | — | Pending |
| **FR-16** | Cloud escalation (online + consented) for NLU / explanations | Should | S07, W09 | — (Groq / Lyzr) | T-GROQ-1..6 | Pending |
| **FR-17** | Announcements queued offline, delivered on sync, read aloud | Could | M10, L15 | — | `rbac_demo_test.dart`, `test_sync_api.py` (`/v1/sync/ack`), `sync_worker_test.dart` (`synced -> delivered` ack) | M4B (Sync ack) |
| **FR-18** | Append-only audit log of proposals, approvals, edits, payouts | Must | L18, W10 | — (OpWriter & server hash chain) | `oplog_audit_test.dart` (hash chain, tamper detection, no update/delete exposed), `test_auth_rbac.py` (`audit_log` Alembic DB triggers forbid UPDATE/DELETE) | M4 (Complete) |

---

## 2. Changes Adopted from the Council (`00-council-verdict.md` §1.4)

| Change | Target Docs |
|---|---|
| Shared-phone profile picker + PIN | `12-screens-member-app.md` (M01), `16-security-privacy.md` |
| Group approval with member acknowledgement | `03-lld-design.md` §6, `13-screens-leader-app.md` (L09), `12-screens-member-app.md` (M09) |
| Costing + loss warning in demo | `03-lld-design.md` §4, `13-screens-leader-app.md` (L04), `20-demo-and-pitch.md` |
| JanAI Café assisted mode | `13-screens-leader-app.md` (L13), `01-product-spec.md` (FR-13) |
| Golden fixtures shared by Dart and Python ledgers | `03-lld-design.md` §6.5, `18-build-plan-and-tests.md` |
| LLM optional on critical path (rules grammar fallback) | `06-ai-models-voice.md` §4, `07-agent-design.md` §3 |
| Field validation day | `18-build-plan-and-tests.md` |
