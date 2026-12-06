# 21 — Claude Code Prompt Package (SAAD Phase 6)

Paste one prompt per session. Each assumes the repo layout in `24-project-structure.md` and that `docs/` is present. Always start with: *"Read docs/README.md and the docs listed below before writing code. Write the tests listed first, then implement. Do not add dependencies not in docs/08. Free-tier services only (docs/22). Groq is the only cloud AI (docs/23)."*

---

### P0 — Scaffold the monorepo
```
Read docs/README.md, docs/08-tech-stack.md, docs/18-build-plan-and-tests.md.
Create the monorepo: a Dart pub workspace per docs/24 (apps/mobile, apps/dashboard_web, packages/kuralvi_domain, kuralvi_ui,
kuralvi_api, kuralvi_l10n), server/ (FastAPI, uv, SQLAlchemy 2 async, Alembic, pytest), shared/schemas,
shared/fixtures/golden, bench/. Add .github/workflows/ci.yml running `flutter test`, `pytest`, and a
fixtures-parity job. Add README with run commands and the mocks disclosure table from docs/16 §6.
Acceptance: CI green on an empty test in each package; app boots to a placeholder S01 screen.
```

### P1 — Golden fixtures + Python domain
```
Read docs/03-lld-design.md §4–6 and docs/18 §3.
Create shared/fixtures/golden/ledger_01..08.json, alloc_01..05.json, cost_01..03.json covering T-LED-1..8,
T-ALLOC-1..5, T-COST-1..3. Implement server/app/domain/{money,costing,allocation,forecast,reassignment,ledger,quorum}.py
as pure functions (integer paise). Tests: pytest parametrised over fixtures + hypothesis property test
"sum(allocation)==quantity". Canonical JSON hashing function for ledgers (sorted keys, no whitespace).
```

### P2 — Dart domain mirror
```
Read docs/03 §2–6. Implement packages/kuralvi_domain as pure Dart (no Flutter imports), mirroring the Python
API exactly. Tests in packages/kuralvi_domain/test read the SAME shared/fixtures/golden files. Add glados property tests.
The canonical ledger hash must equal the Python hash for every fixture (CI parity job compares outputs).
```

### P3 — Device DB, op-log, audit
```
Read docs/04-data-model.md and docs/03 §8. Implement Drift tables (all of §2 + device-only tables), DAOs,
OpWriter (single transaction: entity + op_log + audit with hash chain), SQLCipher encryption.
Tests: entity change without op row is impossible; audit hash chain verifies; op ids are UUIDv7.
```

### P4 — Sync API (server) + SyncWorker (device)
```
Read docs/05 §3–4.1–4.2 and docs/09. Server: POST /v1/sync/push (idempotent by op_id, optimistic version,
per-op results), GET /v1/sync/pull (cursor by server_seq). Device: WorkManager SyncWorker with backoff+jitter,
state transitions savedLocally→queued→synced/rejected, delivered acks, conflict handler surfacing to L14.
Tests: T-SYNC-1..4 on server; device integration test with a fake server.
```

### P5 — Voice pipeline (local)
```
Read docs/06 and docs/03 §9. Implement voice/recorder (16 kHz mono, VAD 1.2 s), SttEngine interface with
LocalStt via sherpa-onnx (IndicConformer Tamil int8 pack path from model_registry) and CloudStt,
TtsEngine via flutter_tts (Tamil), speak_numbers.dart (Tamil number/currency verbaliser).
nlu/grammar: intents and slots from docs/06 §3 with a Tamil number-word parser.
Tests: T-NLU-1,2,4,5 and T-VOICE-1. Add bench/run_bench.dart that prints the docs/06 §5 results table.
```

### P6 — Local SLM + NLU router
```
Read docs/06 §2.2, §4 and docs/02 §D.4. Integrate flutter_gemma with Gemma 3 1B int4 (lazy load, unload after
60 s idle, never resident with STT on T1/T2). JSON-schema-constrained extraction using shared/schemas/nlu.json;
guard that drops numbers not present in the transcript (T-NLU-3). NluRouter tiers rules→SLM→cloud with
thresholds τ_stt=0.70, τ_nlu=0.80 from settings. Log nlu.tier_used metric.
```

