# 01 — Product Specification

## 1. Context & goals

**Why build it.** PS 8.1 (organiser text, summarised): splitting a bulk order across 10–15 members, holding quality, consolidating output and sharing payment is disorganised; manual accounting erodes trust; members underprice by 30–40% because material, labour and margin are never calculated. Today the leader divides work verbally, tracks it in a notebook, checks quality at assembly and splits pay by estimate.

**Who it is for.**

| Role | Who she is | Device reality | Top need |
|---|---|---|---|
| **Leader** | Takes orders, divides work, handles money | Basic Android, often shared | Plan, approve, settle without disputes |
| **Member** | Home-based artisan, often low literacy | Shared or family phone, entry-level | Know today's task, report work, hear what she earned and why |
| **Second approver** (deputy / bookkeeper / CRP) | Keeps records | Smartphone or tablet | Clean records, co-sign payouts |
| **Café operator** (JanAI Café) | Village AI-café entrepreneur | Laptop / tablet | Enter data on behalf of members with consent |

**Two products (v1.2):** an **Android app** (leader + member, voice-first, offline) and a **website** (leader / bookkeeper / café: clients, orders, payments, analytics). Scope matrix in `26`.
| **Federation / NGO viewer** *(roadmap)* | Oversees many groups | Laptop | Aggregate delivery and income reports |

**Success metrics (pilot).** Avg member monthly earnings ↑; % paid on time; on-time order rate ↑; payout disputes per order ↓; orders accepted at a loss → ~0.
**Success (hackathon).** Working prototype on a low-end phone in airplane mode, scoring on both judging dimensions (technical; entrepreneurial).

## 2. Hard constraints

- Voice-first, **Tamil first** (English second; architecture ready for more Indic languages).
- Entry-level Android: **target 4 GB RAM, Android 10+**, ≤ 1.2 GB total app + model download.
- Intermittent connectivity: **core loop must work fully offline**.
- Organiser boundaries: every member can **see and hear** her own record; **group approves every payout**; human approval before money / legal / personal-data actions; consent explicit; data minimal; mocks labelled.
- Agentic: multi-step goals, case memory, failure recovery.
- Time: prototype by ~15 Dec 2026 (verify on HackCulture), finale 27 Dec.

## 3. Functional requirements (v1 = prototype)

IDs are referenced from screens (`12`–`14`) and tests (`18`).

| ID | Requirement | Priority |
|---|---|---|
| **FR-01** | Leader creates an order by **voice** (Tamil/English) or form: product, quantity, deadline, price/rate, buyer. Assistant reads back extracted fields and asks for confirmation. | Must |
| **FR-02** | **Feasibility & costing**: capacity check (members × daily capacity × available days), bill of materials, cost model, margin, **loss warning** when offered price < cost. | Must |
| **FR-03** | **Allocation proposal** split by capacity, availability and fairness, each line with a plain-language reason; leader edits and approves; members hear their task. | Must |
| **FR-04** | Members **report progress** by voice or tap ("இன்று 30 பைகள் முடித்தேன்"); read-back confirmation; correction path. | Must |
| **FR-05** | **Delay detection**: forecast finish per member and order; alert when forecast > deadline. | Must |
| **FR-06** | **Reassignment proposal** moving units to members with spare capacity; leader approves; affected members notified. | Must |
| **FR-07** | **Deterministic ledger** from group-agreed rules: accepted units × rate − authorised deductions + optional bonus; pool reconciliation. | Must |
| **FR-08** | **Member earnings view** + spoken explanation + "Why?" for any number. | Must |
| **FR-09** | **Dispute** a ledger line within the window; leader resolves; change logged. | Must |
| **FR-10** | **Group payout approval**: leader + second approver sign; member acknowledgement quorum; no open disputes. Only then are "Pay" buttons enabled. | Must |
| **FR-11** | **Offline operation + sync** with four visible states (saved locally / queued / synced / delivered). | Must |
| **FR-12** | **Shared-phone profiles** with 4-digit PIN; role-based visibility (member sees only her own records). | Must |
| **FR-13** | **Assisted mode** (bookkeeper / JanAI Café operator) enters data on behalf of a member with recorded consent. | Should |
| **FR-14** | **Voice consent** capture in Tamil at onboarding; consent log. | Must |
| **FR-15** | **Website** (leader/bookkeeper/café): dashboard with KPIs + trend chart + due-soon + pending payments + activity; clients & orders with order details panel; members & progress tracker; payments & ledger; AI assistant (`14`). | Must |
| **FR-16** | **Cloud escalation**: when online and consented, low-confidence extraction or free-form questions go to a cloud LLM. | Should |
| **FR-17** | **Announcements** from leader to members (queued offline, delivered on sync); read aloud. | Could |
| **FR-18** | **Audit log** of every proposal, approval, edit, payout — append-only. | Must |
| **FR-19** | **Clients (buyers)**: client directory (name, city, phone, email, notes), orders per client, buyer price; order pipeline New → In Progress → Completed → Delivered → Paid (buyer). | Must |
| **FR-20** | **Member payments via UPI handoff**: Pay Now / Pay All Pending / Pay Balance; app opens the leader's UPI app via intent, website shows a UPI QR; leader confirms (+ optional UTR); partial payments; transaction ledger with filters, receipts (PDF) and export; member notified and hears "₹x paid". Kuralvi never holds money. | Must |
| **FR-21** | **Analytics & reports** (website): revenue over time, weekly production by member, member contributions (leader-only, no ranking), on-time rate, cycle time, monthly goal; Generate report (PDF/CSV). | Should |
| **FR-22** | **Group chat**: group + per-order threads, text and voice notes, announcements; offline-queued; not real-time (polling/sync). | Should |
| **FR-23** | **Global search** (website, Ctrl+K) across orders, clients, members, transactions. | Should |
| **FR-24** | **Monthly goal** (units) with progress and AI forecast insight. | Could |
| **FR-25** | **Inventory** (materials issued, finished goods). | Won't (roadmap screen) |

