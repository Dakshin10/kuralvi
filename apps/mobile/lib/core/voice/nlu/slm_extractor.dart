import 'dart:async';

import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/models/model_registry.dart';
import 'package:kuralvi_mobile/core/oplog/uuidv7.dart';
import 'package:kuralvi_mobile/core/voice/nlu/grammar.dart';
import 'package:kuralvi_mobile/core/voice/nlu/nlu_router.dart';
import 'package:kuralvi_mobile/core/voice/nlu/nlu_schema_guard.dart';

/// Strategy abstraction over the `flutter_gemma` MediaPipe / LiteRT-LM runtime
/// so unit tests can exercise OOM, timeout, lazy-loading, and JSON parsing.
abstract interface class GemmaRuntime {
  Future<void> loadModel(String modelPath);

  Future<String> generate(String prompt);

  Future<void> close();
}

/// Production `flutter_gemma` runtime adapter (`docs/06` §2.2, `ADR-07`).
final class FlutterGemmaRuntime implements GemmaRuntime {
  FlutterGemmaRuntime({
    this.maxTokens = 512,
    this.preferredBackend,
  });

  final int maxTokens;
  final PreferredBackend? preferredBackend;

  bool _initialized = false;
  InferenceModel? _model;

  @override
  Future<void> loadModel(String modelPath) async {
    if (!_initialized) {
      await FlutterGemma.initialize();
      _initialized = true;
    }
    final fileType =
        (modelPath.endsWith('.bin') || modelPath.endsWith('.tflite'))
            ? ModelFileType.binary
            : ModelFileType.task;
    await FlutterGemma.installModel(
      modelType: ModelType.gemmaIt,
      fileType: fileType,
    ).fromFile(modelPath).install();

    _model = await FlutterGemma.getActiveModel(
      maxTokens: maxTokens,
      preferredBackend: preferredBackend,
    );
  }

  @override
  Future<String> generate(String prompt) async {
    final model = _model;
    if (model == null) {
      throw StateError('Gemma inference model is not loaded.');
    }
    final session = await model.createSession(
      temperature: 0,
    );
    try {
      await session.addQueryChunk(Message.text(text: prompt, isUser: true));
      return await session.getResponse();
    } finally {
      await session.close();
    }
  }

  @override
  Future<void> close() async {
    final model = _model;
    _model = null;
    if (model != null) {
      await model.close();
    }
  }
}

/// Local Tier-2 Gemma 3 1B int4 schema-constrained slot extractor
/// (`docs/06` §2.2).
///
/// Enforces:
/// - Lazy loading strictly after STT completes & Tier-1 rules need escalation.
/// - Off by default on T1 (< 4 GB RAM) & cleanly toggleable via [enabled].
/// - T1/T2 mutual exclusion (evicts STT via [ModelRegistry] before loading Gemma).
/// - 60 s idle eviction via [ModelRegistry].
/// - Session-level disable + `slm.oom_count` metric on OOM / slow-load failure.
/// - Strict validation against `shared/schemas/nlu.json` & `T-NLU-3` number guard.
final class FlutterGemmaSlmExtractor implements SlmExtractorHook {
  FlutterGemmaSlmExtractor({
    required ModelRegistry registry,
    GemmaRuntime? runtime,
    KuralviDatabase? db,
    this.modelName = 'gemma-3-1b-int4',
    this.enabled = true,
    this.allowOnT1 = false,
    this.maxLoadDuration = const Duration(seconds: 8),
    DateTime Function()? nowProvider,
  }) : _registry = registry,
       _runtime = runtime ?? FlutterGemmaRuntime(),
       _db = db,
       _nowProvider = nowProvider ?? DateTime.now;

  final ModelRegistry _registry;
  final GemmaRuntime _runtime;
  final KuralviDatabase? _db;
  final String modelName;
  final bool enabled;
  final bool allowOnT1;
  final Duration maxLoadDuration;
  final DateTime Function() _nowProvider;

  bool _isLoaded = false;
  bool _disabledForSession = false;

  @override
  String get engineName => 'flutter_gemma_gemma3_1b_int4';

