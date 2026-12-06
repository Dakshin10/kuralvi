import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/app/bootstrap.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/data/repositories/mock_kuralvi_repository.dart';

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
    ],
  );
}

void main() {
  final fixedNow = DateTime.utc(2026, 12, 6, 9);

  testWidgets(
    'Meena sees ₹18,750 total, ORD-0108 breakdown, calculation, '
    'payment history, and receipt sheet',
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
            child: KuralviMobileApp(initialLocation: '/m/earnings'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        container.read(lastSpokenTextProvider),
        'You earned ₹18,750 in total. ₹4,200 from jute bags is paid.',
      );

      expect(find.text('This order (ORD-0108 · Jute Bags)'), findsOneWidget);
      expect(find.text('Earned so far'), findsOneWidget);
      expect(find.text('₹4,200 ✓'), findsOneWidget);
      expect(find.text('Still to come on completion'), findsOneWidget);
      expect(find.text('₹8,400'), findsOneWidget);
      expect(find.text('₹70 per bag × 60 bags'), findsOneWidget);

      expect(find.text('Total earnings'), findsOneWidget);
      expect(find.text('₹18,750'), findsOneWidget);
      expect(find.text('Last 30 days ₹7,200'), findsOneWidget);

      // Expand "How it is calculated"
      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      final calcToggle = find.byKey(const Key('m06_calc_toggle'));
      await tester.tap(calcToggle);
      await tester.pumpAndSettle();
      expect(find.text('₹70 × 60 = ₹4,200'), findsOneWidget);
      expect(find.text('₹30 × 100 = ₹3,000'), findsOneWidget);
      expect(find.text('₹70 × 165 = ₹11,550'), findsOneWidget);

      // Payment history & receipt sheet
      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      final payRow = find.byKey(const Key('m06_pay_row_pay_0108_meena'));
      await tester.tap(payRow);
      await tester.pumpAndSettle();

      expect(find.text('Payment receipt'), findsOneWidget);
      expect(find.text('UPI-DEMO-PAY_0108_MEENA'), findsOneWidget);
      await tester.tap(find.byKey(const Key('m06_receipt_speak_btn')));
      await tester.pump();
      expect(
        container.read(lastSpokenTextProvider),
        contains('UPI-DEMO-PAY_0108_MEENA'),
      );
    },
  );

  testWidgets(
    'New member sees ₹0 cards and EmptyState instead of blank page',
    (tester) async {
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
            child: KuralviMobileApp(initialLocation: '/m/earnings'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Total earnings'), findsOneWidget);
      expect(find.text('₹0'), findsAtLeastNWidgets(2));
      expect(
        find.text(
          'No earnings yet. When you finish work, your money shows here.',
        ),
        findsOneWidget,
      );
    },
  );
}
