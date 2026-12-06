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
          role: Role.member,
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
    'Voice mode parses Tamil speech, reads back, saves 60 -> 80, '
    'and updates history',
    (tester) async {
      final db = KuralviDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = MockKuralviRepository(nowProvider: () => fixedNow);
      final container = _makeContainer(fixedNow: fixedNow, db: db, repo: repo);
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

      expect(find.text('For: Jute Bags · 60 / 120 done'), findsOneWidget);
      expect(find.byType(VoiceOrb), findsOneWidget);
      expect(find.text('Voice'), findsOneWidget);
      expect(find.text('Type'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('m04_voice_transcript_field')),
        'இன்னைக்கு 20 பை முடிச்சேன்',
      );
      await tester.tap(find.byKey(const Key('m04_voice_mic_btn')));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView).first, const Offset(0, -350));
      await tester.pumpAndSettle();

      expect(find.text('You said:'), findsOneWidget);
      expect(find.text('20 bags today'), findsOneWidget);
      expect(find.text('60 → 80 / 120'), findsOneWidget);
      expect(
        container.read(lastSpokenTextProvider),
        '20 bags. Total 80. Shall I save?',
      );

      final saveBtn = find.byKey(const Key('m04_save_btn'));
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView).first, const Offset(0, 600));
      await tester.pumpAndSettle();
      expect(find.text('For: Jute Bags · 80 / 120 done'), findsOneWidget);
      await tester.drag(find.byType(ListView).first, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text('+20 bags'), findsOneWidget);

      final updatedOrder = await repo.getOrder('ORD-0108');
      final meenaAlloc = updatedOrder!.allocations.firstWhere(
        (a) => a.memberId == 'mem_meena',
      );
      expect(meenaAlloc.completed, 80);
    },
  );

  testWidgets(
    'Type mode stepper (+1 / long-press +5) and validation against remaining units',
    (tester) async {
      final db = KuralviDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = MockKuralviRepository(nowProvider: () => fixedNow);
      final container = _makeContainer(fixedNow: fixedNow, db: db, repo: repo);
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

      await tester.tap(find.text('Type'));
      await tester.pumpAndSettle();

      expect(find.text('20'), findsOneWidget);
      await tester.tap(find.byKey(const Key('m04_stepper_plus')));
      await tester.pump();
      expect(find.text('21'), findsOneWidget);

      await tester.longPress(find.byKey(const Key('m04_stepper_minus')));
      await tester.pump();
      expect(find.text('16'), findsOneWidget);

      // Push above remaining (60) -> gentle validation message
      for (var i = 0; i < 9; i++) {
        await tester.longPress(find.byKey(const Key('m04_stepper_plus')));
        await tester.pump();
      }
      expect(find.text('61'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('m04_type_save_btn')));
      await tester.tap(find.byKey(const Key('m04_type_save_btn')));
      await tester.pumpAndSettle();

      expect(
        find.text('You only have 60 bags left. Please enter 60 or less.'),
        findsOneWidget,
      );

      // Step back to 60 and save
      await tester.tap(find.byKey(const Key('m04_stepper_minus')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('m04_type_save_btn')));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView).first, const Offset(0, 600));
      await tester.pumpAndSettle();
      expect(find.text('For: Jute Bags · 120 / 120 done'), findsOneWidget);
    },
  );

  testWidgets('EmptyState appears when member has no active assignments', (
    tester,
  ) async {
    final db = KuralviDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = MockKuralviRepository(nowProvider: () => fixedNow);
    final container = _makeContainer(
      fixedNow: fixedNow,
      db: db,
      repo: repo,
      profileId: 'mem_chitra',
      profileName: 'Chitra L',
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

    expect(
      find.text('No work yet. Your leader will send it here.'),
      findsOneWidget,
    );
  });
}
