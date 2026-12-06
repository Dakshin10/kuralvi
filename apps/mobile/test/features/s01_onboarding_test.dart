import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/app/bootstrap.dart';
import 'package:kuralvi_mobile/app/demo_config.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/voice/tts/tts_engine.dart';
import 'package:kuralvi_mobile/features/leader/l01_leader_home_screen.dart';
import 'package:kuralvi_mobile/features/member/m03_home_screen.dart';

final class _RecordingTtsDriver implements TtsDriver {
  final List<String> spoken = <String>[];
  final List<String> locales = <String>[];

  @override
  Future<List<Map<String, String>>> getVoices() async => const [
    {'name': 'ta-in-x-tam-local', 'locale': 'ta-IN'},
    {'name': 'en-in-x-eng-local', 'locale': 'en-IN'},
  ];

  @override
  Future<bool> isLanguageAvailable(String locale) async => true;

  @override
  Future<void> setLanguage(String locale) async {
    locales.add(locale);
  }

  @override
  Future<void> setSpeechRate(double rate) async {}

  @override
  Future<void> speak(String text) async {
    spoken.add(text);
  }

  @override
  Future<void> stop() async {}
}

void main() {
  group('S01 Two-step first-launch onboarding', () {
    testWidgets(
      'Step 1 language cards speak via TTS, update live, enable Continue, '
      'and transition cleanly to Step 2 and back',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final db = KuralviDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final ttsDriver = _RecordingTtsDriver();

        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('s01_flow_scope'),
            overrides: [
              appDbProvider.overrideWithValue(db),
              ttsEngineProvider.overrideWithValue(
                DeviceTtsEngine(driver: ttsDriver),
              ),
            ],
            child: const KuralviMobileApp(key: ValueKey('s01_flow_app')),
          ),
        );
        await tester.pumpAndSettle();

        // Step 1 header, logo, tagline, caption, and disabled Continue button
        expect(find.text('Kuralvi'), findsOneWidget);
        expect(
          find.text('உங்கள் குழு, உங்கள் குரல் / Your group, your voice'),
          findsOneWidget,
        );
        expect(
          find.text('Choose your language / மொழியைத் தேர்ந்தெடுங்கள்'),
          findsOneWidget,
        );
        expect(find.text('தமிழ்'), findsOneWidget);
        expect(find.text('English'), findsOneWidget);
        expect(
          find.text('More languages coming soon (Hindi, Telugu)'),
          findsOneWidget,
        );
        expect(find.text('Demo Sim'), findsNothing);
        expect(find.text('Component Gallery (Debug)'), findsNothing);

        final continueBtnFinder = find.byKey(const Key('s01_continue_btn'));
        await tester.scrollUntilVisible(
          continueBtnFinder,
          150,
          scrollable: find.byType(Scrollable).first,
        );
        final initialBtn = tester.widget<FilledButton>(
          find.descendant(
            of: continueBtnFinder,
            matching: find.byWidgetPredicate((w) => w is FilledButton),
          ),
        );
        expect(initialBtn.onPressed, isNull);

        // Speaker buttons speak language name via TTS
        await tester.tap(find.byKey(const Key('s01_speak_ta')));
        await tester.pump();
        expect(ttsDriver.spoken, contains('தமிழ்'));

        await tester.tap(find.byKey(const Key('s01_speak_en')));
        await tester.pump();
        expect(ttsDriver.spoken, contains('English'));

        // Selecting Tamil updates caption & Continue button live to Tamil
        await tester.tap(find.byKey(const Key('s01_lang_ta')));
        await tester.pumpAndSettle();
        expect(
          find.text('மேலும் மொழிகள் விரைவில் (இந்தி, தெலுங்கு)'),
          findsOneWidget,
        );
        expect(find.text('தொடர்க'), findsOneWidget);

        // Switching to English updates back to English live
        await tester.tap(find.byKey(const Key('s01_lang_en')));
        await tester.pumpAndSettle();
        expect(
          find.text('More languages coming soon (Hindi, Telugu)'),
          findsOneWidget,
        );
        expect(find.text('Continue'), findsOneWidget);

        // Continue advances to Step 2
        await tester.ensureVisible(continueBtnFinder);
        await tester.tap(continueBtnFinder);
        await tester.pumpAndSettle();

        expect(find.text('Who is using this phone?'), findsOneWidget);
        expect(find.text('Group Leader'), findsOneWidget);
        expect(
          find.text('Take orders, assign work, pay members'),
          findsOneWidget,
        );
        expect(find.text('Member'), findsOneWidget);
        expect(
          find.text('See my work, report progress, check earnings'),
          findsOneWidget,
        );

        // Back arrow returns to Step 1
        await tester.tap(find.byKey(const Key('s01_back_to_lang_btn')));
        await tester.pumpAndSettle();
        expect(
          find.text('Choose your language / மொழியைத் தேர்ந்தெடுங்கள்'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Leader flow picks seeded Kavitha R -> Leader Home and remembers choice '
      'on next launch',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final db = KuralviDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final ttsDriver = _RecordingTtsDriver();

        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('s01_leader_first_scope'),
            overrides: [
              appDbProvider.overrideWithValue(db),
              ttsEngineProvider.overrideWithValue(
                DeviceTtsEngine(driver: ttsDriver),
              ),
            ],
            child: const KuralviMobileApp(
              key: ValueKey('s01_leader_first_app'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('s01_lang_en')));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('s01_continue_btn')));
        await tester.tap(find.byKey(const Key('s01_continue_btn')));
        await tester.pumpAndSettle();

        // Tap Group Leader card -> picker sheet shows seeded leader Kavitha R
        await tester.tap(find.byKey(const Key('s01_role_leader_card')));
        await tester.pumpAndSettle();
        expect(find.text('Kavitha R'), findsOneWidget);

        await tester.tap(find.byKey(const Key('s01_pick_mem_kavitha')));
        await tester.pumpAndSettle();
        expect(find.byType(L01LeaderHomeScreen), findsOneWidget);

        // Next launch against same database restores language & routes to
        // Leader Home automatically
        final container2 = ProviderContainer(
          overrides: [
            appDbProvider.overrideWithValue(db),
            ttsEngineProvider.overrideWithValue(
              DeviceTtsEngine(driver: ttsDriver),
            ),
          ],
        );
        addTearDown(container2.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: const ValueKey('s01_leader_relaunch_scope'),
            container: container2,
            child: const KuralviMobileApp(
              key: ValueKey('s01_leader_relaunch_app'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(L01LeaderHomeScreen), findsOneWidget);
        expect(container2.read(localeProvider).languageCode, 'en');
        expect(container2.read(activeProfileProvider).role, Role.leader);
        expect(container2.read(activeProfileProvider).id, 'mem_kavitha');
      },
    );

    testWidgets(
      'Member flow picks seeded Meena K -> Member Home and renders cleanly at '
      '200% scale',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final db = KuralviDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final ttsDriver = _RecordingTtsDriver();

        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('s01_member_scope'),
            overrides: [
              appDbProvider.overrideWithValue(db),
              demoModeProvider.overrideWith((ref) => false),
              ttsEngineProvider.overrideWithValue(
                DeviceTtsEngine(driver: ttsDriver),
              ),
            ],
            child: const MediaQuery(
              data: MediaQueryData(
                size: Size(360, 800),
                textScaler: TextScaler.linear(2),
              ),
              child: KuralviMobileApp(key: ValueKey('s01_member_app')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final step1Scroll = find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ).first;
        await tester.scrollUntilVisible(
          find.byKey(const Key('s01_lang_ta')),
          150,
          scrollable: step1Scroll,
        );
        await tester.tap(find.byKey(const Key('s01_lang_ta')));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byKey(const Key('s01_continue_btn')),
          150,
          scrollable: step1Scroll,
        );
        await tester.tap(find.byKey(const Key('s01_continue_btn')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.ensureVisible(
          find.byKey(const Key('s01_role_member_card')),
        );
        await tester.tap(find.byKey(const Key('s01_role_member_card')));
        await tester.pumpAndSettle();
        expect(find.text('Meena K'), findsOneWidget);

        await tester.tap(find.byKey(const Key('s01_pick_mem_meena')));
        await tester.pumpAndSettle();
        expect(find.byType(M03HomeScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
