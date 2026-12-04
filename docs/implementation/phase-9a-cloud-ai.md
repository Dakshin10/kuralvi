# Phase 9A — Cloud AI Integration (`Groq + Lyzr`)

**Goal:** Deliver strictly consent-gated, non-monetary Cloud AI services (`Groq` LLM + Whisper STT and optional `Lyzr` Studio Web Coordinator with LangGraph fallback) without breaking offline voice or deterministic guarantees (`FR-16`, `docs/23`, `docs/27`).

---

## 1. Server Implementation (`server/app/ai/`)

### Prompts (`server/app/ai/prompts/`)
- `extraction.md`, `explanation.md`, `coordinator.md`, and `lyzr_studio_agent.md` versioned under `server/app/ai/prompts/`.

### Safety, Budgets & Circuit Breakers (`server/app/ai/guards.py`)
- **`require_cloud_ai_consent`**: enforces latest `consents` row for `purpose="cloud_ai"` (`granted=True` and `revoked_at is None`); returns `403 CLOUD_AI_CONSENT_REQUIRED` with zero outbound requests when missing/revoked (`T-GROQ-6`, `T-LYZR-7`).
- **`CircuitBreaker`**: tracks per-model errors; **5 failures in 60 s** opens the breaker for **120 s**, honouring upstream `Retry-After` cooldowns (`T-GROQ-1`).
- **`AiBudgetManager`**: enforces per-group daily limit (`AI_DAILY_REQUEST_BUDGET_PER_GROUP=200`, `AI_DAILY_BUDGET_PAISE=500`) plus a global 80% soft stop on `GLOBAL_DAILY_MODEL_LIMIT=1000` (`429 AI_BUDGET_EXHAUSTED`, `T-GROQ-5`).
- **`validate_and_ground_nlu`** (`T-GROQ-3`): rejects non-transcript numbers and clears computed money/rate slots.
- **`explanation_numbers_match`** (`T-GROQ-4`): compares numeric token sets (digits + Tamil number words) between input text and AI explanation; returns the deterministic template on any discrepancy.
- **`validate_and_sanitize_coordinator_payload`** (`T-LYZR-1..4,8,9`): checks schema against `shared/schemas/coordinator_response.json`, rejects ungrounded numbers and foreign/invented member/order IDs.

### Provider Clients, LangGraph Coordinator & Endpoints
- **`GroqGateway` (`server/app/ai/groq_client.py`)**: primary (`GROQ_MODEL_PRIMARY`) -> fallback (`GROQ_MODEL_FALLBACK`) chain, `temperature=0`, JSON mode, 8 s timeout, Whisper STT (`whisper-large-v3-turbo`, `language="ta"`, vocabulary prompt, `<= 15 s` 16 kHz mono WAV guard), and metadata-only `ai_calls` logging.
- **`LyzrClient` (`server/app/ai/lyzr_client.py`)**: async `httpx` client (`8 s` timeout, 1 jittered retry, `POST {LYZR_BASE_URL}/v3/inference/chat/`, `x-api-key`, zero key/transcript logging).
- **`CoordinatorService` (`server/app/ai/coordinator.py`, `chat.py`)**: builds PII-minimized role-scoped snapshot (entity IDs, first names, unit counts, totals; zero phone numbers or PINs); runs **`Lyzr -> Groq LangGraph (max 3 hops / 12 s) -> Static fallback`**; deterministic `propose_reassignment` creates `Proposal` + `SyncChange` (`GROUP_LEADER_ONLY_OWNER`) + immutable `AuditLog` (`T-LYZR-10`).
- **Router (`server/app/ai/router.py`)**: `POST /v1/ai/extract`, `POST /v1/ai/explain`, `POST /v1/speech/stt` (stdlib `email.parser.BytesParser` multipart parsing), `POST /v1/ai/chat`, and `POST /v1/ai/draft-announcement`.
- **Observability (`server/app/observability.py`)**: added `ai_calls_total`, `ai_latency_ms`, `ai_cost_paise_total`, `ai_fallback_total`, and `ai_breaker_open`.

---

## 2. Shared API Client & Mobile Wiring (`packages/kuralvi_api`, `apps/mobile`)
- **`packages/kuralvi_api`**: added `ai_dto.dart` (`AiExtractResultDto`, `AiExplainResultDto`, `SpeechSttResultDto`, `AiChatResultDto`, `AiAnnouncementDraftDto`) and `ai_api_client.dart` (`AiGateway`, `DioAiClient`).
- **Mobile (`apps/mobile`)**:
  - Added `cloud_ai_adapters.dart` (`AiGatewayNluHook`, `wrapPcm16Mono16kAsWav`, `buildCloudSttEngine`) and Riverpod providers (`aiGatewayProvider`, `cloudAiBudgetExhaustedProvider`, `cloudNluHookProvider`, `cloudSttEngineProvider`).
  - Wired into `M04ReportProgressScreen`, `M05VoiceCaptureScreen`, `L02VoiceIntakeScreen`, `M07WhyAmountScreen` (`"Hear in simple words"` with `"AI explanation"` badge vs deterministic offline fallback), and `L15AnnouncementsScreen` (`"AI Draft"`, editable without auto-send).
  - Displays `"Offline mode - voice still works"` chip whenever offline, unconsented, or `429/503` budget/cloud unavailable occurs.
  - Updated `docs/23-groq-integration.md` & `docs/27-lyzr-integration.md`, plus manual smoke scripts `bench/groq_smoke.py` & `bench/lyzr_smoke.py`.

---

## 3. Verification
- `server/tests/test_ai_module.py`: `10 passed` (`T-GROQ-1..6`, STT duration guard, `T-LYZR-1..10`, editable announcement draft).
- `packages/kuralvi_api/test/kuralvi_api_test.dart`: `DioAiClient` extract/explain/stt/chat/draft + 403/429 mapping covered and passing.
- `apps/mobile/test/features/phase9a_cloud_ai_test.dart`: `3 passed` (consent gating + WAV RIFF header + 429 downgrade, M07 AI badge & fallback, M04 offline chip & L15 non-auto-sending draft).
- *Live API smoke note:* `bench/groq_smoke.py` and `bench/lyzr_smoke.py` were not executed against live third-party endpoints because live `GROQ_API_KEY` and `LYZR_API_KEY` credentials are not present in the workspace.
