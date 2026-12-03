# Model Licences & Redistribution Verification Checklist

> Per `docs/06` §2 and `docs/25` §2 Action 7, every local and cloud model considered for Kuralvi must have its licence, attribution terms, and commercial/hackathon redistribution status verified before release. **Leave `Verified?` blank until a human reviews the upstream repo/card directly.**

| Model | Role | Tier | Upstream / Source | Expected Licence (Unverified) | Size | Redistribution Notes | Verified? |
|---|---|---|---|---|---|---|---|
| AI4Bharat IndicConformer — Tamil (int8 ONNX) | Local primary STT (`sherpa-onnx`) | T1 / T2 / T3 | AI4Bharat / Hugging Face | MIT *(confirm upstream model card & feature assets)* | ~130 MB | Pack per language; downloaded on Wi-Fi or side-loaded via USB/SD | |
| Whisper-small Tamil fine-tune (int8 ONNX) | Local alternative STT (`sherpa-onnx`) | T1 / T2 / T3 | OpenAI Whisper + community Tamil fine-tune | MIT / Apache-2.0 *(confirm fine-tune card)* | ~360 MB | Fallback candidate in `docs/06` §5 benchmark | |
| Google Speech Services (Android system TTS, Tamil offline pack) | Primary offline TTS | T1 / T2 / T3 | Android OS / Google Play Services | System platform component | 0 MB APK | Not redistributed; S05/S06 checks `ta-IN` availability on device | |
| Android `SpeechRecognizer` (`ta-IN` offline) | Secondary platform STT fallback (`ADR-21`) | T1 / T2 / T3 | Android OS | System platform API | 0 MB APK | Not redistributed; runtime availability detected explicitly | |
| MMS-TTS Tamil (VITS ONNX, `sherpa-onnx`) | Optional local TTS fallback | T1 / T2 / T3 | Meta AI MMS (`facebook/mms-tts-tam`) | CC-BY-NC 4.0 *(non-commercial — confirm demo vs commercial use)* | ~35 MB | Only if Android system TTS pack missing; warn if non-commercial | |
| Gemma 3 1B instruct (int4, MediaPipe / `flutter_gemma`) | Local SLM slot extraction | T2 | Google / Hugging Face (`litert-community/Gemma3-1B-IT`) | Gemma Terms of Use + Prohibited Use Policy *(see Runtime & Licence Findings below; `flutter_gemma` wrapper is MIT)* | ~550 MB | Downloaded via `model_registry`, unloaded after 60 s idle; disabled cleanly if OOM or < 5% Slot EM gain | |
| Gemma 3n E2B / Gemma 4 E2B (int4) | Local multimodal SLM | T3 | Google / Hugging Face | Gemma Terms of Use | ~1.2 GB+ | T3 (8 GB+ RAM) only | |
| WebRTC VAD / Silero VAD (if used natively) | Voice activity detection | T1 / T2 / T3 | WebRTC (BSD-3-Clause) / Silero (MIT) | BSD-3-Clause / MIT | ~0–2 MB | Dart energy + WebRTC-style VAD needs zero model weight download | |
| Groq `whisper-large-v3-turbo` / `whisper-large-v3` | Cloud STT fallback (consented + online only) | Cloud API | Groq API (server-side proxy only) | Groq API Terms + OpenAI Whisper MIT | Cloud API | Key held server-side only; no audio stored | |
| Groq `openai/gpt-oss-120b` / `llama-3.1-8b-instant` | Cloud LLM NLU & explanations (consented + online) | Cloud API | Groq API (server-side proxy only) | Apache-2.0 / Llama Community Licence + Groq API Terms | Cloud API | Transcript text only sent after `cloud_ai` consent | |

## Verified Runtime & Licence Findings (Phase 5B — Gemma 3 1B int4 / `flutter_gemma`)

- **Flutter plugin (`flutter_gemma 0.12.6`, `apps/mobile/pubspec.yaml`):**
  - **Licence:** Verified **MIT License** (`Copyright (c) 2024 Sasha Denisov`, inspected in `flutter_gemma-0.12.6/LICENSE`).
  - **Runtime:** Wraps MediaPipe GenAI Tasks (`v0.10.24`) for `.task` / `.bin` on Android & iOS and LiteRT-LM on desktop (`ModelType.gemmaIt`, `ModelFileType.task`). Note that `flutter_gemma` is marked discontinued upstream in favour of `flutter_edge_ai` (`pub.dev`), while `0.12.6` resolves cleanly inside Kuralvi's dependency bounds and `docs/08-tech-stack.md` specifies `flutter_gemma`. Keep `docs/08` alignment unless an explicit ADR updates the stack.
  - **Capabilities:** Per `flutter_gemma` model matrix, **Gemma 3 1B IT supports text generation without native function-calling support**, making prompt-based JSON extraction validated against `shared/schemas/nlu.json` plus numeric transcript grounding (`T-NLU-3`) mandatory.
- **Model weights (`litert-community/Gemma3-1B-IT` / `.task` int4):**
  - **Licence:** Governed by **Google Gemma Terms of Use** and **Gemma Prohibited Use Policy** (not OSI MIT/Apache-2.0). Commercial mobile integration, fine-tuning, and quantized format derivatives are permitted provided (a) recipients receive and are bound by the Gemma Terms of Use, (b) attribution / "Built with Gemma" notice is preserved, (c) Prohibited Use Policy restrictions hold, and (d) upstream Hugging Face / Kaggle downloads accept Google's gated terms. Human team sign-off remains pending in `Verified?` above.