  bool get isDisabledForSession => _disabledForSession;

  @override
  Future<NluResult?> extract({
    required String transcript,
    String? expectedIntentHint,
  }) async {
    if (!enabled || _disabledForSession || transcript.trim().isEmpty) {
      return null;
    }

    final tier = await _registry.detectDeviceTier();
    if (tier == DeviceTier.t1 && !allowOnT1) {
      return null;
    }

    final loaded = await _ensureLoaded(tier);
    if (!loaded) {
      return null;
    }

    _registry.touchUsage(ModelKind.slm);

    final String rawResponse;
    try {
      final prompt = buildDoc06SlmPrompt(transcript);
      rawResponse = await _runtime.generate(prompt);
    } on Object catch (err) {
      if (_isOomError(err)) {
        await _disableOnOom('generate_oom: $err');
      }
      return null;
    }

    final validated = NluSchemaValidator.parseAndValidate(rawResponse);
    if (!validated.isValid || validated.payload == null) {
      return null;
    }

    final guarded = NluHallucinationGuard.apply(
      payload: validated.payload!,
      transcript: transcript,
    );
    return guarded.result;
  }

  Future<bool> _ensureLoaded(DeviceTier tier) async {
    if (_isLoaded) {
      return true;
    }
    final modelPath = await _registry.resolveReadyModelPath(modelName);
    if (modelPath == null) {
      return false;
    }

    // Evict STT BEFORE Gemma allocates its memory arena on T1/T2 (`docs/06` §6).
    if (tier == DeviceTier.t1 || tier == DeviceTier.t2) {
      await _registry.unloadStt();
    }

    final sw = Stopwatch()..start();
    try {
      await _runtime.loadModel(modelPath).timeout(maxLoadDuration);
      _isLoaded = true;
      await _registry.markLoaded(
        name: modelName,
        kind: ModelKind.slm,
        onUnload: unload,
      );
      await _recordMetric(
        name: 'slm.load_ms',
        valueMilli: sw.elapsedMilliseconds * 1000,
        tags: <String, Object?>{'model': modelName, 'tier': tier.name},
      );
      return true;
    } on TimeoutException {
      await _disableOnFailure('slow_load_timeout');
      return false;
    } on Object catch (err) {
      if (_isOomError(err)) {
        await _disableOnOom('load_oom: $err');
      } else {
        await _disableOnFailure('load_error: $err');
      }
      return false;
    }
  }

  Future<void> unload() async {
    _isLoaded = false;
    try {
      await _runtime.close();
    } on Object {
      // Best-effort cleanup on unload/eviction.
    }
  }

  Future<void> _disableOnOom(String detail) async {
    _disabledForSession = true;
    await unload();
    await _registry.unloadSlm();
    await _recordMetric(
      name: 'slm.oom_count',
      valueMilli: 1000,
      tags: <String, Object?>{'model': modelName, 'detail': detail},
    );
  }

  Future<void> _disableOnFailure(String reason) async {
    _disabledForSession = true;
    await unload();
    await _registry.unloadSlm();
    await _recordMetric(
      name: 'slm.disable_count',
      valueMilli: 1000,
      tags: <String, Object?>{'model': modelName, 'reason': reason},
    );
  }

  Future<void> _recordMetric({
    required String name,
    required int valueMilli,
    required Map<String, Object?> tags,
  }) async {
    final db = _db;
    if (db == null) return;
    final now = _nowProvider();
    await db.insertLocalMetric(
      id: UuidV7.generate(now: now),
      ts: now.toUtc().millisecondsSinceEpoch,
      name: name,
      valueMilli: valueMilli,
      tags: tags,
    );
  }

  static bool _isOomError(Object err) {
    if (err is OutOfMemoryError) return true;
    final lower = '$err'.toLowerCase();
    return lower.contains('outofmemory') ||
        lower.contains('out of memory') ||
        lower.contains('std::bad_alloc') ||
        lower.contains('enomem') ||
        lower.contains('insufficient memory') ||
        lower.contains('oom');
  }
}
