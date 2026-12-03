import 'dart:async';

import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/oplog/uuidv7.dart';
import 'package:kuralvi_mobile/core/voice/nlu/grammar.dart';
import 'package:kuralvi_mobile/core/voice/nlu/nlu_schema_guard.dart';

enum NluTierUsed { rules, slm, cloud }

abstract interface class SlmExtractorHook {
  String get engineName;

  Future<NluResult?> extract({
    required String transcript,
    String? expectedIntentHint,
  });
}

abstract interface class CloudNluHook {
  String get engineName;

  Future<NluResult?> extract({
    required String transcript,
    String? expectedIntentHint,
  });
}

final class NluRoutingResult {
  const NluRoutingResult({
    required this.result,
    required this.tierUsed,
    required this.sttConfidence,
    required this.sttEngine,
    required this.lowSttConfidence,
    required this.requiresRepeat,
    required this.requiresReadBack,
  });

  final NluResult result;
  final NluTierUsed tierUsed;
  final double sttConfidence;
  final String sttEngine;
  final bool lowSttConfidence;
  final bool requiresRepeat;
  final bool requiresReadBack;
}

/// Chain-of-responsibility NLU router (`docs/02` §D.4, `docs/06` §4):
/// rules grammar -> optional local SLM -> optional consented online cloud LLM.
final class NluRouter {
  NluRouter({
    required RulesNluGrammar grammar,
    SlmExtractorHook? slmHook,
    CloudNluHook? cloudHook,
    KuralviDatabase? db,
    this.tauStt = 0.70,
    this.tauNlu = 0.80,
    DateTime Function()? nowProvider,
  }) : _grammar = grammar,
       _slmHook = slmHook,
       _cloudHook = cloudHook,
       _db = db,
       _nowProvider = nowProvider ?? DateTime.now;

  final RulesNluGrammar _grammar;
  final SlmExtractorHook? _slmHook;
  final CloudNluHook? _cloudHook;
  final KuralviDatabase? _db;
  final double tauStt;
  final double tauNlu;
  final DateTime Function() _nowProvider;

  static bool containsCriticalSlot(NluResult res) {
    const criticalKeys = <String>{
      'quantity',
      'price',
      'price_per_unit_rupees',
      'total_price_rupees',
      'ambiguous_price_rupees',
      'units',
      'member',
      'member_name',
      'value',
      'new_value',
      'claimed_units',
    };
    return res.slots.keys.any(criticalKeys.contains) ||
        res.intent == VoiceIntent.createOrder ||
        res.intent == VoiceIntent.reportProgress ||
        res.intent == VoiceIntent.edit ||
        res.intent == VoiceIntent.dispute;
  }

