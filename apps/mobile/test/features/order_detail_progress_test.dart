import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/app/bootstrap.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/core/voice/tts/tts_engine.dart';
import 'package:kuralvi_mobile/data/repositories/repositories.dart';
import 'package:kuralvi_mobile/features/leader/l13_assisted_entry_screen.dart';
import 'package:kuralvi_mobile/features/member/my_repo_work_section.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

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
  String tab = 'progress',
}) async {
  await tester.binding.setSurfaceSize(const Size(360, 2400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final container = _container();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: KuralviMobileApp(initialLocation: '/l/orders/ORD-0108?tab=$tab'),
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

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

void main() {
  group('Progress tab', () {
    testWidgets('production card shows 205 / 500, 41% and an amber bar', (
      tester,
    ) async {
      await _open(tester);

      expect(_text(tester, 'od_prod_title'), '205 / 500 bags');
      expect(_text(tester, 'od_prod_percent'), '41%');
      expect(
        _text(tester, 'od_prod_caption'),
        'Day 10 of 20 · expected by today: 250',
      );
      expect(
        tester
            .widget<KProgressBar>(find.byKey(const Key('od_prod_bar')))
            .isBehind,
        isTrue,
      );
    });

    testWidgets('members sorted by percent with three Behind pills', (
      tester,
    ) async {
      await _open(tester);

      const order = [
        'mem_meena',
        'mem_kalyani',
        'mem_lakshmi',
        'mem_revathi',
        'mem_selvi',
      ];
      final ys = [
        for (final id in order)
          tester.getTopLeft(find.byKey(Key('od_prog_row_$id'))).dy,
      ];
      expect(ys, orderedEquals([...ys]..sort()));
      expect(find.text('60 / 120 · 50%'), findsOneWidget);
      expect(find.text('50 / 100 · 50%'), findsOneWidget);
      expect(find.text('40 / 100 · 40%'), findsOneWidget);
      expect(find.text('35 / 100 · 35%'), findsOneWidget);
      expect(find.text('20 / 80 · 25%'), findsOneWidget);
      expect(find.text('Behind 20'), findsOneWidget);
      expect(find.text('Behind 15'), findsOneWidget);
      expect(find.text('Behind 10'), findsOneWidget);
    });

    testWidgets('delay alert for Selvi with expandable extra members', (
      tester,
    ) async {
      await _open(tester);

      expect(find.text('Delay alert'), findsOneWidget);
      expect(
        find.text('Selvi P. is behind by 20 bags. Move 20 bags to Kalyani A.?'),
        findsOneWidget,
      );
      expect(find.text('Remind Selvi'), findsOneWidget);
      expect(find.text('+2 more members behind'), findsOneWidget);
      expect(find.byKey(const Key('od_extra_alerts')), findsNothing);

      await _tap(tester, 'od_more_alerts');
      expect(find.byKey(const Key('od_extra_alerts')), findsOneWidget);
      expect(find.textContaining('Revathi V'), findsWidgets);
      expect(find.textContaining('Lakshmi S'), findsWidgets);
    });

    testWidgets('Apply moves work, updates both tabs and My Work', (
      tester,
    ) async {
      final container = await _open(tester);

      await _tap(tester, 'od_view_suggestion_btn');
      expect(find.byKey(const Key('od_suggestion_sheet')), findsOneWidget);
      expect(_text(tester, 'od_sugg_from'), 'Selvi P: 80 → 60 bags');
      expect(_text(tester, 'od_sugg_to'), 'Kalyani A: 100 → 120 bags');

      await tester.tap(find.byKey(const Key('od_apply_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Work moved. Both members notified.'), findsOneWidget);
      expect(find.text('20 / 60 · 33%'), findsOneWidget);
      expect(find.text('50 / 120 · 41%'), findsOneWidget);
      expect(_text(tester, 'od_prod_title'), '205 / 500 bags');

      final repo = container.read(kuralviRepositoryProvider);
      expect((await repo.getActivity()).first.title, contains('Work moved'));
      expect(
        (await repo.getMessages('mem_selvi')).first.body,
        contains('now 60 bags'),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: MyRepoWorkSection(memberId: 'mem_selvi')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('20 / 60 bags'), findsOneWidget);
    });

    testWidgets('Remind Selvi stores a gentle reminder message', (
      tester,
    ) async {
      final container = await _open(tester);

      await _tap(tester, 'od_remind_btn');

      expect(find.text('Reminder sent to Selvi P'), findsOneWidget);
      final msgs = await container
          .read(kuralviRepositoryProvider)
          .getMessages('mem_selvi');
      expect(msgs.first.body, contains('gentle reminder'));
    });

    testWidgets('tapping a member shows report history and a Call button', (
      tester,
    ) async {
      await _open(tester);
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

      await tester.ensureVisible(
        find.byKey(const Key('od_prog_row_mem_meena')),
      );
      await tester.tap(find.text('60 / 120 · 50%'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('od_history_sheet')), findsOneWidget);
      expect(find.text('60 bags stitched for jute order'), findsOneWidget);
      expect(find.text('+60 bags'), findsOneWidget);

      await tester.tap(find.byKey(const Key('od_call_btn')));
      await tester.pumpAndSettle();
      expect(copied.single, isNotEmpty);
      expect(find.textContaining('Number copied'), findsOneWidget);
    });

    testWidgets('Record progress opens the assisted entry flow', (
      tester,
    ) async {
      await _open(tester);
      await _tap(tester, 'od_record_progress_btn');
      expect(find.byType(L13AssistedEntryScreen), findsOneWidget);
    });
  });

  group('Details tab', () {
    testWidgets('shows buyer, money, dates, transcript and notes', (
      tester,
    ) async {
      await _open(tester, tab: 'details');

      expect(find.text('Green Earth Exports'), findsOneWidget);
      expect(_text(tester, 'od_buyer_price'), '₹150/bag → order value ₹75,000');
      expect(_text(tester, 'od_member_rate'), '₹70/bag → payout ₹35,000');
      expect(_text(tester, 'od_margin'), '₹40,000');
      expect(_text(tester, 'od_created'), '26 Nov · by voice');
      expect(_text(tester, 'od_deadline'), '16 Dec');
      expect(find.byType(TranscriptBubble), findsOneWidget);
      expect(
        find.textContaining('500 jute bags for Green Earth'),
        findsOneWidget,
      );
      expect(_text(tester, 'od_notes'), '—');
    });

    testWidgets('Mark order completed is disabled below 100%', (tester) async {
      final container = await _open(tester, tab: 'details');

      final button = tester.widget<ButtonStyleButton>(
        find.descendant(
          of: find.byKey(const Key('od_complete_btn')),
          matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
        ),
      );
      expect(button.onPressed, isNull);
      final repo = container.read(kuralviRepositoryProvider);
      expect(await repo.completeOrder('ORD-0108'), isFalse);
    });

    testWidgets('overflow > Edit changes buyer, price, rate and notes', (
      tester,
    ) async {
      final container = await _open(tester, tab: 'details');

      await tester.tap(find.byKey(const Key('od_menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('od_edit_buyer')),
        'Kovai Mart',
      );
      await tester.enterText(
        find.byKey(const Key('od_edit_buyer_price')),
        '160',
      );
      await tester.enterText(find.byKey(const Key('od_edit_rate')), '75');
      await tester.enterText(
        find.byKey(const Key('od_edit_notes')),
        'Pack in 10s',
      );
      await _tap(tester, 'od_edit_save');

      expect(find.text('Kovai Mart'), findsOneWidget);
      expect(_text(tester, 'od_buyer_price'), '₹160/bag → order value ₹80,000');
      expect(_text(tester, 'od_member_rate'), '₹75/bag → payout ₹37,500');
      expect(_text(tester, 'od_margin'), '₹42,500');
      expect(_text(tester, 'od_notes'), 'Pack in 10s');
      final saved = await container
          .read(kuralviRepositoryProvider)
          .getOrder('ORD-0108');
      expect(saved!.buyerName, 'Kovai Mart');
      expect(saved.allocations, hasLength(5), reason: 'allocation untouched');
    });
  });
}
