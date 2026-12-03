# Traceability Matrix — Kuralvi (குரல்வி)

Maps every Functional Requirement (`01-product-spec.md` §3) to screens (`12`–`14`), typed tools (`07-agent-design.md` §3), acceptance tests (`18-build-plan-and-tests.md` §3), and delivery phase. Tests and phases are updated as work lands.

## 1. Functional Requirements (FR-01..FR-18)

| ID | Requirement Summary | Priority | Screens (`12`–`14`) | Tools (`07` §3) | Tests (`18` §3) | Phase |
|---|---|---|---|---|---|---|
| **FR-01** | Leader creates order by voice or form + read-back confirm | Must | L02, L03 | `create_order_draft`, `confirm_order` | T-NLU-1, T-NLU-2, T-NLU-4, T-NLU-5 | Pending |
| **FR-02** | Feasibility & costing + BOM + loss warning | Must | L04 | `check_feasibility`, `cost_order` | T-COST-1..3 | Pending |
| **FR-03** | Fair allocation proposal with reasons; leader edits & approves | Must | L05, M03 | `propose_allocation` | T-ALLOC-1..5 | Pending |
| **FR-04** | Member reports progress by voice or tap + read-back | Must | M04, M05 | `record_progress` | T-NLU-1..3, T-VOICE-1 | Pending |
| **FR-05** | Delay detection & forecast finish per member/order | Must | L06, L07, W04 | `monitor_order` | T-FC-1 | Pending |
| **FR-06** | Reassignment proposal to spare-capacity members | Must | L07 | `propose_reassignment`, `draft_buyer_extension` | T-RE-1..3 | Pending |
| **FR-07** | Deterministic ledger from group-agreed rules | Must | L08, W06 | `compute_ledger`, `publish_ledger` | T-LED-1..8 | Pending |
| **FR-08** | Member earnings view + spoken explanation + "Why?" | Must | M06, M07 | `explain_line` | T-VOICE-1 | Pending |
| **FR-09** | Dispute ledger line within window; leader resolves | Must | M08, L08 | `open_dispute`, `resolve_dispute` | T-LED-6, T-Q-2 | Pending |
| **FR-10** | Group payout approval (leader + 2nd approver + ack quorum) + simulated UPI | Must | M09, L09, W07 | `record_approval`, `request_release` | T-Q-1, T-Q-2, T-SEC-2, T-PAY-1 | Pending |
| **FR-11** | Offline operation + sync with 4 visible states | Must | S07, L14, all badges | — (SyncWorker / OpWriter) | T-SYNC-1..4 | Pending |
| **FR-12** | Shared-phone profiles with 4-digit PIN + RBAC | Must | M01, S03 | — (auth / RBAC) | T-SEC-1, T-SEC-3 | Pending |
| **FR-13** | Assisted mode (bookkeeper / JanAI Café operator) + consent | Should | L13 | `record_progress` | — | Pending |
| **FR-14** | Voice consent capture in Tamil at onboarding + consent log | Must | S04 | — (consent log) | T-GROQ-6 | Pending |
| **FR-15** | Web dashboard (leader/admin) + AI coordinator chat | Should | W01–W11 | — (dashboard read models + chat) | — | Pending |
| **FR-16** | Cloud escalation (online + consented) for NLU / explanations | Should | S07, W09 | — (Groq / Lyzr) | T-GROQ-1..6 | Pending |
| **FR-17** | Announcements queued offline, delivered on sync, read aloud | Could | M10, L15 | — | — | Pending |
| **FR-18** | Append-only audit log of proposals, approvals, edits, payouts | Must | L18, W10 | — (OpWriter hash chain) | — | Pending |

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
