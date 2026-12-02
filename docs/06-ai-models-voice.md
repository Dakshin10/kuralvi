# 06 — AI Models & Voice (Local + Online)

> Picks below reflect what was publicly available as of early Dec 2026. **Benchmark on your own 50-phrase Tamil set and your lowest target phone before locking.** Licences must be checked for each model before demo (some speech models are non-commercial).

## 1. Device tiers

| Tier | Example RAM | What runs locally |
|---|---|---|
| **T1 — minimum** | 3–4 GB | Local STT (small) + rules grammar + Android TTS. SLM **off** by default. |
| **T2 — target** | 4–6 GB | T1 + 1B-class SLM (int4) for slot extraction. |
| **T3 — capable** | 8 GB+ | T2 with a larger multimodal on-device model (E2B/E4B class), optionally audio-in. |

App detects RAM at first run, downloads the matching model pack on Wi-Fi, and shows the tier in Settings.

## 2. Recommended stack ("best picks")

### 2.1 Speech-to-text (Tamil, code-mixed)

| Role | Pick | Size | Why | Watch-outs |
|---|---|---|---|---|
| **Local primary** | **AI4Bharat IndicConformer — Tamil, int8 ONNX** (per-language pack) via **sherpa-onnx / ONNX Runtime** | ~130 MB | Built for Indian languages; per-language int8 packs exist for phone CPU; strong Tamil WER relative to Whisper | Needs feature-extractor assets; CTC decode; verify licence (MIT for AI4Bharat models — confirm) |
| **Local alternative** | **Whisper-small Tamil fine-tune (sherpa-onnx int8)** | ~360 MB | Easy sherpa-onnx integration; punctuation | Slower; generic Whisper is weak on Tamil — use the Tamil fine-tune only |
| **Local, watch** | **Sarvam Edge on-device ASR** (10 Indic languages, ~74M params, ~300 MB) | ~300 MB | Purpose-built for Indian on-device | SDK availability to independent developers — verify |
| **Cloud (only)** | **Groq `whisper-large-v3-turbo`** (fallback `whisper-large-v3`) | — | Same Groq key as the LLM; free tier; very fast | Whisper is weaker on Tamil than Indic models → used only when local confidence is low; benchmark it |
| Future (not in MVP) | Bhashini ASR (government DPI) | — | Good pitch story | Onboarding time; not needed for demo |
| Research option | Qwen3-ASR Tamil fine-tune (1.7B) | large | Reported best FLEURS-Tamil WER | Too heavy for phone; server-only |

Audio front-end: 16 kHz mono, energy+WebRTC VAD, 1.2 s end-of-speech silence, max 15 s utterance, noise gate.

### 2.2 Local language model (intent + slot extraction only)

| Tier | Pick | Runtime | Why |
|---|---|---|---|
| T2 | **Gemma 3 1B instruct, int4** (~0.5–0.6 GB) | **flutter_gemma** (wraps MediaPipe LLM Inference / LiteRT-LM) | Smallest well-supported Gemma for Android; Gemma tokenizer is efficient on Indic scripts; function-calling SDK exists for Android |
| T3 | **Gemma 3n E2B** (or **Gemma 4 E2B** if available on LiteRT-LM) | LiteRT-LM | Designed for on-device, multimodal incl. audio on some builds → future single-model "audio → JSON" |
| Tamil-specialist option | community **tamil-lm-2b-instruct** (offline Tamil/Tanglish) | llama.cpp / GGUF | Better Tamil fluency for *explanations*; verify quality/licence |
| Server-side fallback when offline-but-on-laptop (café) | Qwen/Gemma 4B-class via **Ollama** on café laptop | Ollama | JanAI Café can run a bigger local model on LAN |

**What the SLM is allowed to do:** convert text → JSON matching a fixed schema; paraphrase a deterministic explanation. **Not allowed:** arithmetic on money, choosing allocations, deciding approvals.

Prompt (shape):
```
SYSTEM: You extract fields for an SHG app. Output ONLY JSON matching the schema.
If a value is not spoken, use null. Never compute or guess numbers.
SCHEMA: {"intent": "create_order|report_progress|ask_earnings|ask_status|confirm|deny|edit|dispute|unknown",
         "product": str|null, "quantity": int|null, "deadline_days": int|null,
         "price_per_unit_rupees": int|null, "total_price_rupees": int|null,
         "member_name": str|null, "units": int|null, "work_date": "today|yesterday|YYYY-MM-DD"|null}
USER: <transcript>
```
Guard: parse → validate schema → cross-check every number appears in the transcript (digit or Tamil number word); otherwise drop it and ask.

### 2.3 Text-to-speech (Tamil)