  Future<NluRoutingResult> route({
    required String transcript,
    required double sttConfidence,
    required String sttEngine,
    required bool cloudAiConsented,
    required bool isOnline,
    required int elapsedMs,
    String? expectedIntentHint,
  }) async {
    if (sttConfidence < tauStt) {
      const lowRes = NluResult(
        intent: VoiceIntent.unknown,
        confidence: 0,
        clarificationSlot: 'utterance',
        clarificationQuestionTa: 'மறுபடியும் சொல்லுங்கள்.',
        clarificationQuestionEn: 'Please say that again clearly.',
      );
      await _recordMetrics(
        elapsedMs: elapsedMs,
        sttConfidence: sttConfidence,
        sttEngine: sttEngine,
        tierUsed: NluTierUsed.rules,
      );
      return NluRoutingResult(
        result: lowRes,
        tierUsed: NluTierUsed.rules,
        sttConfidence: sttConfidence,
        sttEngine: sttEngine,
        lowSttConfidence: true,
        requiresRepeat: true,
        requiresReadBack: true,
      );
    }

    var current = _grammar.parse(transcript);
    var tierUsed = NluTierUsed.rules;

    final needsEscalation =
        (!current.isComplete || current.confidence < tauNlu) &&
        !current.hasAmbiguity;

    if (needsEscalation && _slmHook != null) {
      final rawSlm = await _slmHook.extract(
        transcript: transcript,
        expectedIntentHint: expectedIntentHint,
      );
      if (rawSlm != null) {
        final slmCandidate = NluHallucinationGuard.guardCandidate(
          rawSlm,
          transcript,
        );
        final upgradesUnknown =
            current.intent == VoiceIntent.unknown &&
            slmCandidate.intent != VoiceIntent.unknown;
        final addsGroundedSlots =
            slmCandidate.intent != VoiceIntent.unknown &&
            slmCandidate.slots.length > current.slots.length;
        if ((slmCandidate.isComplete && slmCandidate.confidence >= tauNlu) ||
            upgradesUnknown ||
            addsGroundedSlots) {
          current = slmCandidate;
          tierUsed = NluTierUsed.slm;
        }
      }
    }

    final stillNeedsEscalation =
        (!current.isComplete || current.confidence < tauNlu) &&
        !current.hasAmbiguity;

    if (stillNeedsEscalation &&
        _cloudHook != null &&
        cloudAiConsented &&
        isOnline) {
      final rawCloud = await _cloudHook.extract(
        transcript: transcript,
        expectedIntentHint: expectedIntentHint,
      );
      if (rawCloud != null) {
        final cloudCandidate = NluHallucinationGuard.guardCandidate(
          rawCloud,
          transcript,
        );
        if (cloudCandidate.confidence >= tauNlu ||
            (current.intent == VoiceIntent.unknown &&
                cloudCandidate.intent != VoiceIntent.unknown)) {
          current = cloudCandidate;
          tierUsed = NluTierUsed.cloud;
        }
      }
    }

    await _recordMetrics(
      elapsedMs: elapsedMs,
      sttConfidence: sttConfidence,
      sttEngine: sttEngine,
      tierUsed: tierUsed,
    );

    return NluRoutingResult(
      result: current,
      tierUsed: tierUsed,
      sttConfidence: sttConfidence,
      sttEngine: sttEngine,
      lowSttConfidence: false,
      requiresRepeat: false,
      requiresReadBack: containsCriticalSlot(current),
    );
  }

  Future<void> recordCorrectionMetric({required bool corrected}) async {
    final db = _db;
    if (db == null) return;
    final now = _nowProvider();
    await db.insertLocalMetric(
      id: UuidV7.generate(now: now),
      ts: now.toUtc().millisecondsSinceEpoch,
      name: 'nlu.correction_rate',
      valueMilli: corrected ? 1000 : 0,
      tags: const <String, Object?>{},
    );
  }

  Future<void> _recordMetrics({
    required int elapsedMs,
    required double sttConfidence,
    required String sttEngine,
    required NluTierUsed tierUsed,
  }) async {
    final db = _db;
    if (db == null) return;
    final now = _nowProvider();
    final ts = now.toUtc().millisecondsSinceEpoch;
    final tierCode = switch (tierUsed) {
      NluTierUsed.rules => 1,
      NluTierUsed.slm => 2,
      NluTierUsed.cloud => 3,
    };
    await db.insertLocalMetric(
      id: UuidV7.generate(now: now),
      ts: ts,
      name: 'voice.tap_to_readback_ms',
      valueMilli: elapsedMs * 1000,
      tags: <String, Object?>{'stt_engine': sttEngine},
    );
    await db.insertLocalMetric(
      id: UuidV7.generate(now: now),
      ts: ts,
      name: 'stt.confidence',
      valueMilli: (sttConfidence * 1000).round(),
      tags: <String, Object?>{'stt_engine': sttEngine},
    );
    await db.insertLocalMetric(
      id: UuidV7.generate(now: now),
      ts: ts,
      name: 'stt.engine',
      valueMilli: 1000,
      tags: <String, Object?>{'engine': sttEngine},
    );
    await db.insertLocalMetric(
      id: UuidV7.generate(now: now),
      ts: ts,
      name: 'nlu.tier_used',
      valueMilli: tierCode * 1000,
      tags: <String, Object?>{'tier': tierUsed.name},
    );
  }
}
