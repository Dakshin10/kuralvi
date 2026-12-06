import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/app/bootstrap.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/core/voice/tts/tts_engine.dart';
import 'package:kuralvi_mobile/data/repositories/repositories.dart';
import 'package:kuralvi_mobile/features/leader/order_detail/order_detail_view.dart';
import 'package:kuralvi_mobile/features/member/direct_messages_section.dart';

final class _SilentTtsDriver implements TtsDriver {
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
  Future<void> speak(String text) async {}

  @override
  Future<void> stop() async {}
}

final _now = DateTime.utc(2026, 12, 6, 10);

ProviderContainer _container() {
  final repo = MockKuralviRepository(
    store: InMemorySnapshotStore(),
    nowProvider: () => _now,
  );
  return ProviderContainer(
    overrides: [
      nowProvider.overrideWithValue(() => _now),
      activeProfileProvider.overrideWith(
        (ref) => const ActiveProfile(
          id: 'mem_kavitha',
          name: 'Kavitha R',
          role: Role.leader,
        ),
      ),
      localeProvider.overrideWith((ref) => const Locale('en')),
      kuralviRepositoryProvider.overrideWithValue(repo),
      ttsEngineProvider.overrideWithValue(
        DeviceTtsEngine(driver: _SilentTtsDriver()),
      ),
    ],
  );
}

