import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/app/bootstrap.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/core/voice/tts/tts_engine.dart';
import 'package:kuralvi_mobile/data/models/models.dart' as m;
import 'package:kuralvi_mobile/data/repositories/repositories.dart';
import 'package:kuralvi_mobile/features/leader/l03_understood_order_screen.dart';
import 'package:kuralvi_mobile/features/leader/l06_order_detail_screen.dart';
import 'package:kuralvi_mobile/features/leader/l12_orders_list_screen.dart';

final class _SilentTtsDriver implements TtsDriver {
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
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> stop() async {}
}

const _transcript = 'Namakku 500 jute bags order, 20 days, 70 rupees a bag';

ProviderContainer _container(
  DateTime now,
  _SilentTtsDriver tts, {
  Set<String> lowConfidence = const <String>{},
}) {
  final repo = MockKuralviRepository(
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
      localeProvider.overrideWith((ref) => const Locale('en')),
      kuralviRepositoryProvider.overrideWithValue(repo),
      ttsEngineProvider.overrideWithValue(DeviceTtsEngine(driver: tts)),
      draftIntakeProvider.overrideWith(
        (ref) => OrderIntakeDraft(
          product: 'Jute Bags (Handicraft)',
          quantity: 500,
          deadlineDays: 20,
          memberRatePaisePerUnit: 7000,
          buyerPricePaisePerUnit: 15000,
          transcript: _transcript,
          lowConfidenceFields: lowConfidence,
        ),
      ),
    ],
  );
}

