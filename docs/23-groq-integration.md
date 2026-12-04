# 23 — Groq Integration (Cloud LLM + Cloud STT)

Groq is the **only** cloud AI provider. It is a **fallback and enhancement** layer: the core loop works with zero Groq calls.

## 1. What Groq is used for

| Use | Groq model (set via env; verify IDs in console) | Trigger | Output |
|---|---|---|---|
| Cloud STT fallback | `whisper-large-v3-turbo` (fallback `whisper-large-v3`) | Local STT confidence < τ and online + consent | Transcript (then our rules grammar) |
| Slot extraction fallback | **Primary:** `openai/gpt-oss-120b` (JSON / tool calling) · **Fallback:** `llama-3.1-8b-instant` | Rules + local SLM couldn't fill required slots | JSON matching `shared/schemas/nlu.json` |
| Explanation paraphrase | Primary (fallback model on 429) | Member taps "Hear in simple words" online | Simple Tamil text; **numbers copied from ledger, never computed** |
| Web AI coordinator | Primary with tool calling via LangGraph | Dashboard chat | Answers from read-only tools; "suggest plan" → Proposal |
| Announcement drafting | Fallback model (cheap) | Leader asks "write a message about…" | Draft text the leader edits |

**Never used for:** allocation, forecasts, ledger maths, approvals, payout decisions.

## 2. Free-tier budget
Free limits are per model and per organisation (example published for `openai/gpt-oss-120b`: ~30 requests/min, ~1,000 requests/day, ~8K tokens/min, ~200K tokens/day). Check console → Limits for your account.

| Item | Estimate |
|---|---|
| Extraction call | ~600 input + 120 output tokens |
| Explanation | ~400 + 150 |
| Chat turn (with tool results) | ~2,000 + 300 |
| Demo day (all features) | < 100 requests |
| Pilot, 100 SHGs, local-first (≈5% of utterances escalate) | ~300–600 requests/day → spread across 2 models stays under free caps |

Server controls: `AI_DAILY_REQUEST_BUDGET_PER_GROUP` (default 200) · global daily counter with soft stop at 80% of the smallest model limit · chat responses capped at 400 tokens · prompts kept short.

## 3. Client design (`server/app/ai/groq_client.py`)

```python
from groq import AsyncGroq, RateLimitError, APITimeoutError, APIStatusError

class GroqGateway:
    def __init__(self, settings, budget, breaker, log):
        self.client = AsyncGroq(api_key=settings.groq_api_key, timeout=8.0, max_retries=0)
        self.models = [settings.groq_model_primary, settings.groq_model_fallback]
        ...

    async def chat_json(self, *, group_id, kind, messages, schema) -> dict:
        await self.budget.check_and_reserve(group_id, kind)          # raises BudgetExceeded
        for model in self.models:
            if self.breaker.is_open(model):
                continue
            try:
                resp = await self.client.chat.completions.create(
                    model=model, messages=messages, temperature=0,
                    response_format={"type": "json_object"}, max_tokens=300)
                data = validate(schema, resp.choices[0].message.content)  # pydantic / jsonschema
                self.log.ai_call(group_id, kind, model, resp.usage, ok=True)
                return data
            except RateLimitError as e:          # 429
                self.breaker.cool_down(model, retry_after(e))
            except (APITimeoutError, APIStatusError) as e:
                self.breaker.record_failure(model)
        raise CloudUnavailable()                  # caller falls back to local / asks user
```

Rules:
- `temperature=0`, JSON mode, schema validation, **transcript number cross-check** (any number in output must appear in the utterance).
- One attempt per model (no blind retries on 429); honour `retry-after`.
- Circuit breaker per model: 5 failures / 60 s → open 2 min.
- Log metadata only (`ai_calls` table): model, tokens, latency, result. No transcript content stored.