Future<ProviderContainer> _open(
  WidgetTester tester, {
  String route = '/l/orders/ORD-0108',
}) async {
  await tester.binding.setSurfaceSize(const Size(360, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final container = _container();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: KuralviMobileApp(initialLocation: route),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> _tap(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

String _caption(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('od_alloc_caption'))).data!;

void main() {
  group('Order Detail shell', () {
    testWidgets('header, summary card and three tabs', (tester) async {
      await _open(tester);

      expect(find.byType(RepoOrderDetailView), findsOneWidget);
      expect(find.text('ORD-0108'), findsWidgets);
      expect(find.text('Jute Bags (Handicraft)'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('od_summary_line'))).data,
        'Qty: 500 · Deadline: 16 Dec (10 days left)',
      );
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Allocation'), findsOneWidget);
      expect(find.text('Progress'), findsOneWidget);
      expect(find.text('Details'), findsOneWidget);

      await tester.tap(find.byKey(const Key('od_menu')));
      await tester.pumpAndSettle();
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Cancel order'), findsOneWidget);
      expect(find.text('Share summary'), findsOneWidget);
    });

    testWidgets('Progress and Details tabs render order data', (tester) async {
      await _open(tester);

      await tester.tap(find.text('Progress'));
      await tester.pumpAndSettle();
      expect(find.textContaining('205 / 500'), findsOneWidget);
      expect(find.byKey(const Key('od_approve_btn')), findsNothing);

      await tester.tap(find.text('Details'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('od_details_card')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('od_member_rate'))).data,
        '₹70/bag → payout ₹35,000',
      );
    });

    testWidgets('tab query opens the requested tab', (tester) async {
      await _open(tester, route: '/l/orders/ORD-0108?tab=details');
      expect(find.byKey(const Key('od_details_card')), findsOneWidget);
    });

    testWidgets('share summary copies text; cancel is blocked after work', (
      tester,
    ) async {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final container = await _open(tester);

      await tester.tap(find.byKey(const Key('od_menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Share summary'));
      await tester.pumpAndSettle();
      expect(find.text('Order summary copied'), findsOneWidget);
      expect(copied.single, startsWith('ORD-0108: Jute Bags (Handicraft)'));

      await tester.pump(const Duration(seconds: 5));
      await tester.tap(find.byKey(const Key('od_menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel order'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('od_cancel_confirm')));
      await tester.pumpAndSettle();
      expect(find.textContaining('cannot be cancelled'), findsOneWidget);
      final repo = container.read(kuralviRepositoryProvider);
      expect(await repo.getOrder('ORD-0108'), isNotNull);
    });
  });

  group('Allocation tab', () {
    testWidgets('shows seeded ORD-0108 split, totals and capacity card', (
      tester,
    ) async {
      await _open(tester);

      expect(
        tester.widget<Text>(find.byKey(const Key('od_alloc_title'))).data,
        'Work allocation (5 of 15 members)',
      );
      expect(_caption(tester), '500 / 500 bags assigned ✓');
      for (final row in {
        'mem_meena': '120 bags',
        'mem_lakshmi': '100 bags',
        'mem_revathi': '100 bags',
        'mem_kalyani': '100 bags',
        'mem_selvi': '80 bags',
      }.entries) {
        expect(
          tester.widget<Text>(find.byKey(Key('od_units_${row.key}'))).data,
          row.value,
        );
      }
      expect(find.text('Based on skill and past speed'), findsOneWidget);
      expect(find.byKey(const Key('od_plus_mem_meena')), findsNothing);
      expect(
        find.text('✓ Matches group capacity (5 members, 10 days)'),
        findsOneWidget,
      );
      expect(find.text('Notify members'), findsOneWidget);
      expect(find.text('Approve allocation'), findsNothing);
    });

    testWidgets('manual stepper updates totals live and flags short / over', (
      tester,
    ) async {
      await _open(tester);
      await tester.tap(find.text('Manual'));
      await tester.pumpAndSettle();

      await _tap(tester, 'od_plus_mem_meena');
      expect(_caption(tester), '505 / 500 bags assigned · 5 bags over');
      expect(find.byKey(const Key('od_capacity_card')), findsNothing);
      expect(find.text('Approve allocation'), findsOneWidget);
      expect(
        tester
            .widget<ButtonStyleButton>(
              find.descendant(
                of: find.byKey(const Key('od_approve_btn')),
                matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
              ),
            )
            .onPressed,
        isNull,
        reason: 'cannot approve an over-allocation',
      );

      await _tap(tester, 'od_minus_mem_meena');
      await _tap(tester, 'od_minus_mem_meena');
      expect(_caption(tester), '495 / 500 bags assigned · 5 bags not assigned');
    });

    testWidgets('typing units edits the total', (tester) async {
      await _open(tester);
      await tester.tap(find.text('Manual'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('od_row_mem_selvi')),
          matching: find.byType(TextFormField),
        ),
        '60',
      );
      await tester.pumpAndSettle();
      expect(
        _caption(tester),
        '480 / 500 bags assigned · 20 bags not assigned',
      );
    });

    testWidgets('approve saves the allocation, then Notify messages members', (
      tester,
    ) async {
      final container = await _open(tester);
      await tester.tap(find.text('Manual'));
      await tester.pumpAndSettle();
      await _tap(tester, 'od_minus_mem_selvi');
      await _tap(tester, 'od_plus_mem_meena');
      expect(_caption(tester), '500 / 500 bags assigned ✓');

      await _tap(tester, 'od_approve_btn');

      final repo = container.read(kuralviRepositoryProvider);
      final saved = await repo.getOrder('ORD-0108');
      expect(
        saved!.allocations
            .firstWhere((a) => a.memberId == 'mem_meena')
            .assigned,
        125,
      );
      expect(
        saved.allocations.firstWhere((a) => a.memberId == 'mem_selvi').assigned,
        75,
      );
      expect(find.text('Approve allocation'), findsNothing);
      expect(find.text('Notify members'), findsOneWidget);
      expect(
        (await repo.getMessages(
          'mem_meena',
        )).any((m) => m.body.contains('Your share is 125 bags')),
        isFalse,
        reason: 'approval alone does not message members',
      );

      await _tap(tester, 'od_notify_btn');

      expect(find.text('5 members notified'), findsOneWidget);
      expect(find.text('Members notified'), findsOneWidget);
      final meena = await repo.getMessages('mem_meena');
      expect(
        meena.first.body,
        'New order: Jute Bags (Handicraft). Your share is 125 bags.',
      );
    });

    testWidgets('Add member lists only matching-skill members', (tester) async {
      final container = await _open(tester);
      await tester.tap(find.text('Manual'));
      await tester.pumpAndSettle();

      await _tap(tester, 'od_add_member_btn');
      final members = await container
          .read(kuralviRepositoryProvider)
          .getMembers();
      final assigned = {
        'mem_meena',
        'mem_lakshmi',
        'mem_revathi',
        'mem_kalyani',
        'mem_selvi',
      };
      final eligible = members.where(
        (m) =>
            m.role.name == 'member' &&
            !assigned.contains(m.id) &&
            m.skills.contains('stitching'),
      );
      final other = members.where(
        (m) =>
            m.role.name == 'member' &&
            !assigned.contains(m.id) &&
            !m.skills.contains('stitching'),
      );
      expect(eligible, isNotEmpty);
      for (final m in eligible) {
        expect(find.byKey(Key('od_pick_${m.id}')), findsOneWidget);
      }
      for (final m in other) {
        expect(find.byKey(Key('od_pick_${m.id}')), findsNothing);
      }

      final pick = eligible.first;
      await tester.tap(find.byKey(Key('od_pick_${pick.id}')));
      await tester.pumpAndSettle();
      expect(find.byKey(Key('od_row_${pick.id}')), findsOneWidget);
      await _tap(tester, 'od_plus_${pick.id}');
      expect(_caption(tester), '505 / 500 bags assigned · 5 bags over');
    });
  });

  group('Member side', () {
    testWidgets('DirectMessagesSection shows notified share message', (
      tester,
    ) async {
      final container = _container();
      addTearDown(container.dispose);
      final repo = container.read(kuralviRepositoryProvider);
      await repo.notifyAssignedMembers('ORD-0108');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: DirectMessagesSection(memberId: 'mem_selvi')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('New order: Jute Bags (Handicraft). Your share is 80 bags.'),
        findsOneWidget,
      );
    });
  });
}
