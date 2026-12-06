import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/core/agent/tools.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/demo/demo_scenario_generator.dart';
import 'package:kuralvi_mobile/core/oplog/op_writer.dart';
import 'package:kuralvi_mobile/core/voice/cloud_ai_adapters.dart';
import 'package:kuralvi_mobile/core/voice/nlu/grammar.dart';
import 'package:kuralvi_mobile/core/voice/nlu/nlu_router.dart';
import 'package:kuralvi_mobile/core/voice/tts/tts_engine.dart';
import 'package:kuralvi_mobile/features/leader/l15_announcements_screen.dart';
import 'package:kuralvi_mobile/features/member/m04_report_progress_screen.dart';
import 'package:kuralvi_mobile/features/member/m07_why_amount_screen.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

final class _FakeAiGateway implements AiGateway {
  bool failWith429 = false;
  int explainCalls = 0;
  int extractCalls = 0;
  int sttCalls = 0;
  int draftCalls = 0;

  @override
  Future<AiChatResultDto> chat({required String message, String? sessionId}) {
    throw UnimplementedError();
  }

  @override
  Future<AiAnnouncementDraftDto> draftAnnouncement({
    required String topic,
  }) async {
    draftCalls += 1;
    if (failWith429) {
      throw const ApiError(
        code: 'AI_BUDGET_EXHAUSTED',
        message: 'Daily budget reached',
        messageTa: 'வரம்பு முடிந்தது',
        statusCode: 429,
      );
    }
    return AiAnnouncementDraftDto(
      textTa: 'நாளை காலை 9 மணிக்கு $topic.',
      textEn: 'Tomorrow at 9 AM: $topic.',
      provider: 'groq',
      latencyMs: 90,
    );
  }

  @override
  Future<AiExplainResultDto> explain({
    required String text,
    String language = 'ta',
  }) async {
    explainCalls += 1;
    if (failWith429) {
      throw const ApiError(
        code: 'AI_BUDGET_EXHAUSTED',
        message: 'Daily budget reached',
        messageTa: 'வரம்பு முடிந்தது',
        statusCode: 429,
      );
    }
    return const AiExplainResultDto(
      text: 'You stitched 120 bags at ₹70 each for ₹8400 total.',
      aiExplanation: true,
      fallback: false,
      provider: 'groq',
      latencyMs: 75,
    );
  }

  @override
  Future<AiExtractResultDto> extract({
    required String utterance,
    String langHint = 'ta',
    List<String> expectedIntents = const <String>[],
    Map<String, Object?> context = const <String, Object?>{},
  }) async {
    extractCalls += 1;
    if (failWith429) {
      throw const ApiError(
        code: 'AI_BUDGET_EXHAUSTED',
        message: 'Daily budget reached',
        messageTa: 'வரம்பு முடிந்தது',
        statusCode: 429,
      );
    }
    return const AiExtractResultDto(
      intent: 'report_progress',
      confidence: 0.92,
      slots: <String, Object?>{'units': 25},
      missing: <String>[],
      provider: 'groq',
      latencyMs: 110,
    );
  }

  @override
  Future<SpeechSttResultDto> transcribeAudio({
    required Uint8List audioBytes,
    String filename = 'utt.wav',
  }) async {
    sttCalls += 1;
    expect(String.fromCharCodes(audioBytes.sublist(0, 4)), 'RIFF');
    return const SpeechSttResultDto(
      transcript: '25 பை முடிச்சேன்',
      confidence: 0.9,
      provider: 'groq',
      latencyMs: 120,
    );
  }
}

final class _SilentTtsDriver implements TtsDriver {
  final List<String> spoken = <String>[];

  @override
  Future<List<Map<String, String>>> getVoices() async => const [
    {'name': 'ta-in', 'locale': 'ta-IN'},
  ];

  @override
  Future<bool> isLanguageAvailable(String locale) async => true;

  @override
  Future<void> setLanguage(String locale) async {}

  @override
  Future<void> setSpeechRate(double rate) async {}

  @override
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> stop() async {}
}

File _findDemoWorldFile() {
  final direct = File('../../shared/fixtures/demo_world.json');
  if (direct.existsSync()) return direct;
  return File('shared/fixtures/demo_world.json');
}

