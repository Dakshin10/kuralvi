import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/models/model_registry.dart';
import 'package:kuralvi_mobile/core/voice/nlu/grammar.dart';
import 'package:kuralvi_mobile/core/voice/nlu/nlu_router.dart';
import 'package:kuralvi_mobile/core/voice/nlu/nlu_schema_guard.dart';
import 'package:kuralvi_mobile/core/voice/nlu/slm_extractor.dart';

final class _FakeGemmaRuntime implements GemmaRuntime {
  _FakeGemmaRuntime({
    this.nextResponse,
    this.loadException,
    this.generateException,
    this.loadDelay = Duration.zero,
    this.onBeforeLoad,
  });

  String? nextResponse;
  Exception? loadException;
  Exception? generateException;
  Duration loadDelay;
  void Function()? onBeforeLoad;

  int loadCalls = 0;
  int generateCalls = 0;
  int closeCalls = 0;
  bool isOpen = false;
  String? lastLoadedPath;
  String? lastPrompt;

  @override
  Future<void> loadModel(String modelPath) async {
    loadCalls += 1;
    lastLoadedPath = modelPath;
    onBeforeLoad?.call();
    if (loadDelay > Duration.zero) {
      await Future<void>.delayed(loadDelay);
    }
    if (loadException != null) {
      throw loadException!;
    }
    isOpen = true;
  }

  @override
  Future<String> generate(String prompt) async {
    generateCalls += 1;
    lastPrompt = prompt;
    if (generateException != null) {
      throw generateException!;
    }
    return nextResponse ?? '{}';
  }

  @override
  Future<void> close() async {
    closeCalls += 1;
    isOpen = false;
  }
}

Future<ModelRegistry> _createReadyRegistry({
  required KuralviDatabase db,
  required Directory rootDir,
  required int ramMb,
  required DateTime Function() nowProvider,
}) async {
  final file = File('${rootDir.path}/gemma-3-1b-int4.task')
    ..writeAsBytesSync(<int>[1, 2, 3, 4], flush: true);
  final sha = sha256Hex(file.readAsBytesSync());
  await db.upsertModelRegistryEntry(
    name: 'gemma-3-1b-int4',
    kind: ModelKind.slm.name,
    version: '1.0.0',
    sha256: sha,
    path: file.path,
    sizeBytes: 4,
    status: 'ready',
  );
  return ModelRegistry(
    db: db,
    modelsRootDir: rootDir,
    totalRamMbProvider: () async => ramMb,
    isWifiProvider: () async => true,
    nowProvider: nowProvider,
  );
}

