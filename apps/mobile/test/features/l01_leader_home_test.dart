import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/app/bootstrap.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/core/voice/tts/tts_engine.dart';
import 'package:kuralvi_mobile/data/repositories/repositories.dart';
import 'package:kuralvi_mobile/features/leader/l01_leader_home_screen.dart';
import 'package:kuralvi_mobile/features/leader/l02_voice_intake_screen.dart';
import 'package:kuralvi_mobile/features/leader/l06_order_detail_screen.dart';
import 'package:kuralvi_mobile/features/leader/l12_orders_list_screen.dart';
import 'package:kuralvi_mobile/features/leader/l15_announcements_screen.dart';
import 'package:kuralvi_mobile/features/leader/l19_payments_screen.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

final class _RecordingTtsDriver implements TtsDriver {
  final List<String> spoken = <String>[];

  @override
  Future<List<Map<String, String>>> getVoices() async => const [
    {'name': 'en-in-x-eng-local', 'locale': 'en-IN'},
  ];

  @override
  Future<bool> isLanguageAvailable(String locale) async => true;

  @override
  Future<void> setLanguage(String locale) async {}

  @override
  Future<void> setSpeechRate(double rate) async {}

  @override
  Future<void> speak(String text) async {
    spoken.add(text);
  }

  @override
  Future<void> stop() async {}
}

ProviderContainer _leaderContainer({
  required DateTime now,
  required _RecordingTtsDriver ttsDriver,
  KuralviRepository? repo,
  Locale locale = const Locale('en'),
  bool online = true,
}) {
  final mockRepo = repo ??
      MockKuralviRepository(
        store: InMemorySnapshotStore(),
        nowProvider: () => now,
      );
  return ProviderContainer(
    overrides: [
      nowProvider.overrideWithValue(() => now),
      activeProfileProvider.overrideWith(
        (ref) => const ActiveProfile(
          id: 'mem_kavitha',
          name: 'Kavitha R',
          role: Role.leader,
        ),
      ),
      localeProvider.overrideWith((ref) => locale),
      onlineConnectivityProvider.overrideWith((ref) => online),
      kuralviRepositoryProvider.overrideWithValue(mockRepo),
      ttsEngineProvider.overrideWithValue(DeviceTtsEngine(driver: ttsDriver)),
    ],
  );
}