### Deferred to roadmap (pitch slides only)
QC with photos and defect hints · inventory (FR-25) · packing/dispatch · invoicing/GST · credit & loans · marketplace (ONDC/GeM/eSARAS) listing and order discovery · IVR / missed-call line · buyer portal · federation multi-group console · learning corner · LokOS sync.

## 4. Primary user flow (happy path)

1. Leader taps mic: "500 பைகள் ஆர்டர், 20 நாளில், ஒரு பைக்கு 100 ரூபாய்" → confirmation card.
2. Feasibility: 15 members can finish in ~17 days; cost ₹65/bag; margin OK (or loss warning).
3. Allocation proposal → leader approves → members get "Your task: 40 bags by 20 Dec" (heard).
4. Daily: members say how many they finished; phone saves locally, syncs when online.
5. Day 8: Kavitha behind → reassignment proposal → leader approves.
6. Order complete → ledger computed → each member hears her line.
7. Dispute window (demo: minutes; real: 48 h) → leader + approver sign → members acknowledge → leader taps **Pay All Pending** → each payment completes in her UPI app → recorded in the ledger → each member hears "₹x paid".

## 5. Non-functional requirements

| Dimension | Target | Why |
|---|---|---|
| **Offline** | 100% of FR-01–FR-12 usable with no network | Villages, intermittent data |
| **Voice latency (local)** | Tap-stop → read-back **P50 ≤ 3 s, P95 ≤ 6 s** on target phone for a ≤ 6 s utterance | Must feel responsive; P95 matters more than average |
| **Extraction accuracy** | ≥ 90% exact-field accuracy on the 50-phrase test set *after* confirmation loop; **0 silent wrong saves** | Numbers drive money |
| **Ledger correctness** | 100% of golden fixtures pass on device and server; Σ payouts = pool exactly (integer paise) | Trust |
| **Sync** | Queued ops reach server within 60 s of connectivity; idempotent re-delivery | Shared state |
| **Availability (cloud)** | Best effort for hackathon; cloud outage must not block the core loop | Cloud adds capability only |
| **Device footprint** | App ≤ 60 MB; models downloaded on Wi-Fi, total ≤ 1.2 GB (tiered) | Storage on cheap phones |
| **Battery** | Models unloaded after 60 s idle | Low-end devices |
| **Accessibility** | Touch targets ≥ 56 dp; every number has audio; contrast ≥ 4.5:1; works at 200% font | Low literacy / low vision |
| **Privacy** | Raw audio not stored by default; member sees only her own data; DPDP consent | Sensitive income data |
| **Durability** | Local writes fsync'd before confirmation; server Postgres with daily backup | No lost progress |

## 6. Capacity estimates (anti-FAANG check)

| Stage | Groups | Users | Writes/day | Data/year | Implication |
|---|---|---|---|---|---|
| Demo | 1 | 16 | ~50 | KB | SQLite even on server would do |
| Pilot | 100 | 1,600 | ~3,000 ops | ~50 MB (no audio) | **One small Postgres, one API instance** |
| 10× | 1,000 | 16k | ~30k | ~0.5 GB | Same; add read replica only if dashboards slow |
| 100× | 10k | 160k | ~300k | ~5 GB | Background workers for reports; object storage for photos |
| 1000× | 100k | 1.6M | ~3M (~35/s avg, ~300/s peak evening) | ~50 GB | Partition by `group_id`; still not sharding-scale |

Peak pattern: progress reports cluster 6–9 pm when members finish work and phones regain data. Cloud LLM calls are the expensive operation (cost, not throughput).

## 7. Glossary
**SHG** self-help group · **SRLM** State Rural Livelihoods Mission · **CRP** community resource person · **Pool** money available to members after costs · **Accepted units** units passing QC (prototype: all reported units accepted unless leader marks rejected) · **Op** a single offline change record · **JanAI Café** community AI café run by a local entrepreneur.
