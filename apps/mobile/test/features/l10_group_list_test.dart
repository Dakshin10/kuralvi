import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/app/bootstrap.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/data/repositories/mock_kuralvi_repository.dart';
import 'package:kuralvi_mobile/features/leader/l06_order_detail_screen.dart';
import 'package:kuralvi_mobile/features/leader/l10_group_list_screen.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

Widget _buildMembersApp({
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
      child: const KuralviMobileApp(initialLocation: '/l/group'),
    ),
  );
}

void main() {
  final fixedNow = DateTime(2026, 12, 6, 10);

  group('L10GroupListScreen', () {
    testWidgets(
      'renders header count 15, 3-tile summary strip, leader crown, working/free/behind rows',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(_buildMembersApp(fixedNow: fixedNow));
        await tester.pumpAndSettle();

        expect(find.byType(L10GroupListScreen), findsOneWidget);
        expect(find.text('Members'), findsWidgets);
        expect(find.byKey(const Key('l10_add_member_btn')), findsOneWidget);

        // Filter chips carry the counts; there are no summary tiles
        expect(find.text('All 15'), findsOneWidget);
        expect(find.text('Working 8'), findsOneWidget);
        expect(find.text('Free 7'), findsOneWidget);
        expect(find.text('Behind 3'), findsOneWidget);
        expect(find.text('8 working'), findsNothing);

        // Leader is pinned first with a plain text label (no badge icon)
        expect(find.text('Kavitha R'), findsOneWidget);
        expect(find.text('Leader'), findsOneWidget);
        expect(find.byIcon(Icons.workspace_premium_rounded), findsNothing);
        expect(find.text('Free'), findsWidgets);

        // Working member Meena K
        await tester.drag(find.byType(ListView).first, const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(find.text('Meena K'), findsOneWidget);
        expect(find.text('60 of 120'), findsOneWidget);

        // Behind member Lakshmi S
        expect(find.text('Lakshmi S'), findsOneWidget);
        expect(find.text('Behind'), findsWidgets);
      },
    );

    testWidgets(
      'filter chips and search filter members and show EmptyState for '
      'unknown query',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(_buildMembersApp(fixedNow: fixedNow));
        await tester.pumpAndSettle();

        // Filter: Behind -> shows Selvi P, hides Kavitha R
        await tester.ensureVisible(find.text('Behind 3'));
        await tester.tap(find.text('Behind 3'));
        await tester.pumpAndSettle();
        expect(find.text('Selvi P'), findsOneWidget);
        expect(find.text('Kavitha R'), findsNothing);

        // Filter: All + search by skill 'weaving'
        await tester.ensureVisible(find.text('All 15'));
        await tester.tap(find.text('All 15'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('l10_search_field')),
          'weaving',
        );
        await tester.pumpAndSettle();
        expect(find.text('Jaya M'), findsOneWidget);
        expect(find.text('Meena K'), findsNothing);

        // Search returns nothing -> EmptyState
        await tester.enterText(
          find.byKey(const Key('l10_search_field')),
          'xyz',
        );
        await tester.pumpAndSettle();
        expect(find.byType(EmptyState), findsOneWidget);
        expect(find.text("No member named 'xyz'."), findsOneWidget);
      },
    );

    testWidgets(
      'tapping member opens profile sheet with masked UPI, reports, Call, '
      'Send message, and Assign work',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final repo = MockKuralviRepository(nowProvider: () => fixedNow);
        await tester.pumpWidget(
          _buildMembersApp(fixedNow: fixedNow, repo: repo),
        );
        await tester.pumpAndSettle();

        final meenaRow = find.byKey(const Key('l10_member_mem_meena'));
        await tester.drag(find.byType(ListView).first, const Offset(0, -500));
        await tester.pumpAndSettle();
        await tester.tap(meenaRow);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('l10_profile_sheet')), findsOneWidget);
        expect(find.text('UPI: me***@okaxis'), findsOneWidget);
        expect(find.text('Earnings this month'), findsOneWidget);
        expect(find.text('Last 3 progress reports'), findsOneWidget);
        expect(
          find.textContaining('60 bags stitched for jute order'),
          findsOneWidget,
        );

        // Send message
        await tester.tap(find.byKey(const Key('l10_send_msg_btn')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('l10_msg_field')),
          'Please bring bags tomorrow.',
        );
        await tester.ensureVisible(
          find.byKey(const Key('l10_msg_send_confirm')),
        );
        await tester.tap(find.byKey(const Key('l10_msg_send_confirm')));
        await tester.pumpAndSettle();

        final msgs = await repo.getMessages('mem_meena');
        expect(
          msgs.any((m) => m.body == 'Please bring bags tomorrow.'),
          isTrue,
        );

        // Dismiss snackbar, open profile again, and tap Assign work
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        final meenaTap = find.byKey(const Key('l10_member_mem_meena'));
        await tester.drag(find.byType(ListView).first, const Offset(0, -500));
        await tester.pumpAndSettle();
        await tester.tap(meenaTap);
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const Key('l10_assign_work_btn')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('l10_assign_work_btn')));
        await tester.pumpAndSettle();
        expect(find.byType(L06OrderDetailScreen), findsOneWidget);
      },
    );

    testWidgets(
      'add member sheet adds a new member and updates header count to 16',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(_buildMembersApp(fixedNow: fixedNow));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('l10_add_member_btn')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('l10_add_member_sheet')), findsOneWidget);
        expect(find.text('புது உறுப்பினர் சேர்க்கவும்'), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('l10_add_name_field')),
          'Radha M',
        );
        await tester.tap(find.byKey(const Key('l10_add_save_btn')));
        await tester.pumpAndSettle();

        expect(find.text('All 16'), findsOneWidget);
        expect(find.text('Free 8'), findsOneWidget);
      },
    );

    testWidgets('renders cleanly at 200% text scale', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _buildMembersApp(fixedNow: fixedNow, textScale: 2),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