void main() {
  final fixedNow = DateTime.utc(2026, 12, 6, 10);

  group('L01LeaderHomeScreen rebuilt dashboard', () {
    testWidgets(
      'displays repository seed metrics, overlap greeting, worst delay, '
      'active orders, quick actions, recent activity, and TTS summary',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final ttsDriver = _RecordingTtsDriver();
        final container = _leaderContainer(now: fixedNow, ttsDriver: ttsDriver);
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: const ValueKey('l01_seed_scope'),
            container: container,
            child: const KuralviMobileApp(
              key: ValueKey('l01_seed_app'),
              initialLocation: '/l/home',
            ),
          ),
        );
        await tester.pumpAndSettle();

        // GreetingCard content + header + legacy removals
        expect(find.byType(L01LeaderHomeScreen), findsOneWidget);
        expect(find.text('Vanakkam, Kavitha! 👋'), findsOneWidget);
        expect(find.text('Group Leader · Mullai SHG'), findsOneWidget);
        expect(find.text('Perur, Coimbatore'), findsOneWidget);
        expect(find.textContaining('Roadmap Modules'), findsNothing);
        expect(find.text('Demo Simulation Menu (Debug)'), findsNothing);
        expect(find.text('Offline mode — voice still works'), findsNothing);
        expect(find.byType(OfflineBanner), findsNothing);

        // GreetingCard overlaps header bottom by 24px
        final headerBox = tester.getRect(find.byType(KuralviHeader));
        final greetingBox = tester.getRect(find.byType(GreetingCard));
        expect(headerBox.bottom - greetingBox.top, closeTo(24, 1));

        // 2x2 StatTiles with exact seed values and danger color on payouts > 0
        expect(find.text('2'), findsOneWidget);
        expect(find.text('15'), findsOneWidget);
        expect(find.text('₹10,190'), findsOneWidget);
        expect(find.text('₹36,000'), findsOneWidget);
        final payoutText = tester.widget<Text>(find.text('₹10,190'));
        expect(payoutText.style?.color, KuralviColors.danger);

        // Needs you alert for Selvi P.
        expect(find.text('Needs you'), findsOneWidget);
        expect(
          find.text('Selvi P. is behind by 20 bags on Jute Bags'),
          findsOneWidget,
        );
        expect(find.text('View suggestion'), findsOneWidget);

        // Speaker button speaks expected summary
        await tester.tap(find.byType(ReadAloudButton));
        await tester.pump();
        expect(
          ttsDriver.spoken.last,
          '2 active orders. ₹10,190 to pay. Selvi is behind by 20 bags.',
        );

        // Scroll to inspect voice hero, active orders, quick actions, activity
        await tester.scrollUntilVisible(
          find.byKey(const Key('l01_voice_hero_card')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Speak to your SHG Assistant'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.byKey(const Key('l01_order_ORD-0109')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.textContaining('205 / 500 · 41%'), findsOneWidget);
        expect(find.textContaining('24 / 200 · 12%'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.byKey(const Key('l01_qa_announce')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('New Order'), findsOneWidget);
        expect(find.text('Allocate Work'), findsOneWidget);
        expect(find.text('Record Payment'), findsOneWidget);
        expect(find.text('Announcement'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('ORD-0109 created by voice'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Kalyani reported 10 bags'), findsOneWidget);
        expect(find.text('Payment ₹4,200 to Meena'), findsOneWidget);
        expect(find.text('ORD-0109 created by voice'), findsOneWidget);
        expect(find.text('5h ago'), findsOneWidget);
        expect(find.text('2d ago'), findsOneWidget);
        expect(find.text('3d ago'), findsOneWidget);
      },
    );

    testWidgets(
      'navigates cleanly from tiles, alerts, voice hero, and shows '
      'OfflineBanner only when offline',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final ttsDriver = _RecordingTtsDriver();
        final container = _leaderContainer(
          now: fixedNow,
          ttsDriver: ttsDriver,
          online: false,
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: const ValueKey('l01_nav_scope'),
            container: container,
            child: const KuralviMobileApp(
              key: ValueKey('l01_nav_app'),
              initialLocation: '/l/home',
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(OfflineBanner), findsOneWidget);

        // Bell opens Announcements
        await tester.tap(find.byIcon(Icons.notifications_none_rounded));
        await tester.pumpAndSettle();
        expect(find.byType(L15AnnouncementsScreen), findsOneWidget);
        tester.state<NavigatorState>(find.byType(Navigator).last).pop();
        await tester.pumpAndSettle();

        // Pending payouts tile navigates to Payments tab
        await tester.ensureVisible(
          find.byKey(const Key('l01_stat_pending_payouts')),
        );
        await tester.tap(find.byKey(const Key('l01_stat_pending_payouts')));
        await tester.pumpAndSettle();
        expect(find.byType(L19PaymentsScreen), findsOneWidget);

        // Return Home tab and test View suggestion -> Order Detail
        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('View suggestion'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('View suggestion'));
        await tester.pumpAndSettle();
        expect(find.byType(L06OrderDetailScreen), findsOneWidget);
        expect(find.textContaining('Jute Bags'), findsAtLeastNWidgets(1));
        tester.state<NavigatorState>(find.byType(Navigator).last).pop();
        await tester.pumpAndSettle();

        // Voice hero -> Voice Intake
        await tester.scrollUntilVisible(
          find.byKey(const Key('l01_voice_hero_card')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(const Key('l01_voice_hero_card')));
        await tester.pumpAndSettle();
        expect(find.byType(L02VoiceIntakeScreen), findsOneWidget);
        tester.state<NavigatorState>(find.byType(Navigator).last).pop();
        await tester.pumpAndSettle();

        // See all -> Orders
        await tester.scrollUntilVisible(
          find.byKey(const Key('l01_order_ORD-0108')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('See all').first);
        await tester.pumpAndSettle();
        expect(find.byType(L12OrdersListScreen), findsOneWidget);
      },
    );

    testWidgets('shows All orders on track ✓ when zero alerts exist', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = MockKuralviRepository(
        store: InMemorySnapshotStore(),
        nowProvider: () => fixedNow,
      );
      // Bring Lakshmi (+10), Revathi (+15), Selvi (+20) up to expected Day 10
      await repo.addProgress('ORD-0108', 'mem_lakshmi', 10, 'caught up');
      await repo.addProgress('ORD-0108', 'mem_revathi', 15, 'caught up');
      await repo.addProgress('ORD-0108', 'mem_selvi', 20, 'caught up');

      final ttsDriver = _RecordingTtsDriver();
      final container = _leaderContainer(
        now: fixedNow,
        ttsDriver: ttsDriver,
        repo: repo,
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          key: const ValueKey('l01_ontrack_scope'),
          container: container,
          child: const KuralviMobileApp(
            key: ValueKey('l01_ontrack_app'),
            initialLocation: '/l/home',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Needs you'), findsNothing);
      expect(find.byKey(const Key('l01_needs_you_alert')), findsNothing);
      expect(find.text('All orders on track ✓'), findsOneWidget);
    });

    testWidgets(
      'renders cleanly in Tamil at 200% text scale with equal-height stat '
      'tiles and clears centre FAB',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final ttsDriver = _RecordingTtsDriver();
        final container = _leaderContainer(
          now: fixedNow,
          ttsDriver: ttsDriver,
          locale: const Locale('ta'),
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: const ValueKey('l01_ta_scope'),
            container: container,
            child: const MediaQuery(
              data: MediaQueryData(
                size: Size(360, 800),
                textScaler: TextScaler.linear(2),
              ),
              child: KuralviMobileApp(
                key: ValueKey('l01_ta_app'),
                initialLocation: '/l/home',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        expect(find.text('வணக்கம், Kavitha! 👋'), findsOneWidget);

        // Equal height in each 2x2 StatTile row despite wrapped Tamil labels
        final topLeft = tester.getSize(
          find.byKey(const Key('l01_stat_active_orders')),
        );
        final topRight = tester.getSize(
          find.byKey(const Key('l01_stat_members')),
        );
        expect(topLeft.height, closeTo(topRight.height, 0.5));

        final bottomLeft = tester.getSize(
          find.byKey(const Key('l01_stat_pending_payouts')),
        );
        final bottomRight = tester.getSize(
          find.byKey(const Key('l01_stat_revenue')),
        );
        expect(bottomLeft.height, closeTo(bottomRight.height, 0.5));

        // Scroll all the way to the bottom and verify nothing overflows and the
        // last activity sits cleanly above the notched bottom nav & centre FAB
        await tester.scrollUntilVisible(
          find.text('ORD-0109 created by voice'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        final scrollableState = tester.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        scrollableState.position.jumpTo(
          scrollableState.position.maxScrollExtent,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final lastItemBox = tester.getRect(
          find.text('ORD-0109 created by voice'),
        );
        final navBarBox = tester.getRect(find.byType(BottomAppBar));
        expect(lastItemBox.bottom, lessThanOrEqualTo(navBarBox.top));
      },
    );
  });
}