void main() {
  group('Doc 06 §2.2 prompt + shared/schemas/nlu.json validator', () {
    test('buildDoc06SlmPrompt matches doc 06 §2.2 contract', () {
      final prompt = buildDoc06SlmPrompt('500 பை ஆர்டர்');
      expect(
        prompt,
        contains(
          'SYSTEM: You extract fields for an SHG app. Output ONLY JSON '
          'matching the schema.',
        ),
      );
      expect(prompt, contains('Never compute or guess numbers.'));
      expect(prompt, contains('SCHEMA:'));
      expect(prompt, contains('"price_per_unit_rupees": int|null'));
      expect(prompt, contains('USER: 500 பை ஆர்டர்'));
    });

    test('validates JSON against shared/schemas/nlu.json strictly', () {
      final validJson = jsonEncode(<String, Object?>{
        'intent': 'create_order',
        'product': 'cloth bag',
        'quantity': 500,
        'deadline_days': 20,
        'price_per_unit_rupees': 100,
        'total_price_rupees': null,
        'member_name': null,
        'units': null,
        'work_date': null,
      });
      final ok = NluSchemaValidator.parseAndValidate(
        '```json\n$validJson\n```',
      );
      expect(ok.isValid, isTrue);
      expect(ok.payload!.intent, VoiceIntent.createOrder);
      expect(ok.payload!.quantity, 500);

      final extraKey = jsonEncode(<String, Object?>{
        'intent': 'create_order',
        'product': null,
        'quantity': 500,
        'deadline_days': 20,
        'price_per_unit_rupees': 100,
        'total_price_rupees': null,
        'member_name': null,
        'units': null,
        'work_date': null,
        'computed_total': 50000,
      });
      expect(NluSchemaValidator.parseAndValidate(extraKey).isValid, isFalse);

      final zeroQty = jsonEncode(<String, Object?>{
        'intent': 'create_order',
        'product': null,
        'quantity': 0,
        'deadline_days': 20,
        'price_per_unit_rupees': 100,
        'total_price_rupees': null,
        'member_name': null,
        'units': null,
        'work_date': null,
      });
      expect(NluSchemaValidator.parseAndValidate(zeroQty).isValid, isFalse);

      final badDate = jsonEncode(<String, Object?>{
        'intent': 'report_progress',
        'product': null,
        'quantity': null,
        'deadline_days': null,
        'price_per_unit_rupees': null,
        'total_price_rupees': null,
        'member_name': null,
        'units': 30,
        'work_date': 'next_week',
      });
      expect(NluSchemaValidator.parseAndValidate(badDate).isValid, isFalse);
    });
  });

  group('T-NLU-3 numeric grounding & hallucination guard', () {
    test(
      'T-NLU-3: drops any hallucinated number not in transcript and asks',
      () {
        const payload = NluExtractionPayload(
          intent: VoiceIntent.createOrder,
          product: 'bag',
          quantity: 500,
          deadlineDays: 15,
          pricePerUnitRupees: 80,
          totalPriceRupees: null,
          memberName: null,
          units: null,
          workDate: null,
        );
        final guarded = NluHallucinationGuard.apply(
          payload: payload,
          transcript: '500 பை ஆர்டர் வேண்டும்',
        );

        expect(
          guarded.droppedSlots,
          containsAll(<String>['deadline_days', 'price_per_unit_rupees']),
        );
        expect(guarded.result.slots['quantity'], 500);
        expect(guarded.result.slots.containsKey('deadline_days'), isFalse);
        expect(
          guarded.result.slots.containsKey('price_per_unit_rupees'),
          isFalse,
        );
        expect(guarded.result.isComplete, isFalse);
        expect(guarded.result.clarificationSlot, 'deadline_days');
        expect(guarded.result.clarificationQuestionTa, contains('நாள'));
        expect(guarded.result.confidence, lessThan(0.80));
      },
    );

    test(
      'T-NLU-3: accepts Tamil standard, compound, colloquial words & digits',
      () {
        final nums = extractGroundedNumbers(
          'ஐநூற்று இருபது பை இருவது நாளில் பைக்கு ₹100',
        );
        expect(nums, containsAll(<int>[520, 20, 100]));

        const payload = NluExtractionPayload(
          intent: VoiceIntent.createOrder,
          product: 'bag',
          quantity: 520,
          deadlineDays: 20,
          pricePerUnitRupees: 100,
          totalPriceRupees: null,
          memberName: null,
          units: null,
          workDate: null,
        );
        final guarded = NluHallucinationGuard.apply(
          payload: payload,
          transcript: 'ஐநூற்று இருபது பை இருவது நாளில் பைக்கு ₹100',
        );
        expect(guarded.droppedSlots, isEmpty);
        expect(guarded.result.isComplete, isTrue);
        expect(guarded.result.slots['quantity'], 520);
        expect(guarded.result.slots['deadline_days'], 20);
        expect(guarded.result.slots['price_per_unit_rupees'], 100);
      },
    );

    test(
      'T-NLU-3: drops hallucinated progress units when transcript has no '
      'number',
      () {
        const payload = NluExtractionPayload(
          intent: VoiceIntent.reportProgress,
          product: null,
          quantity: null,
          deadlineDays: null,
          pricePerUnitRupees: null,
          totalPriceRupees: null,
          memberName: null,
          units: 30,
          workDate: 'today',
        );
        final guarded = NluHallucinationGuard.apply(
          payload: payload,
          transcript: 'இன்று பைகள் முடித்தேன்',
        );
        expect(guarded.droppedSlots, <String>['units']);
        expect(guarded.result.slots.containsKey('units'), isFalse);
        expect(guarded.result.clarificationSlot, 'units');
        expect(guarded.result.clarificationQuestionTa, contains('எத்தனை'));
      },
    );
  });

  group('FlutterGemmaSlmExtractor lifecycle, OOM, idle eviction & ADR-05', () {
    late Directory tempDir;
    late KuralviDatabase db;
    late DateTime now;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('kuralvi_slm_test_');
      db = KuralviDatabase.forTesting(NativeDatabase.memory());
      now = DateTime.utc(2026, 12, 3, 18);
    });

    tearDown(() async {
      await db.close();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test(
      'lazy-loads only after STT+rules miss, unloads STT first on T2, '
      'unloads after 60s idle',
      () async {
        final registry = await _createReadyRegistry(
          db: db,
          rootDir: tempDir,
          ramMb: 4096,
          nowProvider: () => now,
        );

        var sttUnloaded = false;
        await registry.markLoaded(
          name: 'indicconformer-ta-int8',
          kind: ModelKind.stt,
          onUnload: () async => sttUnloaded = true,
        );

        var sttWasUnloadedBeforeGemmaLoad = false;
        final runtime = _FakeGemmaRuntime(
          onBeforeLoad: () {
            sttWasUnloadedBeforeGemmaLoad =
                sttUnloaded && registry.loadedSttModel == null;
          },
          nextResponse: jsonEncode(<String, Object?>{
            'intent': 'create_order',
            'product': 'bag',
            'quantity': 500,
            'deadline_days': 20,
            'price_per_unit_rupees': 95,
            'total_price_rupees': null,
            'member_name': null,
            'units': null,
            'work_date': null,
          }),
        );

        final slm = FlutterGemmaSlmExtractor(
          registry: registry,
          runtime: runtime,
          db: db,
          nowProvider: () => now,
        );
        expect(runtime.loadCalls, 0);

        final router = NluRouter(
          grammar: const RulesNluGrammar(),
          slmHook: slm,
          db: db,
          nowProvider: () => now,
        );

        final rulesRes = await router.route(
          transcript: 'இன்று 30 பைகள் முடித்தேன்',
          sttConfidence: 0.95,
          sttEngine: 'local_indic_conformer',
          cloudAiConsented: false,
          isOnline: false,
          elapsedMs: 120,
        );
        expect(rulesRes.tierUsed, NluTierUsed.rules);
        expect(runtime.loadCalls, 0);

        final slmRes = await router.route(
          transcript: 'நாளைய தேவை 500 சணல் பை 20 அவகாசம் கூலி 95',
          sttConfidence: 0.90,
          sttEngine: 'local_indic_conformer',
          cloudAiConsented: false,
          isOnline: false,
          elapsedMs: 680,
        );

        expect(runtime.loadCalls, 1);
        expect(runtime.generateCalls, 1);
        expect(sttWasUnloadedBeforeGemmaLoad, isTrue);
        expect(registry.loadedSlmModel, 'gemma-3-1b-int4');
        expect(slmRes.tierUsed, NluTierUsed.slm);
        expect(slmRes.result.intent, VoiceIntent.createOrder);
        expect(slmRes.result.slots['quantity'], 500);
        expect(slmRes.result.slots['deadline_days'], 20);
        expect(slmRes.result.slots['price_per_unit_rupees'], 95);

        final loadMetrics = await db.getLocalMetricsByName('slm.load_ms');
        expect(loadMetrics, hasLength(1));

        now = now.add(const Duration(seconds: 61));
        await registry.evictIdleModels();
        expect(registry.loadedSlmModel, isNull);
        expect(runtime.closeCalls, 1);

        await registry.dispose();
      },
    );

    test(
      'T1 (< 4 GB) keeps SLM off by default; load OOM disables SLM for '
      'session & logs slm.oom_count',
      () async {
        final t1Registry = await _createReadyRegistry(
          db: db,
          rootDir: tempDir,
          ramMb: 3072,
          nowProvider: () => now,
        );
        final t1Runtime = _FakeGemmaRuntime();
        final t1Slm = FlutterGemmaSlmExtractor(
          registry: t1Registry,
          runtime: t1Runtime,
          db: db,
        );
        expect(
          await t1Slm.extract(transcript: '500 சணல் பை'),
          isNull,
        );
        expect(t1Runtime.loadCalls, 0);
        await t1Registry.dispose();

        final t2Registry = await _createReadyRegistry(
          db: db,
          rootDir: tempDir,
          ramMb: 4096,
          nowProvider: () => now,
        );
        final oomRuntime = _FakeGemmaRuntime(
          loadException: PlatformException(
            code: 'OOM',
            message:
                'java.lang.OutOfMemoryError: Failed to allocate 550MB arena',
          ),
        );
        final slm = FlutterGemmaSlmExtractor(
          registry: t2Registry,
          runtime: oomRuntime,
          db: db,
          nowProvider: () => now,
        );

        final first = await slm.extract(transcript: 'நாளைய தேவை 500 பை');
        expect(first, isNull);
        expect(slm.isDisabledForSession, isTrue);
        expect(oomRuntime.loadCalls, 1);

        final second = await slm.extract(transcript: 'நாளைய தேவை 500 பை');
        expect(second, isNull);
        expect(oomRuntime.loadCalls, 1);

        final oomMetrics = await db.getLocalMetricsByName('slm.oom_count');
        expect(oomMetrics, hasLength(1));
        expect(oomMetrics.single.valueMilli, 1000);

        await t2Registry.dispose();
      },
    );

    test(
      'generate OOM and slow-load timeout (> 8s) disable SLM cleanly for '
      'session',
      () async {
        final genRegistry = await _createReadyRegistry(
          db: db,
          rootDir: tempDir,
          ramMb: 4096,
          nowProvider: () => now,
        );
        final genOomRuntime = _FakeGemmaRuntime(
          generateException: PlatformException(
            code: 'NATIVE_ERR',
            message: 'std::bad_alloc during inference',
          ),
        );
        final genSlm = FlutterGemmaSlmExtractor(
          registry: genRegistry,
          runtime: genOomRuntime,
          db: db,
          nowProvider: () => now,
        );
        expect(
          await genSlm.extract(transcript: 'நாளைய தேவை 500 பை'),
          isNull,
        );
        expect(genSlm.isDisabledForSession, isTrue);
        expect(await db.getLocalMetricsByName('slm.oom_count'), hasLength(1));
        await genRegistry.dispose();

        final slowRegistry = await _createReadyRegistry(
          db: db,
          rootDir: tempDir,
          ramMb: 4096,
          nowProvider: () => now,
        );
        final slowRuntime = _FakeGemmaRuntime(
          loadDelay: const Duration(milliseconds: 80),
        );
        final slowSlm = FlutterGemmaSlmExtractor(
          registry: slowRegistry,
          runtime: slowRuntime,
          db: db,
          maxLoadDuration: const Duration(milliseconds: 10),
          nowProvider: () => now,
        );
        expect(
          await slowSlm.extract(transcript: 'நாளைய தேவை 500 பை'),
          isNull,
        );
        expect(slowSlm.isDisabledForSession, isTrue);
        await slowRegistry.dispose();
      },
    );

    test(
      'app NLU behaviour is identical with SLM disabled vs no SLM hook',
      () async {
        final registry = await _createReadyRegistry(
          db: db,
          rootDir: tempDir,
          ramMb: 4096,
          nowProvider: () => now,
        );
        final runtime = _FakeGemmaRuntime();
        final disabledSlm = FlutterGemmaSlmExtractor(
          registry: registry,
          runtime: runtime,
          db: db,
          enabled: false,
        );

        final withoutSlm = NluRouter(grammar: const RulesNluGrammar());
        final withDisabledSlm = NluRouter(
          grammar: const RulesNluGrammar(),
          slmHook: disabledSlm,
        );

        const utterances = <String>[
          '500 பை ஆர்டர், 20 நாள், பைக்கு 100 ரூபாய்',
          'இன்று 30 பைகள் முடித்தேன்',
          '400 பை ஆர்டர் பைக்கு 95 ரூபாய்',
          '500 பை ஆர்டர் 20 நாள் 100 ரூபாய்',
          'நான் எவ்வளவு சம்பாதித்தேன்?',
          'புரியாத பேச்சு',
        ];

        for (final text in utterances) {
          final a = await withoutSlm.route(
            transcript: text,
            sttConfidence: 0.90,
            sttEngine: 'local_indic_conformer',
            cloudAiConsented: false,
            isOnline: false,
            elapsedMs: 250,
          );
          final b = await withDisabledSlm.route(
            transcript: text,
            sttConfidence: 0.90,
            sttEngine: 'local_indic_conformer',
            cloudAiConsented: false,
            isOnline: false,
            elapsedMs: 250,
          );

          expect(b.tierUsed, a.tierUsed);
          expect(b.requiresReadBack, a.requiresReadBack);
          expect(b.requiresRepeat, a.requiresRepeat);
          expect(b.result.intent, a.result.intent);
          expect(b.result.slots, a.result.slots);
          expect(b.result.missingSlots, a.result.missingSlots);
          expect(b.result.clarificationSlot, a.result.clarificationSlot);
          expect(
            b.result.clarificationQuestionTa,
            a.result.clarificationQuestionTa,
          );
        }
        expect(runtime.loadCalls, 0);
        await registry.dispose();
      },
    );

    test('ADR-05 gate drops SLM if slot EM gain < 5%', () {
      final drop = evaluateAdr05SlmGate(
        rulesOnlySlotEm: 0.80,
        rulesPlusSlmSlotEm: 0.84,
      );
      expect(drop.shouldKeepSlm, isFalse);

      final keep = evaluateAdr05SlmGate(
        rulesOnlySlotEm: 0.80,
        rulesPlusSlmSlotEm: 0.86,
      );
      expect(keep.shouldKeepSlm, isTrue);
    });
  });
}
