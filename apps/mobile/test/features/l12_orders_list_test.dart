import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/app/bootstrap.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/data/repositories/mock_kuralvi_repository.dart';
import 'package:kuralvi_mobile/features/leader/l02_voice_intake_screen.dart';
import 'package:kuralvi_mobile/features/leader/l06_order_detail_screen.dart';
import 'package:kuralvi_mobile/features/leader/l12_orders_list_screen.dart';
import 'package:kuralvi_mobile/features/leader/order_detail/allocation_tab.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

Widget _buildOrdersApp({
  required DateTime fixedNow,
  MockKuralviRepository? repo,
  double textScale = 1,
}) {
  final repository = repo ?? MockKuralviRepository(nowProvider: () => fixedNow);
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
      kuralviRepositoryProvider.overrideWithValue(repository),
    ],
    child: MediaQuery(
      data: MediaQueryData(
        size: const Size(360, 800),
        textScaler: TextScaler.linear(textScale),
      ),
      child: const KuralviMobileApp(initialLocation: '/l/orders'),
    ),
  );
}

void main() {
  final fixedNow = DateTime(2026, 12, 6, 10);

  group('L12OrdersListScreen', () {
    testWidgets(
      'renders tab counts, rich seed cards, completed summary, and '
      'Drafts empty state',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(_buildOrdersApp(fixedNow: fixedNow));
        await tester.pumpAndSettle();

        expect(find.byType(L12OrdersListScreen), findsOneWidget);
        expect(find.text('Active (2)'), findsOneWidget);
        expect(find.text('Completed (2)'), findsOneWidget);
        expect(find.text('Drafts (0)'), findsOneWidget);

        // ORD-0108 card details
        expect(find.text('Jute Bags (Handicraft)'), findsOneWidget);
        expect(find.text('ORD-0108'), findsOneWidget);
        expect(find.text('205 / 500 bags'), findsOneWidget);
        expect(find.text('41%'), findsOneWidget);
        expect(find.text('10 days left'), findsOneWidget);
        expect(find.text('5 members'), findsOneWidget);
        expect(find.text('₹8,750 due'), findsOneWidget);
        expect(find.text('3 members behind'), findsOneWidget);

        // ORD-0109 card
        expect(find.text('Palm-leaf Baskets'), findsOneWidget);
        expect(find.text('ORD-0109'), findsOneWidget);

        // Bottom CTA
        expect(find.text('Speak a new order'), findsOneWidget);
        expect(find.text('+ New Order'), findsNothing);

        // Switch to Completed tab
        await tester.tap(find.text('Completed (2)'));
        await tester.pumpAndSettle();
        expect(find.text('ORD-0107'), findsOneWidget);
        expect(find.text('Cotton Masks'), findsOneWidget);
        expect(find.text('Completed 6 days ago · all paid ✓'), findsOneWidget);

        // Switch to Drafts tab -> EmptyState
        await tester.tap(find.text('Drafts (0)'));
        await tester.pumpAndSettle();
        expect(find.byType(EmptyState), findsOneWidget);
        expect(find.text('No drafts'), findsOneWidget);
        expect(
          find.text('Orders you save without assigning appear here.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'search icon filters by product or order ID and card tap routes to '
      'right tab',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(_buildOrdersApp(fixedNow: fixedNow));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('l12_search_btn')));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('l12_search_field')),
          'ORD-0109',
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('l12_order_ORD-0109')), findsOneWidget);
        expect(find.text('Palm-leaf Baskets'), findsOneWidget);
        expect(find.byKey(const Key('l12_order_ORD-0108')), findsNothing);

        // ORD-0109 has no delay alerts -> opens Allocation tab
        await tester.tap(find.byKey(const Key('l12_order_ORD-0109')));
        await tester.pumpAndSettle();

        expect(find.byType(L06OrderDetailScreen), findsOneWidget);
        expect(find.byType(AllocationTab), findsOneWidget);
      },
    );

    testWidgets(
      'tapping behind order opens Progress tab; CTA tap opens L02 and '
      'long-press opens manual sheet',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(_buildOrdersApp(fixedNow: fixedNow));
        await tester.pumpAndSettle();

        // Tap ORD-0108 (has delay alerts) -> opens Progress tab
        await tester.tap(find.byKey(const Key('l12_order_ORD-0108')));
        await tester.pumpAndSettle();
        expect(find.byType(L06OrderDetailScreen), findsOneWidget);
        expect(find.text('Production progress'), findsOneWidget);

        // Return to Orders
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Scroll to bottom and press left side of full-width CTA (clear of FAB)
        await tester.drag(find.byType(ListView), const Offset(0, -300));
        await tester.pumpAndSettle();
        final ctaTopLeft = tester.getTopLeft(
          find.byKey(const Key('l12_speak_order_btn')),
        );
        await tester.longPressAt(ctaTopLeft + const Offset(40, 26));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('l12_manual_order_sheet')), findsOneWidget);

        await tester.tap(find.byKey(const Key('l12_manual_create_btn')));
        await tester.pumpAndSettle();
        expect(find.byType(L06OrderDetailScreen), findsOneWidget);

        // Return and tap "Speak a new order" -> opens L02VoiceIntakeScreen
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.drag(find.byType(ListView), const Offset(0, -300));
        await tester.pumpAndSettle();
        final ctaTopLeft2 = tester.getTopLeft(
          find.byKey(const Key('l12_speak_order_btn')),
        );
        await tester.tapAt(ctaTopLeft2 + const Offset(40, 26));
        await tester.pumpAndSettle();
        expect(find.byType(L02VoiceIntakeScreen), findsOneWidget);
      },
    );

    testWidgets('renders cleanly at 200% text scale', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _buildOrdersApp(fixedNow: fixedNow, textScale: 2),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
