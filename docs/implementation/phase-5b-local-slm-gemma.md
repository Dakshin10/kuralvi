# Phase 5B (M2 Local SLM) — `flutter_gemma` + Gemma 3 1B int4 & `T-NLU-3` Guard

**Commit:** `85c756c` (`feat(slm): integrate flutter_gemma Gemma 3 1B int4, schema & T-NLU-3 guard, OOM/idle lifecycle, ADR-05 bench gate, and licence findings`)

## 1. Objective
Add Tier-2 local SLM slot extraction (`flutter_gemma` + Gemma 3 1B int4) for ambiguous/code-mixed Tamil utterances while strictly preserving deterministic safety (`T-NLU-3` numeric grounding against transcript), tight mobile RAM limits (lazy load after STT, STT eviction, 60 s idle, OOM session-disable), and 100% feature parity when SLM is disabled.

## 2. Tech, Runtime & Licence Verification Added
- **Dependency (`apps/mobile/pubspec.yaml`):** Added `flutter_gemma: ^0.12.6` (within `docs/08-tech-stack.md`; kept excluded from `dashboard_web`).
- **Verified Findings Recorded (`docs/MODEL_LICENCES.md`):**
  - `flutter_gemma 0.12.6`: MIT License (`flutter_gemma-0.12.6/LICENSE`), wrapping MediaPipe GenAI Tasks `v0.10.24` on mobile and LiteRT-LM on desktop; noted upstream pub.dev transition to `flutter_edge_ai`.
  - Gemma 3 1B IT (`litert-community/Gemma3-1B-IT`): Governed by Google Gemma Terms of Use + Prohibited Use Policy (commercial & quantized derivatives allowed with licence propagation, attribution, and Hugging Face gate; text-only without native function calling → JSON prompting + validation required). `Verified?` left blank for human sign-off.

## 3. Features & Modules Added
- **Schema-Constrained Prompt & Validator (`nlu_schema_guard.dart`):**
  - Exact `docs/06 §2.2` prompt (`buildDoc06SlmPrompt`).
  - `NluSchemaValidator` enforcing `shared/schemas/nlu.json` (`additionalProperties: false`, all 9 required keys, `intent` enum, `quantity`/`deadline_days`/`units >= 1`, rupee amounts `>= 0`, `work_date` in `{today, yesterday, YYYY-MM-DD}`).
- **Numeric Hallucination Guard (`NluHallucinationGuard`, `T-NLU-3`):**
  - `extractGroundedNumbers` extracts every integer spoken in the transcript (Arabic digits, currency/compound tokens, standard & colloquial Tamil number words, compound Tamil phrases, English words).
  - Unconditionally drops any extracted numeric slot not grounded in the transcript and generates a single-slot clarification question (`< τ_nlu = 0.80`). Also applied defensively inside `NluRouter` across SLM and cloud outputs.
- **Lifecycle, Memory & Fault Isolation (`slm_extractor.dart`, `nlu_router.dart`, `m05_voice_capture_modal.dart`):**
  - `FlutterGemmaSlmExtractor` implements `SlmExtractorHook` with injectable `GemmaRuntime` / `FlutterGemmaRuntime`.
  - Lazy-loads **only** after STT finishes and Tier-1 rules need escalation; stays disabled by default on `T1 (< 4 GB)` devices (`docs/06 §1`).
  - Evicts resident STT via `ModelRegistry` **before** Gemma loads on T1/T2; unloads after `60 s` idle (`ModelRegistry.evictIdleModels`).
  - Load/inference OOM errors or slow loads (`> 8 s`) disable SLM for the session (`isDisabledForSession = true`), release resources, log `slm.oom_count` (or `slm.load_ms` on success) to `LocalMetrics`, and degrade seamlessly to rules/keypad.
  - Verified identical `NluRouter` behaviour when `enabled: false` vs `slmHook: null`.
- **Benchmarks & ADR-05 Gate (`bench/run_bench.dart`, `slm_extractor_test.dart`):**
  - Added Gemma 3 1B int4 and Groq cloud rows to `bench/run_bench.dart` (empty measured cells until phone WAV recordings) and `evaluateAdr05SlmGate` (`--rules-em`, `--slm-em`), dropping SLM if Slot EM gain `< 5.0 pp` (`ADR-05`).