### STT
```python
resp = await client.audio.transcriptions.create(
    file=("utt.wav", wav_bytes), model=settings.groq_stt_model,
    language="ta", temperature=0, response_format="verbose_json",
    prompt="ஆர்டர், பைகள், நாட்கள், ரூபாய், முடித்தேன்")   # vocabulary hint
```
Audio ≤ 15 s, 16 kHz mono WAV (or FLAC to halve upload). Text then goes through the **same rules grammar** as local STT.

## 4. Prompts (kept in `server/app/ai/prompts/*.md`, versioned)

**Extraction (system):**
```
You extract fields for a Self-Help Group work app. Input is Tamil, English or mixed speech text.
Return ONLY a JSON object with keys: intent, product, quantity, deadline_days, price_per_unit_rupees,
total_price_rupees, member_name, units, work_date. Use null when a value was not said.
Never calculate, convert or guess numbers. Copy numbers exactly as spoken (convert Tamil number words to digits).
intent ∈ create_order|report_progress|ask_earnings|ask_status|confirm|deny|edit|dispute|unknown.
```
Few-shot: 6 examples from the benchmark set (2 Tamil, 2 code-mixed, 1 ambiguous price/rate, 1 missing deadline).

**Explanation (system):**
```
Rewrite this payment explanation in very simple spoken Tamil for a woman with little schooling.
Keep EVERY number exactly as given. Do not add numbers. Max 3 short sentences.
```
Server verifies the set of numbers in output == set in input; otherwise returns the deterministic template.

**Coordinator (system):** role, read-only tool list, "answer only from tool results; say you don't know otherwise; to change anything, create a proposal for the leader."

## 5. LangGraph coordinator (web)
Nodes: `route` → `call_tools` (get_order_status, get_member_progress, get_month_earnings, draft_announcement, suggest_plan_to_meet_deadline) → `answer`. Model: `ChatGroq(model=GROQ_MODEL_PRIMARY, temperature=0)` via `langchain-groq`. Max 3 tool hops; 12 s total timeout; on failure: "I can't reach the AI right now — the dashboard data above is current."

## 6. Privacy & consent
- Only called when `consents.cloud_ai = true` for the speaker and the device is online.
- Send transcript text, not audio, whenever local STT produced usable text; audio goes to Groq only for STT fallback.
- Groq states customer API data isn't used to train models — confirm in current terms and mention in the consent text and pitch.
- Disclosure in Settings: "When online, hard-to-understand sentences may be sent to Groq (USA) to be understood. Your voice is not stored by Kuralvi."

## 7. Tests
| ID | Behaviour |
|---|---|
| T-GROQ-1 | 429 on primary → fallback model used; breaker cooled per `retry-after` |
| T-GROQ-2 | Both models fail → `CloudUnavailable`, caller asks user (no crash) |
| T-GROQ-3 | Output JSON with number not in transcript → slot dropped |
| T-GROQ-4 | Explanation output changes a number → deterministic template returned |
| T-GROQ-5 | Budget exhausted → 429-style `RATE_LIMITED` from our API, app shows "offline mode" chip |
| T-GROQ-6 | Consent false → endpoint returns 403 without calling Groq |
Use `respx`/mocks in CI (no real key); a manual `bench/groq_smoke.py` runs against the real API.

## 8. Phase 9 Implementation Notes
- Confirmed server env defaults (`server/app/config.py`): `GROQ_MODEL_PRIMARY=openai/gpt-oss-120b`, `GROQ_MODEL_FALLBACK=llama-3.1-8b-instant`, `GROQ_STT_MODEL=whisper-large-v3-turbo`.
- Budget & circuit-breaker limits: per-group daily limit (`AI_DAILY_REQUEST_BUDGET_PER_GROUP=200`, `AI_DAILY_BUDGET_PAISE=500`), global 80% soft stop on `GLOBAL_DAILY_MODEL_LIMIT=1000`, per-model circuit breaker opening for 120s after 5 failures in 60s while honouring `Retry-After`.
- Live smoke verification: run `cd server && uv run python ../bench/groq_smoke.py` once `GROQ_API_KEY` is populated in `server/.env` (unrun in CI / no live keys in repo).
