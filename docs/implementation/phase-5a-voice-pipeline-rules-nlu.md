# Phase 5A (M2 Voice) — Voice Pipeline, STT/TTS Adapters, ModelRegistry & Rules NLU

**Commits:** `3a55442` (`feat(voice): add 16kHz PCM recorder, STT/TTS adapters, ModelRegistry, audio assets, and model licences`), `07ee8df` (`feat(nlu,ui,bench): add Tamil rules NLU router, M05/S05/S06 voice screens, tests, bench harness, and traceability`)

## 1. Objective
Ship a deterministic, offline-capable local voice loop: tap-triggered audio capture -> on-device/platform STT with retry-to-keypad fallback -> Tamil rules grammar NLU -> mandatory human read-back `ConfirmCard` + TTS confirmation, backed by RAM-tiered model lifecycle management.

## 2. Tech Added
- **Flutter Voice Packages (`apps/mobile/pubspec.yaml`):** `record: ^6.2.1`, `sherpa_onnx: ^2.0.3`, `flutter_tts: ^4.2.5`.
- **Android Native Channels (`MainActivity.kt`):**
  - `kuralvi/device_info` (`getTotalRamMb`) for tier detection.
  - `kuralvi/platform_stt` (`isAvailable`, `listenOnce`, `cancel`) wrapping Android `SpeechRecognizer` (`ta-IN`).
- **Bundled Offline Audio (`apps/mobile/assets/audio/`):** 6 generated WAV earcons and fixed prompts (`earcon_start`, `earcon_stop`, `earcon_saved`, `earcon_error`, `phrase_say_again_ta`, `phrase_saved_ta`).

## 3. Features & Modules Added
- **Privacy-Preserving Recorder & VAD (`voice_recorder.dart`):** 16 kHz mono PCM stream, RMS noise gate + ZCR speech detection, `1.2 s` silence auto-stop, `15 s` hard cap, strict explicit visible-tap guard (`startInternalWithoutTap` throws `StateError`), and zero raw audio persistence unless opted in.
- **Strategy STT & TTS (`stt_engine.dart`, `tts_engine.dart`):**
  - `LocalSttEngine` (`sherpa_onnx` + IndicConformer-ta int8 pack path from `ModelRegistry`), `PlatformSttEngine` (explicit runtime check, never assumed), `CloudSttEngine` (Phase 9 hook), and `SttRouter` (initial + 1 retry -> consented cloud if online -> `ManualKeypadFallback`).
  - `DeviceTtsEngine` detecting offline `ta-IN` voices cleanly and surfacing missing-pack warnings in S05/S06.
- **Model Registry & Licensing (`model_registry.dart`, `docs/MODEL_LICENCES.md`):**
  - RAM tiering (`T1 < 4 GB`, `T2 4–8 GB`, `T3 >= 8 GB`), Wi-Fi-only resumable `.part` downloads with SHA-256 checksum verification, USB/SD café side-loading, `60 s` idle eviction, and strict T1/T2 STT/SLM mutual exclusion.
- **Tier-1 Rules Grammar, Router & Voice UI (`grammar.dart`, `nlu_router.dart`, `m05_voice_capture_modal.dart`, `s05_model_download_screen.dart`, `s06_mic_test_screen.dart`):**
  - All 9 intents (`createOrder`, `reportProgress`, `askEarnings`, `askStatus`, `confirm`, `deny`, `edit`, `dispute`, `readAloud`), `T-NLU-4` single-slot deadline prompt, `T-NLU-5` buyer price vs member rate ambiguity clarification, `NluRouter` (`τ_stt = 0.70`, `τ_nlu = 0.80`), mandatory read-back for critical slots, `LocalMetrics` telemetry (`voice.tap_to_readback_ms`, `stt.confidence`, `stt.engine`, `nlu.tier_used`, `nlu.correction_rate`), interactive M05 dim voice modal + keypad fallback + auto-TTS, S05 tier/Wi-Fi UI, S06 mic/pack test, and `bench/corpus_50_tamil.json` + `bench/run_bench.dart` harness.