Future<KuralviDatabase> _seedDemoDb() async {
  final db = KuralviDatabase.forTesting(NativeDatabase.memory());
  final seedStart = DateTime.utc(2026, 12, 1, 8);
  final writer = OpWriter(
    db: db,
    deviceId: 'dev_phase9a_test',
    nowProvider: () => seedStart,
  );
  final gen = DemoScenarioGenerator(db: db, opWriter: writer);
  await gen.seedFromFile(_findDemoWorldFile());
  await writer.createPayoutRule(
    profileId: 'mem_kavitha',
    groupId: 'grp_mullai',
    orderId: 'ord_mullai_001',
    ruleVersion: 1,
    ruleJson:
        '{"rule_type":"piece_rate","rate_paise":7000,'
        '"materials_paise":0,"other_expenses_paise":0,'
        '"leader_stipend_paise":0,"group_fund_pct":0,'
        '"deductions_allowed":["advance","waste_damage"]}',
  );
  return db;
}

Widget _wrapWithApp(ProviderContainer container, Widget home) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      theme: KuralviTheme.light(),
      locale: const Locale('en'),
      supportedLocales: KuralviLocalizations.supportedLocales,
      localizationsDelegates: KuralviLocalizations.localizationsDelegates,
      home: home,
    ),
  );
}

