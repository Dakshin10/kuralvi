import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/app/bootstrap.dart';
import 'package:kuralvi_mobile/app/demo_config.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/data/repositories/mock_kuralvi_repository.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

ProviderContainer _makeContainer({
  required DateTime fixedNow,
  required KuralviDatabase db,
  required MockKuralviRepository repo,
  Role role = Role.member,
  String profileId = 'mem_meena',
  String profileName = 'Meena K',
  bool online = true,
}) {
  return ProviderContainer(
    overrides: [
      activeProfileProvider.overrideWith(
        (ref) => ActiveProfile(
          id: profileId,
          name: profileName,
          role: role,
        ),
      ),
      localeProvider.overrideWith((ref) => const Locale('en')),
      nowProvider.overrideWithValue(() => fixedNow),
      kuralviRepositoryProvider.overrideWithValue(repo),
      appDbProvider.overrideWithValue(db),
      onlineConnectivityProvider.overrideWith((ref) => online),
      demoModeProvider.overrideWith((ref) => true),
    ],
  );
}

void main() {
  final fixedNow = DateTime.utc(2026, 12, 6, 9);

  testWidgets(
    'Force offline in Demo Sim shows OfflineBanner and opens OfflineInfoScreen',
    (tester) async {
      final db = KuralviDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = MockKuralviRepository(nowProvider: () => fixedNow);
      final container = _makeContainer(
        fixedNow: fixedNow,
        db: db,
        repo: repo,
        role: Role.leader,
        profileId: 'mem_kavitha',
        profileName: 'Kavitha R',
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MediaQuery(
            data: MediaQueryData(size: Size(390, 844)),
            child: KuralviMobileApp(initialLocation: '/debug/sim'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(OfflineBanner), findsNothing);
      await tester.tap(find.byKey(const Key('sim_force_offline_switch')));
      await tester.pumpAndSettle();

      expect(container.read(onlineConnectivityProvider), isFalse);
      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(
        find.text('Offline — your work is saved on this phone'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('offline_banner_tap')));
      await tester.pumpAndSettle();

      expect(find.text("You're offline"), findsOneWidget);
      expect(find.text('Create and update orders'), findsOneWidget);
      expect(find.text('Use voice in Tamil (on-device)'), findsOneWidget);
      expect(find.text('0 changes waiting'), findsOneWidget);

      final okBtn = find.byKey(const Key('offline_info_ok_btn'));
      await tester.ensureVisible(okBtn);
      await tester.pumpAndSettle();
      await tester.tap(okBtn);
      await tester.pumpAndSettle();

      expect(find.text("You're offline"), findsNothing);
      expect(find.text('Demo Simulation Menu'), findsOneWidget);
    },
  );

  testWidgets(
    'Offline progress report shows cloud icon, syncs on reconnect with '
    'top snackbar, shows green tick for 3s, then clears',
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
            child: KuralviMobileApp(initialLocation: '/m/work/ORD-0108/report'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(OfflineBanner), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('m04_voice_transcript_field')),
        'இன்னைக்கு 20 பை முடிச்சேன்',
      );
      await tester.tap(find.byKey(const Key('m04_voice_mic_btn')));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView).first, const Offset(0, -350));
      await tester.pumpAndSettle();

      final saveBtn = find.byKey(const Key('m04_save_btn'));
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      final pendingIds = container.read(pendingSyncItemIdsProvider);
      expect(pendingIds, hasLength(1));
      final savedId = pendingIds.first;

      await tester.drag(find.byType(ListView).first, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(
        find.byKey(Key('item_sync_pending_$savedId')),
        findsOneWidget,
      );

      // Go back online: triggers auto-sync, top snackbar, and green tick.
      container.read(onlineConnectivityProvider.notifier).state = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(OfflineBanner), findsNothing);
      expect(container.read(pendingSyncItemIdsProvider), isEmpty);
      expect(
        find.byKey(const Key('back_online_sync_snackbar')),
        findsOneWidget,
      );
      expect(
        find.text('Back online · 1 change synced ✓'),
        findsOneWidget,
      );
      expect(
        find.byKey(Key('item_sync_done_$savedId')),
        findsOneWidget,
      );

      // After 3 seconds, the green tick disappears.
      await tester.pump(const Duration(seconds: 3));
      await tester.pump();
      expect(find.byKey(Key('item_sync_done_$savedId')), findsNothing);
      expect(find.byKey(Key('item_sync_pending_$savedId')), findsNothing);
    },
  );
}
