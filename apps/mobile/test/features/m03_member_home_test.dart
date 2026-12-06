import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/app/bootstrap.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/data/repositories/mock_kuralvi_repository.dart';
import 'package:kuralvi_mobile/features/member/m04_report_progress_screen.dart';
import 'package:kuralvi_mobile/features/member/m05_my_work_screen.dart';
import 'package:kuralvi_mobile/features/member/m06_my_earnings_screen.dart';
import 'package:kuralvi_mobile/features/member/m10_messages_screen.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

ProviderContainer _makeContainer({
  required DateTime fixedNow,
  required KuralviDatabase db,
  String profileId = 'mem_meena',
  String profileName = 'Meena K',
  bool online = true,
  SyncVisualState syncState = SyncVisualState.synced,
}) {
  final repo = MockKuralviRepository(nowProvider: () => fixedNow);
  return ProviderContainer(
    overrides: [
      activeProfileProvider.overrideWith(
        (ref) => ActiveProfile(
          id: profileId,
          name: profileName,
          role: Role.member,
        ),
      ),
      localeProvider.overrideWith((ref) => const Locale('en')),
      nowProvider.overrideWithValue(() => fixedNow),
      kuralviRepositoryProvider.overrideWithValue(repo),
      appDbProvider.overrideWithValue(db),
      onlineConnectivityProvider.overrideWith((ref) => online),
      syncStateProvider.overrideWith((ref) => syncState),
    ],
  );
}

void main() {
  final fixedNow = DateTime.utc(2026, 12, 6, 9);

  testWidgets(
    'Meena home shows 60/120, ₹4,200, 2 new, header TTS, and long-press tile TTS',
    (tester) async {
      final db = KuralviDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final container = _makeContainer(fixedNow: fixedNow, db: db);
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

      expect(find.text('Vanakkam, Meena! 👋'), findsOneWidget);
      expect(find.text('Member · Mullai SHG'), findsOneWidget);
      expect(find.text('Jute Bags · ORD-0108'), findsOneWidget);
      expect(find.text('60 / 120 bags'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('10 days left · aim for 6 bags a day'), findsOneWidget);
      expect(find.text("Report today's work"), findsOneWidget);

      expect(
        find.descendant(
          of: find.byKey(const Key('m03_tile_work')),
          matching: find.text('My Work'),
        ),
        findsOneWidget,
      );
      expect(find.text('120 bags'), findsOneWidget);
      expect(find.text('Report Progress'), findsOneWidget);
      expect(find.text('My Earnings'), findsOneWidget);
      expect(find.text('₹4,200'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('m03_tile_messages')),
          matching: find.text('Messages'),
        ),
        findsOneWidget,
      );
      expect(find.text('2 new'), findsOneWidget);
      expect(find.byKey(const Key('m03_saved_on_phone_chip')), findsNothing);

      // Tap header speaker icon
      await tester.tap(find.byIcon(Icons.volume_up_rounded).first);
      await tester.pump();
      expect(
        container.read(lastSpokenTextProvider),
        'Vanakkam Meena. You have 60 bags left in 10 days. You earned ₹4,200.',
      );

      // Long-press a big tile triggers TTS
      final earningsTile = find.byKey(const Key('m03_tile_earnings'));
      await tester.ensureVisible(earningsTile);
      await tester.pumpAndSettle();
      await tester.longPress(earningsTile);
      await tester.pump();
      expect(
        container.read(lastSpokenTextProvider),
        'My Earnings. ₹4,200.',
      );
    },
  );

  testWidgets('Shows Saved on phone chip when offline', (tester) async {
    final db = KuralviDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = _makeContainer(
      fixedNow: fixedNow,
      db: db,
      online: false,
      syncState: SyncVisualState.savedLocally,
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

    expect(find.byKey(const Key('m03_saved_on_phone_chip')), findsOneWidget);
    expect(find.text('Saved on phone'), findsOneWidget);
  });

  testWidgets('Shows EmptyState when member has no active assignments', (
    tester,
  ) async {
    final db = KuralviDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = _makeContainer(
      fixedNow: fixedNow,
      db: db,
      profileId: 'mem_chitra',
      profileName: 'Chitra L',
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

    expect(
      find.text('No work yet. Your leader will send it here.'),
      findsOneWidget,
    );
  });

  for (final entry in <(String, Type)>[
    ('m03_tile_work', M05MyWorkScreen),
    ('m03_tile_report', M04ReportProgressScreen),
    ('m03_tile_earnings', M06MyEarningsScreen),
    ('m03_tile_messages', M10MessagesScreen),
  ]) {
    testWidgets('Tile ${entry.$1} navigates to ${entry.$2}', (tester) async {
      final db = KuralviDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final container = _makeContainer(fixedNow: fixedNow, db: db);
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

      final tile = find.byKey(Key(entry.$1));
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.byType(entry.$2), findsOneWidget);
    });
  }
}
