import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/voice/nlu/grammar.dart';
import 'package:kuralvi_mobile/core/voice/nlu/nlu_router.dart';

final class _SpySlmExtractor implements SlmExtractorHook {
  int calls = 0;

  @override
  String get engineName => 'spy_slm';

  @override
  Future<NluResult?> extract({
    required String transcript,
    String? expectedIntentHint,
  }) async {
    calls += 1;
    return null;
  }
}

final class _SpyCloudExtractor implements CloudNluHook {
  _SpyCloudExtractor({this.nextResult});

  NluResult? nextResult;
  int calls = 0;

  @override
  String get engineName => 'spy_cloud';

  @override
  Future<NluResult?> extract({
    required String transcript,
    String? expectedIntentHint,
  }) async {
    calls += 1;
    return nextResult;
  }
}

void main() {
  const grammar = RulesNluGrammar();

  group('NLU grammar intents & T-NLU-1,2,4,5 + T-VOICE-1', () {
    test(
      'T-NLU-1 & T-NLU-2: parses Tamil words, compounds, and code-mixed',
      () {
        expect(parseTamilNumber('ஐநூறு'), 500);
        expect(parseTamilNumber('இருபது'), 20);
        expect(parseTamilNumber('இருவது'), 20);
        expect(parseTamilNumber('ஐநூற்று இருபது'), 520);

        final tamilOrder = grammar.parse(
          'ஐநூறு பைகள் இருபது நாளில் பைக்கு நூறு ரூபாய்',
        );
        expect(tamilOrder.intent, VoiceIntent.createOrder);
        expect(tamilOrder.slots['quantity'], 500);
        expect(tamilOrder.slots['deadline_days'], 20);
        expect(tamilOrder.slots['price_per_unit_rupees'], 100);
        expect(tamilOrder.missingSlots, isEmpty);

        final codeMixed = grammar.parse('500 bags 20 naal');
        expect(codeMixed.intent, VoiceIntent.createOrder);
        expect(codeMixed.slots['quantity'], 500);
        expect(codeMixed.slots['deadline_days'], 20);
        expect(codeMixed.clarificationSlot, 'price');
      },
    );

    test('T-NLU-4: missing deadline asks ONLY for deadline', () {
      final res = grammar.parse('400 பை ஆர்டர் பைக்கு 95 ரூபாய்');
      expect(res.intent, VoiceIntent.createOrder);
      expect(res.slots['quantity'], 400);
      expect(res.slots['price_per_unit_rupees'], 95);
      expect(res.missingSlots, <String>['deadline_days']);
      expect(res.clarificationSlot, 'deadline_days');
      expect(res.clarificationQuestionEn, contains('days'));
      expect(res.clarificationQuestionTa, contains('நாள'));
    });

    test('T-NLU-5: buyer price vs member rate ambiguity asks user', () {
      final ambiguous = grammar.parse('500 பை ஆர்டர் 20 நாள் 100 ரூபாய்');
      expect(ambiguous.intent, VoiceIntent.createOrder);
      expect(ambiguous.hasAmbiguity, isTrue);
      expect(ambiguous.clarificationSlot, 'price_scope');
      expect(
        ambiguous.clarificationQuestionEn!.toLowerCase(),
        allOf(contains('buyer'), contains('member')),
      );
      expect(ambiguous.clarificationQuestionTa, contains('உறுப்பினர்'));
    });

    test('handles all doc 06 §3 intents cleanly', () {
      final prog = grammar.parse('இன்று 30 பைகள் முடித்தேன்');
      expect(prog.intent, VoiceIntent.reportProgress);
      expect(prog.slots['units'], 30);
      expect(prog.slots['work_date'], 'today');

      expect(
        grammar.parse('நான் எவ்வளவு சம்பாதித்தேன்?').intent,
        VoiceIntent.askEarnings,
      );
      expect(
        grammar.parse('ஆர்டர் எப்படி போகுது?').intent,
        VoiceIntent.askStatus,
      );
      expect(grammar.parse('ஆம் சரி').intent, VoiceIntent.confirm);
      expect(grammar.parse('இல்லை மாத்து').intent, VoiceIntent.deny);

      final edit = grammar.parse('30 இல்லை 35');
      expect(edit.intent, VoiceIntent.edit);
      expect(edit.slots['old_value'], 30);
      expect(edit.slots['new_value'], 35);

      expect(grammar.parse('என் கணக்கு தப்பு').intent, VoiceIntent.dispute);
      expect(grammar.parse('படிச்சு காட்டு').intent, VoiceIntent.readAloud);
    });

    test('T-VOICE-1: speakNumbers converts 840000 paise accurately', () {
      expect(speakNumbers(840000), equals('எட்டாயிரத்து நானூறு ரூபாய்'));
    });
  });

  group('NluRouter chain, thresholds, mandatory read-back, & consent', () {
    late KuralviDatabase db;

    setUp(() {
      db = KuralviDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('critical slots ALWAYS require read-back and log metrics', () async {
      final slm = _SpySlmExtractor();
      final cloud = _SpyCloudExtractor();
      final router = NluRouter(
        grammar: grammar,
        slmHook: slm,
        cloudHook: cloud,
        db: db,
      );

      final outcome = await router.route(
        transcript: 'இன்று 30 பைகள் முடித்தேன்',
        sttConfidence: 0.96,
        sttEngine: 'local_indic_conformer',
        cloudAiConsented: false,
        isOnline: false,
        elapsedMs: 420,
      );

      expect(outcome.tierUsed, NluTierUsed.rules);
      expect(outcome.requiresReadBack, isTrue);
      expect(outcome.result.intent, VoiceIntent.reportProgress);
      expect(outcome.result.slots['units'], 30);
      expect(slm.calls, 0);
      expect(cloud.calls, 0);

      final tiers = await db.getLocalMetricsByName('nlu.tier_used');
      final lat = await db.getLocalMetricsByName('voice.tap_to_readback_ms');
      final sttConf = await db.getLocalMetricsByName('stt.confidence');
      expect(tiers, hasLength(1));
      expect(lat.single.valueMilli, 420 * 1000);
      expect(sttConf.single.valueMilli, 960);

      await router.recordCorrectionMetric(corrected: true);
      final corr = await db.getLocalMetricsByName('nlu.correction_rate');
      expect(corr.single.valueMilli, 1000);
    });

    test(
      'consent-off blocks cloud escalation even when rules+SLM fail',
      () async {
        final slm = _SpySlmExtractor();
        final cloud = _SpyCloudExtractor(
          nextResult: const NluResult(
            intent: VoiceIntent.createOrder,
            confidence: 0.95,
            slots: <String, Object?>{'quantity': 100},
          ),
        );
        final router = NluRouter(
          grammar: grammar,
          slmHook: slm,
          cloudHook: cloud,
          db: db,
        );

        final res = await router.route(
          transcript: 'புரியாத பேச்சு சத்தம்',
          sttConfidence: 0.85,
          sttEngine: 'local_indic_conformer',
          cloudAiConsented: false,
          isOnline: true,
          elapsedMs: 650,
        );

        expect(slm.calls, 1);
        expect(cloud.calls, 0);
        expect(res.tierUsed, NluTierUsed.rules);
        expect(res.result.intent, VoiceIntent.unknown);
      },
    );

    test('tau_stt < 0.70 asks to repeat cleanly below threshold', () async {
      final router = NluRouter(grammar: grammar, db: db);
      final res = await router.route(
        transcript: 'இன்று 30 பைகள்',
        sttConfidence: 0.52,
        sttEngine: 'local_indic_conformer',
        cloudAiConsented: false,
        isOnline: false,
        elapsedMs: 300,
      );
      expect(res.lowSttConfidence, isTrue);
      expect(res.requiresRepeat, isTrue);
    });
  });
}