### P7 — Agent orchestrator + proposals
```
Read docs/07-agent-design.md. Implement the FSM, typed tools (§3) calling domain + OpWriter, Proposal model,
ApprovalGate with PIN, supersede/expiry rules, case_memory, recovery matrix (§5), daily monitor via WorkManager.
Tests: delay → reassignment proposal → approve → allocation v2; stale proposal superseded; LLM cannot reach
any money tool.
```

### P8 — Member app screens
```
Read docs/11 (member shell + routes), docs/12, docs/15. Build S01–S08 and M01–M12 with the components in
docs/15 §5. Every screen: read-aloud button, sync badge, Tamil default strings in ARB. Accessibility checklist
at the end of docs/12 must pass (golden widget tests at 200% text scale).
```

### P9 — Leader app screens
```
Read docs/11 (leader shell), docs/13, docs/15. Build L01–L19 matching the green mockup: dashboard with voice hero card,
listening screen, AI understanding & approval, order tabs (Allocation / Progress / Details), delay alert + suggestion,
Payments (This Order / All Payments / Ledger) with approval strip and Pay via UPI sheet, offline screen, sync center.
Wire to tools from P7.
```

### P10 — Ledger, disputes, quorum, simulated payout (server)
```
Read docs/03 §6, docs/05 §4.4, docs/16 §5, docs/13 L09/L09a, docs/14 W05. Implement /v1/ledgers/{id}/verify, /approve,
/payable, /v1/payments/upi-request (upi:// URI + QR), POST /v1/payments (full/partial/balance, idempotency key,
quorum + overpayment checks in one transaction), transaction ledger listing, receipt PDF. App: UPI intent launcher +
result parsing + "mark paid + UTR" fallback. Tests: T-Q-1,2, T-SEC-2, T-PAY-1..4.
```

### P10b — Clients, analytics, chat, search (server)
```
Read docs/04 (clients, products, buyer_payments, chat, goals), docs/05 §3. Implement CRUD + analytics endpoints
(summary with deltas, revenue by product/client, weekly production by member, contributions leader-only, fulfilment),
report generation (PDF/CSV), search, chat. Tests: T-AN-1, RBAC per endpoint.
```

### P11 — Cloud AI module
```
Read docs/06 §2.4, docs/05 §4.3, §4.5, docs/17 §1. Implement ai/groq_client.py per docs/23 (Groq primary model, Groq secondary model fallback, 429/retry-after,
timeouts 8 s, 1 retry w/ jitter, circuit breaker, per-group budget), /v1/ai/extract (schema-validated, transcript
number cross-check), /v1/ai/explain (paraphrase only), /v1/ai/chat (LangGraph with read-only tools; optional
Lyzr backend behind LYZR_ENABLED flag). Log ai_calls without content.
```

### P12 — Web dashboard
```
Read docs/14, docs/15, docs/26. Build the website in apps/dashboard_web (Flutter Web) reusing kuralvi_ui + kuralvi_api +
kuralvi_domain: shell (sidebar, top bar, search, sync chip), W02 Home, W03 Clients & Orders + Order Details panel +
Create order dialog, W05 Payments & Ledger + Pay via UPI panel (QR) + success modal, then W07 Analytics, W08 AI
Assistant, W04, W06; roadmap pages with RoadmapBanner;
roadmap pages with RoadmapBanner; 15 s polling of /v1/dashboard/summary; English|தமிழ் toggle.
```

### P13 — Demo seed + hardening
```
Read docs/04 §7 and docs/20. Create server/scripts/seed_demo.py and a mobile debug menu "Reset demo":
Thendral Women SHG (Ariyalur), leader Meena R., 15 members (5×40, 5×35, 5×25), Kavitha behind schedule, Selvi as second approver,
5 clients, 8 orders incl. ORD-0108, 6 months of history for analytics,
dispute window 2 minutes. Run E2E-1 and fix issues.
```
