# 19 — Decisions (ADRs), Assumptions, Open Questions

## ADR log

| # | Decision | Alternatives | Why | Revisit when |
|---|---|---|---|---|
| ADR-01 | **Flutter Android-first app, one app with role-based shells** | Separate member/leader apps; native Kotlin | Team skill; mockup shows "same app"; shared phones need profile switching | iOS demand |
| ADR-02 | **Device is source of truth for unsynced work (op-log)** | Cloud-first with offline cache | Connectivity is the dominant constraint | P2P sync added |
| ADR-03 | **FastAPI modular monolith + single Postgres** | Microservices per agent; Firebase | No scale/team constraint for more; relational integrity for money | 10× pilot or separate teams |
| ADR-04 | **Money in integer paise; deterministic ledger in Dart + Python with shared golden fixtures** | Server-only ledger; LLM-assisted | Must compute offline *and* verify centrally; fixtures prevent drift | If drift incidents occur → generate one from the other (e.g., shared Rust/WASM) |
| ADR-05 | **Tiered NLU: rules → local SLM → cloud LLM**, read-back always | LLM-only; rules-only | Works on T1 phones; LLM improves coverage where available | Benchmark shows SLM adds < 5% slot EM → drop SLM |
| ADR-06 | **IndicConformer-ta int8 (sherpa-onnx) as local STT primary** | Whisper-small-ta; Android SpeechRecognizer offline; Sarvam Edge | Indic-specific accuracy, ~130 MB | Benchmark result; Sarvam Edge SDK access |
| ADR-07 | **Gemma 3 1B int4 via flutter_gemma for T2; E2B-class for T3** | Qwen small; tamil-lm-2b; no SLM | Supported Android runtime; efficient Indic tokenizer | Benchmark |
| ADR-08 | **Android system TTS (Tamil offline voice)** | Bundled VITS; cloud only | Zero size, good clarity | Voice missing on many demo phones |
| ADR-09 | **One orchestrator with tool groups, not nine agent services** | Multi-agent framework per agent | Auditability, simplicity, offline | Never for MVP |
| ADR-10 | **Group approval = leader + different second approver + member ack ≥ 50% + no open disputes + window closed** | Leader-only; leader + approver | Organiser boundary "group approves every payout" | Field feedback on quorum |
| ADR-11 | **Member payments = UPI handoff (intent on app, QR on web) + human-confirmed record; only after group approval** | Simulated batch payout; payment-aggregator payout API | Real money movement without holding funds or licences; matches mockup "Pay via UPI" | Pilot with a PA (maker-checker payout API) |
| ADR-12 | **Raw audio not stored by default** | Store for training/disputes | DPDP minimisation | Member opt-in for dispute evidence |
| ADR-13 | **Groq is the only cloud LLM/STT provider** (two models for fallback); web chat = LangGraph + Groq; Lyzr optional, off by default | Gemini/Sarvam fallbacks; Lyzr mandatory | One key, free tier, team familiarity; limits are per model so two models give headroom | Free limits too tight for pilot → Groq Developer tier |
| ADR-16 | **Flutter for both the Android app and the web dashboard** (Dart pub workspace) | Next.js dashboard | One language, shared domain engine + design system + API client | Web needs SEO/marketing site |
| ADR-17 | **Free-tier hosting: Render (API), Neon (Postgres), Cloudflare Pages (web), FCM (push), Sentry, GitHub Actions** | Railway/Vercel/Supabase | All have usable free plans; Neon does not pause for a week or expire like some others | Pilot traffic or SLA needs |
| ADR-14 | **Polling (15 s) for dashboard, no websockets** | WebSockets/SSE | Simplicity at our scale | Many concurrent viewers |
| ADR-15 | **Product name: Kuralvi** ("SHG Business Assistant" subtitle); CollectiveOS mockups used as layout reference | Keep CollectiveOS | Consistency; Tamil voice identity | Team prefers CollectiveOS → rename tokens/strings only |
| ADR-18 | **App and website are both first-class products** (scope `26`) | Website as demo companion | Leaders/bookkeepers/café need data-rich desktop views; mockups define both | — |
| ADR-19 | **Green visual system** from CollectiveOS mockups (purple retired) | Purple Kuralvi | Newer, more complete mockups; consistent across app + web | Team brand decision |
| ADR-20 | **Leaderboard → "Member contributions", leader-only, no ranks** | Public leaderboard | Product principle: scores support, never shame | Field feedback |

## Assumptions (made instead of interview questions — please confirm/correct)

| # | Assumption | Impact if wrong |
|---|---|---|
| A1 | Tamil + English only for prototype | Add language packs + grammar |
| A2 | Target phone 4 GB RAM, Android 10+ | Lower → rules-only; higher → E2B |
| A3 | Prototype deadline ~15 Dec; finale 27 Dec | Re-plan `18` |
| A4 | Piece-rate is the default payout rule | Add stage/daily rules earlier |
| A5 | All reported units accepted unless leader marks rejected (QC roadmap) | Add QC step to loop |
| A6 | Default quorum 50% member ack, 48 h window (2 min in demo) | Change settings defaults |
| A7 | Team of 4 (rules require exactly 4) | Re-split work |
| A8 | ~~Web is a demo companion~~ → **superseded by ADR-18: website is a full product** | — |
| A9 | Visual style follows the green CollectiveOS mockups; name stays Kuralvi | Re-theme tokens / rename strings |
| A10 | Real money moves only through the leader's own UPI app; OTP/SMS simulated | Labelled mocks |

## Open questions
- [ ] Exact submission requirements and IP terms (email tech4bharath@rvce.edu.in).
- [ ] Which SHG(s) for field validation (Coimbatore district? JanAI Café near Mysuru?).
- [ ] Exact Groq model IDs and free limits on our account (console → Limits).
- [ ] Use Lyzr credits (sponsor) for the coordinator?
- [ ] Who pays first — SRLM licence or buyer traceability fee? (pitch claim must be labelled hypothesis)