void main() {
  test(
    'CloudNluHook + CloudSttEngine respect consent, WAV header & 429',
    () async {
      final gw = _FakeAiGateway();
      var exhaustedNotified = false;
      final hook = AiGatewayNluHook(
        gateway: gw,
        onBudgetOrCloudUnavailable: () => exhaustedNotified = true,
      );
      final router = NluRouter(
        grammar: const RulesNluGrammar(),
        cloudHook: hook,
      );

      final noConsent = await router.route(
        transcript: 'maybe something unclear',
        sttConfidence: 0.95,
        sttEngine: 'rules',
        cloudAiConsented: false,
        isOnline: true,
        elapsedMs: 12,
      );
      expect(gw.extractCalls, 0);
      expect(noConsent.tierUsed, NluTierUsed.rules);

      final withConsent = await router.route(
        transcript: 'need cloud help parsing 25 units',
        sttConfidence: 0.95,
        sttEngine: 'rules',
        cloudAiConsented: true,
        isOnline: true,
        elapsedMs: 12,
      );
      expect(gw.extractCalls, 1);
      expect(withConsent.tierUsed, NluTierUsed.cloud);
      expect(withConsent.result.slots['units'], 25);

      gw.failWith429 = true;
      final after429 = await router.route(
        transcript: 'need cloud help again',
        sttConfidence: 0.95,
        sttEngine: 'rules',
        cloudAiConsented: true,
        isOnline: true,
        elapsedMs: 12,
      );
      expect(exhaustedNotified, isTrue);
      expect(after429.tierUsed, NluTierUsed.rules);

      final sttEngine = buildCloudSttEngine(gateway: gw);
      final sttRes = await sttEngine.transcribe(
        Uint8List.fromList(<int>[0, 1, 2, 3]),
      );
      expect(gw.sttCalls, 1);
      expect(sttRes.transcript, '25 பை முடிச்சேன்');
    },
  );

  testWidgets('M07 shows AI explanation when consented and falls back on 429', (
    tester,
  ) async {
    final db = await _seedDemoDb();
    addTearDown(db.close);
    final now = DateTime.utc(2026, 12, 10, 9);
    final writer = OpWriter(
      db: db,
      deviceId: 'dev_phase9a_test',
      nowProvider: () => now,
    );
    final tools = AgentToolExecutor(
      db: db,
      opWriter: writer,
      nowProvider: () => now,
    );
    final computed = await tools.computeLedgerTool(
      actor: const ToolActor(
        profileId: 'mem_kavitha',
        groupId: 'grp_mullai',
        role: Role.leader,
        pinVerified: true,
      ),
      input: const <String, Object?>{'order_id': 'ord_mullai_001'},
    );
    final ledgerId =
        (computed as Ok<ToolResult<LedgerToolOutput>>).value.data.ledgerId;
    final lines = await db.getLedgerLinesForLedger(ledgerId);
    final meenaLine = lines.firstWhere((l) => l.memberId == 'mem_meena');

    final gw = _FakeAiGateway();
    final tts = _SilentTtsDriver();
    final container = ProviderContainer(
      overrides: [
        appDbProvider.overrideWithValue(db),
        aiGatewayProvider.overrideWithValue(gw),
        onlineConnectivityProvider.overrideWith((ref) => true),
        localeProvider.overrideWith((ref) => const Locale('en')),
        ttsEngineProvider.overrideWithValue(DeviceTtsEngine(driver: tts)),
        activeProfileProvider.overrideWith(
          (ref) => const ActiveProfile(
            id: 'mem_meena',
            name: 'Meena',
            role: Role.member,
          ),
        ),
        appSettingsProvider.overrideWith(
          (ref) => const AppSettingsState(cloudAiConsented: true),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      _wrapWithApp(container, M07WhyAmountScreen(lineId: meenaLine.id)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('m07_hear_simple_btn')));
    await tester.pumpAndSettle();

    expect(gw.explainCalls, 1);
    expect(find.byKey(const Key('m07_ai_explanation_badge')), findsOneWidget);
    expect(find.textContaining('₹8400'), findsWidgets);

    gw.failWith429 = true;
    await tester.tap(find.byKey(const Key('m07_hear_simple_btn')));
    await tester.pumpAndSettle();

    expect(container.read(cloudAiBudgetExhaustedProvider), isTrue);
    expect(
      find.byKey(const Key('m07_local_fallback_badge')),
      findsOneWidget,
    );
  });

  testWidgets('M04 stays usable on budget exhaustion & L15 drafts AI', (
    tester,
  ) async {
    final db = await _seedDemoDb();
    addTearDown(db.close);
    final gw = _FakeAiGateway();

    final m04Container = ProviderContainer(
      overrides: [
        appDbProvider.overrideWithValue(db),
        aiGatewayProvider.overrideWithValue(gw),
        cloudAiBudgetExhaustedProvider.overrideWith((ref) => true),
        localeProvider.overrideWith((ref) => const Locale('en')),
        ttsEngineProvider.overrideWithValue(
          DeviceTtsEngine(driver: _SilentTtsDriver()),
        ),
        activeProfileProvider.overrideWith(
          (ref) => const ActiveProfile(
            id: 'mem_meena',
            name: 'Meena',
            role: Role.member,
          ),
        ),
      ],
    );
    addTearDown(m04Container.dispose);

    await tester.pumpWidget(
      _wrapWithApp(m04Container, const M04ReportProgressScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.byType(M04ReportProgressScreen), findsOneWidget);
    expect(
      find.byKey(const Key('offline_voice_still_works_chip')),
      findsNothing,
    );

    final l15Container = ProviderContainer(
      overrides: [
        appDbProvider.overrideWithValue(db),
        aiGatewayProvider.overrideWithValue(gw),
        onlineConnectivityProvider.overrideWith((ref) => true),
        localeProvider.overrideWith((ref) => const Locale('en')),
        ttsEngineProvider.overrideWithValue(
          DeviceTtsEngine(driver: _SilentTtsDriver()),
        ),
        activeProfileProvider.overrideWith(
          (ref) => const ActiveProfile(
            id: 'mem_kavitha',
            name: 'Kavitha',
            role: Role.leader,
          ),
        ),
        appSettingsProvider.overrideWith(
          (ref) => const AppSettingsState(cloudAiConsented: true),
        ),
      ],
    );
    addTearDown(l15Container.dispose);

    await tester.pumpWidget(
      _wrapWithApp(l15Container, const L15AnnouncementsScreen()),
    );
    await tester.pumpAndSettle();

    final beforeCount = (await db.getAnnouncementsForGroup(
      'grp_mullai',
    )).length;
    await tester.tap(find.byKey(const Key('l15_ai_draft_btn')));
    await tester.pumpAndSettle();

    expect(gw.draftCalls, 1);
    expect(find.textContaining('Tomorrow at 9 AM'), findsOneWidget);
    final afterDraftCount = (await db.getAnnouncementsForGroup(
      'grp_mullai',
    )).length;
    expect(afterDraftCount, beforeCount);
  });
}
