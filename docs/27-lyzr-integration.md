# 27 — Lyzr Integration (Stub — Completed in Phase 9)

## 1. Purpose
Optional sponsor-backed web AI coordinator backend for `W09` (`POST /v1/ai/chat`), answering leader/operator questions about order progress, member pace, and monthly earnings, and drafting non-binding plan suggestions (`Proposal`).

## 2. Provider Chain
```
Lyzr (if LYZR_ENABLED=true and online + consented)
  ──(error / timeout / disabled)──▶ Groq LangGraph (server/app/ai/chat.py)
  ──(error / budget / offline)────▶ Static deterministic fallback message
```

## 3. Environment Variables (Server-Side Only)
| Variable | Default | Purpose |
|---|---|---|
| `LYZR_ENABLED` | `false` | Master feature flag (off by default) |
| `LYZR_API_KEY` | `""` | Lyzr Studio API key (never in APK or web bundle) |
| `LYZR_BASE_URL` | `https://agent-prod.studio.lyzr.ai` | Lyzr Studio API base URL |
| `LYZR_AGENT_ID_COORDINATOR` | `""` | Coordinator agent ID created in Lyzr Studio |

## 4. Context-Injection Design
- The server constructs a compact, read-only JSON context snapshot for the authenticated `group_id` (active order summaries, member pace, ledger summary) and injects it into the coordinator request.
- Output must conform to `shared/schemas/coordinator_response.json` (`{answer_ta, answer_en, citations[], suggest_plan}`).

## 5. Data Minimisation
- **Included:** entity IDs (`order_id`, `member_id`), first names / display names, unit counts, dates, and integer paise totals already computed deterministically.
- **Excluded:** **no phone numbers**, no PINs, no raw audio, no Aadhaar/UPI VPA details, no cross-group data.

## 6. Allowed and Forbidden Uses
- **Allowed:** read-only status Q&A, summarising deterministic ledger/progress metrics, proposing a non-binding `suggest_plan` (`Proposal` that requires explicit human tap on the leader's phone).
- **Forbidden:** **never** compute or modify money, **never** perform writes, **never** approve or release payouts, **never** bypass `ApprovalGate` or quorum checks.

## 7. Phase 9 Request / Response Contract (`server/app/ai/lyzr_client.py`)
- **Endpoint:** `POST {LYZR_BASE_URL}/v3/inference/chat/` with header `x-api-key: <LYZR_API_KEY>`.
- **Request JSON:** `{user_id, agent_id, session_id, message, system_prompt_variables: {group_id, snapshot_json, response_schema}}`.
- **Handled Response Envelopes:** `LyzrClient._extract_response_text` accepts `response` (string or dict), `message`, `output`, `text`, or `data.response` / `data.message` before JSON validation against `shared/schemas/coordinator_response.json` (`validate_and_sanitize_coordinator_payload`).
- **Live Validation Status:** Implemented and tested via `respx` HTTP mocks (`server/tests/test_ai_module.py`). Run `cd server && uv run python ../bench/lyzr_smoke.py` after supplying `LYZR_API_KEY` and `LYZR_AGENT_ID_COORDINATOR` in `server/.env` to record live console latency/envelope fields.