| Role | Pick | Why | Watch-outs |
|---|---|---|---|
| **Local primary** | **Android system TTS (Google Speech Services, Tamil offline voice)** | Zero app size; good clarity; already on most phones | Offline voice pack must be downloaded once — onboarding checks it |
| Local fallback | sherpa-onnx VITS Tamil (e.g. MMS-TTS Tamil) | Works if system voice missing | MMS is **CC-BY-NC** — fine for hackathon demo, not commercial |
| Local, watch | Sarvam Edge TTS (~24M params) | Natural Indic voices | SDK availability |
| **Cloud** | **None in MVP** — Groq TTS does not cover Tamil; device TTS is free and offline | — | — |
| Future | Bhashini TTS / Indic-Parler-TTS self-hosted | Open | Needs GPU server (not free) |

Number speech: own `speak_numbers.dart` turns `₹8,400` → "எட்டாயிரத்து நானூறு ரூபாய்" (don't trust TTS to read digits/₹ correctly). Rare names: optional recorded name clip.

### 2.4 Cloud reasoning

| Role | Pick | Why |
|---|---|---|
| Extraction fallback + explanations + web chat | **Groq — primary model** (e.g. `openai/gpt-oss-120b`, JSON/tool calling) | Free tier; fast; team already uses Groq. Details in `23` |
| Rate-limit / outage fallback | **Groq — second, smaller model** (e.g. `llama-3.1-8b-instant`) | Groq limits are per model, so a second model adds free headroom |
| Web coordinator agent | **LangGraph + Groq** (in-house); Lyzr optional behind a flag (sponsor) | One provider, one key |

All cloud calls go through `server/app/ai/provider.py` with: timeout 8 s, 1 retry with jitter, honour `429` + `retry-after`, circuit breaker (5 failures/60 s → open 2 min), fall back to the second Groq model, per-group daily request budget, call log (no transcript content retained beyond 90 days).

## 3. Rules grammar (tier ① — always on, zero RAM)
Handles ~80% of utterances in the demo domain.

| Intent | Example (ta / code-mixed) | Slots |
|---|---|---|
| create_order | "500 பை ஆர்டர், 20 நாள், பைக்கு 100 ரூபாய்" · "500 bags 20 naal" | quantity, product, deadline_days, price |
| report_progress | "இன்று 30 பைகள் முடித்தேன்" · "aaj 20 ho gaye" | units, work_date |
| ask_earnings | "நான் எவ்வளவு சம்பாதித்தேன்?" | — |
| ask_status | "ஆர்டர் எப்படி போகுது?" | — |
| confirm / deny | "ஆம் / சரி / yes" · "இல்லை / no / மாத்து" | — |
| edit | "30 இல்லை 35" | field, value |
| dispute | "என் கணக்கு தப்பு" | — |
| read_aloud | "படிச்சு காட்டு" | — |

Tamil number parser: digits, Tamil words (ஒன்று … ஆயிரம், compounds like ஐநூற்று இருபது), colloquial forms (ஐநூறு, இருவது), English words and code-mixing.

## 4. Routing & thresholds
See flow in `02` §D.4. Defaults (tune with benchmark):
- `τ_stt = 0.70` (mean token confidence) → below asks to repeat.
- `τ_nlu = 0.80` → below asks the specific missing slot.
- Critical slots (quantity, price, units, member) **always** read back, regardless of confidence.
- Cloud escalation only if `consents.cloud_ai = true` and online.

## 5. Benchmark protocol (do on 6–7 Dec)
1. Collect **50 utterances × 3 speakers** (incl. 1 older woman, 1 noisy kitchen), 6 intents, code-mixed.
2. Metrics: STT WER/CER; **slot exact-match**; end-to-end tap→read-back latency P50/P95; peak RAM; model load time; battery per 10 utterances.
3. Candidates: IndicConformer-ta int8 vs Whisper-small-ta int8; rules-only vs rules+Gemma 3 1B.
4. Device: the cheapest phone you can borrow (record model + RAM in results).
5. Publish results table in README and pitch — judges score "quality of AI" on measured numbers.

Results template:
| Config | WER | Slot EM | P50 s | P95 s | Peak RAM | Load s |
|---|---|---|---|---|---|---|
| ICF-ta + rules | | | | | | |
| ICF-ta + rules + Gemma 1B | | | | | | |
| Whisper-small-ta + rules | | | | | | |
| Cloud (Groq Whisper turbo + Groq LLM) | | | | | | |

## 6. Model delivery
- Not bundled in APK. `model_registry` downloads over Wi-Fi with sha256 check, resumable.
- Café operator can side-load packs via USB/SD for villages without Wi-Fi.
- Models unloaded after 60 s idle; STT and SLM never resident together on T1/T2 (load SLM only after STT finishes).

> The core tradeoff is: small local models with a strict grammar and mandatory read-back give us offline reliability and privacy at the cost of open-ended understanding — which we buy back from the cloud only when it is available and consented.