Future<void> _pumpL03(WidgetTester tester, ProviderContainer container) async {
  await tester.binding.setSurfaceSize(const Size(360, 1500));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const KuralviMobileApp(initialLocation: '/l/intake/confirm'),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  final now = DateTime.utc(2026, 12, 6, 10);

  group('parseL03VoiceReply', () {
    test('maps yes cues to confirm and no cues to edit', () {
      expect(parseL03VoiceReply('ஆமா'), L03VoiceReplyAction.confirm);
      expect(parseL03VoiceReply('Yes'), L03VoiceReplyAction.confirm);
      expect(parseL03VoiceReply('இல்ல'), L03VoiceReplyAction.edit);
      expect(parseL03VoiceReply('no'), L03VoiceReplyAction.edit);
      expect(parseL03VoiceReply('maybe later'), L03VoiceReplyAction.unknown);
      expect(parseL03VoiceReply(''), L03VoiceReplyAction.unknown);
    });
  });

  group('L03UnderstoodOrderScreen', () {
    testWidgets('renders transcript, field rows, total and question', (
      tester,
    ) async {
      final container = _container(
        now,
        _SilentTtsDriver(),
        lowConfidence: {'quantity'},
      );
      addTearDown(container.dispose);
      await _pumpL03(tester, container);

      expect(find.byType(L03UnderstoodOrderScreen), findsOneWidget);
      expect(find.text('SHG Assistant'), findsOneWidget);
      expect(find.textContaining(_transcript), findsOneWidget);
      expect(find.text('I understood your order:'), findsOneWidget);
      expect(find.text('Jute Bags (Handicraft)'), findsOneWidget);
      expect(find.text('500 bags'), findsOneWidget);
      expect(find.text('20 days (26 Dec 2026)'), findsOneWidget);
      expect(find.text('₹70'), findsOneWidget);
      expect(find.text('Total payout ₹35,000'), findsOneWidget);
      expect(find.text('Optional — tap to add'), findsOneWidget);
      expect(find.byKey(const Key('l03_check_quantity')), findsOneWidget);
      expect(find.byKey(const Key('l03_check_product')), findsNothing);
      expect(
        find.textContaining('suggest work for 15 members'),
        findsOneWidget,
      );
      expect(find.text('Yes, create and assign'), findsOneWidget);
      expect(find.text('Edit details'), findsOneWidget);
      expect(find.text('Save as draft'), findsOneWidget);
      expect(find.byKey(const Key('l03_voice_reply_btn')), findsOneWidget);
    });

    testWidgets('auto-reads the summary aloud once on open', (tester) async {
      final tts = _SilentTtsDriver();
      final container = _container(now, tts);
      addTearDown(container.dispose);
      await _pumpL03(tester, container);

      expect(tts.spoken, hasLength(1));
      expect(tts.spoken.single, contains('500'));
      expect(tts.spoken.single, contains('₹35,000'));
    });

    testWidgets('inline edit updates field, total and clears Please check', (
      tester,
    ) async {
      final container = _container(
        now,
        _SilentTtsDriver(),
        lowConfidence: {'quantity'},
      );
      addTearDown(container.dispose);
      await _pumpL03(tester, container);

      await _tapKey(tester, 'l03_edit_quantity');
      await tester.enterText(
        find.byKey(const Key('l03_inline_field_quantity')),
        '400',
      );
      await _tapKey(tester, 'l03_inline_save_quantity');

      expect(find.text('400 bags'), findsOneWidget);
      expect(find.text('Total payout ₹28,000'), findsOneWidget);
      expect(find.byKey(const Key('l03_check_quantity')), findsNothing);
      expect(container.read(draftIntakeProvider).quantity, 400);
    });

    testWidgets('Edit details form edits every field', (tester) async {
      final container = _container(now, _SilentTtsDriver());
      addTearDown(container.dispose);
      await _pumpL03(tester, container);

      await _tapKey(tester, 'l03_edit_details_btn');
      await tester.enterText(find.byKey(const Key('l03_form_product')), 'Tote');
      await tester.enterText(find.byKey(const Key('l03_form_quantity')), '100');
      await tester.enterText(find.byKey(const Key('l03_form_deadline')), '5');
      await tester.enterText(find.byKey(const Key('l03_form_rate')), '80');
      await tester.enterText(
        find.byKey(const Key('l03_form_buyer')),
        'Green Earth',
      );
      await _tapKey(tester, 'l03_form_save_btn');

      final draft = container.read(draftIntakeProvider);
      expect(draft.product, 'Tote');
      expect(draft.quantity, 100);
      expect(draft.deadlineDays, 5);
      expect(draft.memberRatePaisePerUnit, 8000);
      expect(draft.buyerName, 'Green Earth');
      expect(find.text('Total payout ₹8,000'), findsOneWidget);
    });

    testWidgets(
      'confirm creates ORD-0110, keeps suggestion unsaved on Allocation tab, '
      'and Save allocation persists it',
      (tester) async {
        final container = _container(now, _SilentTtsDriver());
        addTearDown(container.dispose);
        await _pumpL03(tester, container);

        await _tapKey(tester, 'l03_confirm_btn');

        expect(find.byType(L06OrderDetailScreen), findsOneWidget);
        expect(find.byKey(const Key('od_status_pill')), findsOneWidget);
        expect(find.text('Suggested'), findsOneWidget);

        final repo = container.read(kuralviRepositoryProvider);
        final created = await repo.getOrder('ORD-0110');
        expect(created, isNotNull);
        expect(created!.status, m.KuralviOrderStatus.active);
        expect(created.allocations, isEmpty, reason: 'suggestion not saved');

        final active = await repo.getOrders(
          status: m.KuralviOrderStatus.active,
        );
        expect(active.map((o) => o.id), contains('ORD-0110'));

        final suggested = container.read(suggestedAllocationsByOrderProvider);
        final suggestedTotal = suggested['ORD-0110']!.fold<int>(
          0,
          (s, a) => s + a.assigned,
        );
        expect(suggestedTotal, inInclusiveRange(1, 500));

        await _tapKey(tester, 'od_approve_btn');
        final saved = await repo.getOrder('ORD-0110');
        expect(saved!.allocations, isNotEmpty);
        expect(find.text('Suggested'), findsNothing);
        expect(find.text('Active'), findsOneWidget);
        expect(find.byKey(const Key('od_notify_btn')), findsOneWidget);
      },
    );

    testWidgets('Save as draft stores a draft and opens Orders > Drafts', (
      tester,
    ) async {
      final container = _container(now, _SilentTtsDriver());
      addTearDown(container.dispose);
      await _pumpL03(tester, container);

      await _tapKey(tester, 'l03_save_draft_btn');

      expect(find.byType(L12OrdersListScreen), findsOneWidget);
      expect(find.byKey(const Key('l12_order_ORD-0110')), findsOneWidget);
      final repo = container.read(kuralviRepositoryProvider);
      final drafts = await repo.getOrders(status: m.KuralviOrderStatus.draft);
      expect(drafts.map((o) => o.id), contains('ORD-0110'));
    });
  });
}
