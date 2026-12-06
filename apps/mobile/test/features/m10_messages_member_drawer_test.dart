import 'dart:async';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/app/bootstrap.dart';
import 'package:kuralvi_mobile/app/demo_config.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/voice/recorder/voice_recorder.dart';
import 'package:kuralvi_mobile/core/voice/stt/stt_engine.dart';
import 'package:kuralvi_mobile/data/repositories/mock_kuralvi_repository.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_drawer.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

final class _FakePcmSource implements PcmAudioSource {
  final StreamController<Uint8List> _controller =
      StreamController<Uint8List>.broadcast();

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<Stream<Uint8List>> startStream({
    required int sampleRate,
    required int channels,
  }) async => _controller.stream;

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {
    await _controller.close();
  }
}

final class _FakeSttEngine implements SttEngine {
  @override
  String get name => 'fake_local_stt';

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<SttResult> transcribe(
    Uint8List pcm16Mono16k, {
    String locale = 'ta-IN',
  }) async =>
      const SttResult(
        transcript: 'Thank you, noted.',
        confidence: 0.95,
        engineName: 'fake_local_stt',
      );

  @override
  Future<void> unload() async {}
}

ProviderContainer _makeContainer({
  required DateTime fixedNow,
  required KuralviDatabase db,
  required MockKuralviRepository repo,
  bool demoMode = false,
  bool online = true,
}) {
  return ProviderContainer(
    overrides: [
      activeProfileProvider.overrideWith(
        (ref) => const ActiveProfile(
          id: 'mem_meena',
          name: 'Meena K',
          role: Role.member,
        ),
      ),
      localeProvider.overrideWith((ref) => const Locale('en')),
      nowProvider.overrideWithValue(() => fixedNow),
      kuralviRepositoryProvider.overrideWithValue(repo),
      appDbProvider.overrideWithValue(db),
      demoModeProvider.overrideWith((ref) => demoMode),
      onlineConnectivityProvider.overrideWith((ref) => online),
      localSttEngineProvider.overrideWithValue(_FakeSttEngine()),
      voiceRecorderFactoryProvider.overrideWithValue(
        () => VoiceRecorder(
          source: _FakePcmSource(),
          silenceTimeout: const Duration(milliseconds: 50),
          armWallClockTimers: true,
        ),
      ),
    ],
  );
}

void main() {
  final fixedNow = DateTime.utc(2026, 12, 6, 9);

  testWidgets(
    'Member nav shows Home, My Work, mic, Earnings, Messages '
    'and drawer hides demo items in normal mode',
    (tester) async {
      final db = KuralviDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = MockKuralviRepository(nowProvider: () => fixedNow);
      final container = _makeContainer(
        fixedNow: fixedNow,
        db: db,
        repo: repo,
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MediaQuery(
            data: MediaQueryData(size: Size(390, 844)),
            child: KuralviMobileApp(initialLocation: '/m/home'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Member nav = Home · My Work · [mic] · Earnings · Messages
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('My Work'), findsAtLeastNWidgets(1));
      expect(find.text('Earnings'), findsOneWidget);
      expect(find.text('Messages'), findsAtLeastNWidgets(1));
      expect(find.byType(VoiceOrb), findsOneWidget);

      // Open drawer in normal mode -> demo items hidden
      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(KuralviDrawer),
          matching: find.text('Meena K'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(KuralviDrawer),
          matching: find.text('Member · Mullai SHG'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('drawer_lang_toggle')), findsOneWidget);
      expect(find.text('தமிழ்'), findsOneWidget);
      expect(find.text('EN'), findsOneWidget);
      expect(find.byKey(const Key('drawer_sync_card')), findsOneWidget);
      expect(find.text('My records (savings & loans)'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Help (short video tips)'), findsOneWidget);
      expect(find.text('About Kuralvi'), findsOneWidget);
      expect(find.text('Switch profile'), findsNothing);
      expect(find.text('Mocks & integrations disclosure'), findsNothing);
    },
  );

  testWidgets(
    'Member drawer shows Switch profile & disclosure when kDemoMode is true',
    (tester) async {
      final db = KuralviDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = MockKuralviRepository(nowProvider: () => fixedNow);
      final container = _makeContainer(
        fixedNow: fixedNow,
        db: db,
        repo: repo,
        demoMode: true,
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MediaQuery(
            data: MediaQueryData(size: Size(390, 844)),
            child: KuralviMobileApp(initialLocation: '/m/home'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();

      await tester.drag(
        find.descendant(
          of: find.byType(KuralviDrawer),
          matching: find.byType(ListView),
        ),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      expect(find.text('Switch profile'), findsOneWidget);
      expect(find.text('Mocks & integrations disclosure'), findsOneWidget);
      expect(find.text('Demo simulation'), findsNothing);
    },
  );

  testWidgets(
    'Messages tab lists seed messages, marks read & updates Home badge, '
    'and supports TTS + Reply by voice',
    (tester) async {
      final db = KuralviDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = MockKuralviRepository(nowProvider: () => fixedNow);
      final container = _makeContainer(
        fixedNow: fixedNow,
        db: db,
        repo: repo,
        online: false,
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MediaQuery(
            data: MediaQueryData(size: Size(390, 844)),
            child: KuralviMobileApp(initialLocation: '/m/messages'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('₹4,200 sent to your UPI.'), findsOneWidget);
      expect(
        find.text('New order: Jute bags. Your share is 120 bags.'),
        findsOneWidget,
      );
      expect(
        find.text('Group meeting Friday 4 pm at the community hall.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('m10_unread_dot_msg_meena_paid')),
        findsOneWidget,
      );

      // Open message -> marks as read, opens bubble + speaker + Reply by voice
      await tester.tap(find.byKey(const Key('m10_msg_msg_meena_paid')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('m10_unread_dot_msg_meena_paid')),
        findsNothing,
      );

      await tester.tap(
        find.byKey(const Key('m10_bubble_speak_msg_meena_paid')),
      );
      await tester.pump();
      expect(
        container.read(lastSpokenTextProvider),
        '₹4,200 sent to your UPI.',
      );

      await tester.tap(find.byKey(const Key('m10_reply_voice_btn')));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      final afterReply = await repo.getMessages('mem_meena');
      expect(afterReply.any((m) => m.senderName == 'Meena K'), isTrue);

      // Close sheet and navigate to Home -> badge updated from 2 new to 1 new
      Navigator.of(
        tester.element(find.byKey(const Key('m10_reply_voice_btn'))),
      ).pop();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();

      expect(find.text('1 new'), findsOneWidget);
    },
  );
}
