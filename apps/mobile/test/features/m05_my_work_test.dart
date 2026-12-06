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

ProviderContainer _makeContainer({
  required DateTime fixedNow,
  required KuralviDatabase db,
  String profileId = 'mem_meena',
  String profileName = 'Meena K',
}) {
  final repo = MockKuralviRepository(nowProvider: () => fixedNow);
  return ProviderContainer(
    overrides: [
      activeProfileProvider.overrideWith(
        (ref) =>
            ActiveProfile(id: profileId, name: profileName, role: Role.member),
      ),
      localeProvider.overrideWith((ref) => const Locale('en')),
      nowProvider.overrideWithValue(() => fixedNow),
      kuralviRepositoryProvider.overrideWithValue(repo),
      appDbProvider.overrideWithValue(db),
    ],
  );
}

void main() {
  final fixedNow = DateTime.utc(2026, 12, 6, 9);

  testWidgets('Meena sees ORD-0108 details, rate, total, report history, '
      "finished work, and Tell today's work navigates to M04", (tester) async {
    final db = KuralviDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = _makeContainer(fixedNow: fixedNow, db: db);
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MediaQuery(
          data: MediaQueryData(size: Size(390, 844)),
          child: KuralviMobileApp(initialLocation: '/m/work'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My Work'), findsOneWidget);
    expect(find.text('Jute Bags'), findsOneWidget);
    expect(find.text('ORD-0108'), findsOneWidget);
    expect(find.text('Your share: 120 bags'), findsOneWidget);
    expect(find.text('60 of 120 bags done'), findsOneWidget);
    // No bare percentage without words on member screens
    expect(find.text('50%'), findsNothing);
    expect(find.textContaining('10 days left'), findsOneWidget);
    expect(find.text('₹70 a bag · You will get ₹8,400'), findsOneWidget);

    // History of reports
    expect(find.text('History of reports'), findsOneWidget);
    expect(find.text('+60 bags'), findsOneWidget);

    // Finished work section
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.textContaining('Finished work'), findsOneWidget);
    expect(find.text('ORD-0107 · Cotton Masks'), findsOneWidget);
    expect(find.text('100/100'), findsOneWidget);
    expect(find.text('₹3,000 paid ✓'), findsOneWidget);

    // Collapse finished work
    await tester.tap(find.byKey(const Key('m05_finished_toggle')));
    await tester.pumpAndSettle();
    expect(find.text('ORD-0107 · Cotton Masks'), findsNothing);

    // Scroll back up and tap Tell today's work -> M04
    await tester.drag(find.byType(ListView).first, const Offset(0, 300));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('m05_update_btn_ORD-0108')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(M04ReportProgressScreen), findsOneWidget);
  });

  testWidgets('Selvi sees gentle warn banner without red or "late"', (
    tester,
  ) async {
    final db = KuralviDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = _makeContainer(
      fixedNow: fixedNow,
      db: db,
      profileId: 'mem_selvi',
      profileName: 'Selvi P',
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MediaQuery(
          data: MediaQueryData(size: Size(390, 844)),
          child: KuralviMobileApp(initialLocation: '/m/work'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('A little behind. 6 bags a day will finish on time.'),
      findsOneWidget,
    );
  });

  testWidgets('EmptyState appears when member has no active work', (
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
          child: KuralviMobileApp(initialLocation: '/m/work'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('No work yet. Your leader will send it here.'),
      findsOneWidget,
    );
  });
}
