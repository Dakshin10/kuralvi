import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/app/bootstrap.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/data/repositories/mock_kuralvi_repository.dart';
import 'package:kuralvi_mobile/features/leader/l14_sync_center_screen.dart';
import 'package:kuralvi_mobile/features/leader/l17_rules_approvers_screen.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_drawer.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

Widget _buildDrawerApp({
  required DateTime fixedNow,
  KuralviDatabase? db,
  ProviderContainer? container,
  int? lastSyncedAtMs,
  double textScale = 1,
}) {
  final app = MediaQuery(
    data: MediaQueryData(
      size: const Size(360, 800),
      textScaler: TextScaler.linear(textScale),
    ),
    child: const KuralviMobileApp(initialLocation: '/l/home'),
  );
  if (container != null) {
    return UncontrolledProviderScope(container: container, child: app);
  }
  final database = db ?? KuralviDatabase(NativeDatabase.memory());
  if (db == null) addTearDown(database.close);
  final repo = MockKuralviRepository(nowProvider: () => fixedNow);
  return ProviderScope(
    overrides: [
      activeProfileProvider.overrideWith(
        (ref) => const ActiveProfile(
          id: 'mem_kavitha',
          name: 'Kavitha R',
          role: Role.leader,
        ),
      ),
      localeProvider.overrideWith((ref) => const Locale('en')),
      nowProvider.overrideWithValue(() => fixedNow),
      kuralviRepositoryProvider.overrideWithValue(repo),
      appDbProvider.overrideWithValue(database),
      if (lastSyncedAtMs != null)
        lastSyncedAtMsProvider.overrideWith((ref) => lastSyncedAtMs),
    ],
    child: app,
  );
}

void main() {
  final fixedNow = DateTime.utc(2026, 12, 6, 10, 10);

  group('KuralviDrawer', () {
    testWidgets(
      'renders gradient header, language toggle, sync card, grouped sections, '
      'and shows log out / switch user',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final twoMinAgoMs = fixedNow
            .subtract(const Duration(minutes: 2))
            .millisecondsSinceEpoch;
        final db = KuralviDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final container = ProviderContainer(
          overrides: [
            activeProfileProvider.overrideWith(
              (ref) => const ActiveProfile(
                id: 'mem_kavitha',
                name: 'Kavitha R',
                role: Role.leader,
              ),
            ),
            localeProvider.overrideWith((ref) => const Locale('en')),
            nowProvider.overrideWithValue(() => fixedNow),
            kuralviRepositoryProvider.overrideWithValue(
              MockKuralviRepository(nowProvider: () => fixedNow),
            ),
            appDbProvider.overrideWithValue(db),
            lastSyncedAtMsProvider.overrideWith((ref) => twoMinAgoMs),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          _buildDrawerApp(fixedNow: fixedNow, container: container),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.menu_rounded));
        await tester.pumpAndSettle();

        expect(find.byType(KuralviDrawer), findsOneWidget);
        final avatar = tester.widget<MemberAvatar>(
          find.descendant(
            of: find.byKey(const Key('drawer_header')),
            matching: find.byType(MemberAvatar),
          ),
        );
        expect(avatar.size, 56);
        expect(find.text('Kavitha R'), findsWidgets);
        expect(find.text('Group Leader · Mullai SHG'), findsWidgets);
        expect(find.text('All data synced · 2 min ago'), findsOneWidget);

        // Grouped sections visible
        expect(find.text('GROUP'), findsOneWidget);
        expect(find.text('TOOLS'), findsOneWidget);
        expect(find.text('APP'), findsOneWidget);
        expect(find.text('DEMO'), findsNothing);
        expect(find.text('Group rules & approvers'), findsOneWidget);
        expect(find.text('Announcements'), findsOneWidget);
        expect(find.text('Activity log'), findsOneWidget);
        expect(
          find.text('Assisted entry (record for a member)'),
          findsOneWidget,
        );
        expect(find.text('Sync & offline'), findsOneWidget);
        expect(find.text('Settings'), findsOneWidget);
        expect(find.text('Help (video tips)'), findsOneWidget);
        expect(find.text('About Kuralvi'), findsOneWidget);
        expect(
          find.text('v1.0.0 · Works offline · On-device voice'),
          findsOneWidget,
        );

        // Toggle language live
        await tester.tap(find.byKey(const Key('drawer_lang_toggle')));
        await tester.pumpAndSettle();
        expect(container.read(localeProvider).languageCode, 'ta');
      },
    );

    testWidgets('shows pending sync count with Sync now and a log out entry', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = KuralviDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      for (var i = 0; i < 3; i++) {
        await db.runOpTransaction((exec) async {
          await exec.insertOpLog(
            OpLogsCompanion.insert(
              opId: 'op_$i',
              deviceId: 'dev_1',
              profileId: 'mem_kavitha',
              entity: 'order',
              entityId: 'ord_$i',
              baseVersion: 1,
              opType: 'create',
              payloadJson: '{}',
              createdAt: fixedNow.millisecondsSinceEpoch,
              state: 'queued',
            ),
          );
        });
      }

      await tester.pumpWidget(_buildDrawerApp(fixedNow: fixedNow, db: db));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();

      expect(find.text('3 changes waiting to sync'), findsOneWidget);
      expect(find.byKey(const Key('drawer_sync_now_btn')), findsOneWidget);

      // Tap Sync now -> clears pending ops
      await tester.tap(find.byKey(const Key('drawer_sync_now_btn')));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();
      expect(find.textContaining('All data synced'), findsOneWidget);

      final drawerScroll = find.descendant(
        of: find.byType(KuralviDrawer),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('drawer_logout')),
        150,
        scrollable: drawerScroll,
      );
      expect(find.text('Log out / switch user'), findsOneWidget);
      expect(find.text('Switch profile'), findsNothing);
      expect(find.text('Component gallery'), findsNothing);
    });

    testWidgets('drawer entries navigate to destination screens cleanly', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(_buildDrawerApp(fixedNow: fixedNow));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Group rules & approvers'));
      await tester.pumpAndSettle();
      expect(find.byType(L17RulesApproversScreen), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sync & offline'));
      await tester.pumpAndSettle();
      expect(find.byType(L14SyncCenterScreen), findsOneWidget);
    });

    testWidgets('log out returns to the role screen and clears saved role', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(_buildDrawerApp(fixedNow: fixedNow));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();
      final drawerScroll = find.descendant(
        of: find.byType(KuralviDrawer),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('drawer_logout')),
        150,
        scrollable: drawerScroll,
      );
      await tester.tap(find.byKey(const Key('drawer_logout')));
      await tester.pumpAndSettle();

      expect(find.text('Who is using this phone?'), findsOneWidget);
      expect(find.byKey(const Key('drawer_logout')), findsNothing);
    });

    testWidgets('renders cleanly at 200% text scale', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _buildDrawerApp(fixedNow: fixedNow, textScale: 2),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
