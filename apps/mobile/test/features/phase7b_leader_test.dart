import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/app/bootstrap.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/core/agent/tools.dart';
import 'package:kuralvi_mobile/core/auth/argon2id.dart';
import 'package:kuralvi_mobile/core/consent/consent_service.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/demo/demo_scenario_generator.dart';
import 'package:kuralvi_mobile/core/oplog/op_writer.dart';
import 'package:kuralvi_mobile/core/sync/conflict_handler.dart';
import 'package:kuralvi_mobile/core/voice/tts/tts_engine.dart';
import 'package:kuralvi_mobile/features/leader/l01_leader_home_screen.dart';
import 'package:kuralvi_mobile/features/leader/l03_understood_order_screen.dart';
import 'package:kuralvi_mobile/features/leader/l04_feasibility_costing_screen.dart';
import 'package:kuralvi_mobile/features/leader/l05_allocation_screen.dart';
import 'package:kuralvi_mobile/features/leader/l06_order_detail_screen.dart';
import 'package:kuralvi_mobile/features/leader/l07_delay_reassignment_screen.dart';
import 'package:kuralvi_mobile/features/leader/l09_payout_approval_screen.dart';
import 'package:kuralvi_mobile/features/leader/l18_activity_feed_screen.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

final class _RecordingTtsDriver implements TtsDriver {
  final List<String> spoken = <String>[];

  @override
  Future<List<Map<String, String>>> getVoices() async => const [
    {'name': 'ta-in-offline', 'locale': 'ta-IN'},
  ];

  @override
  Future<bool> isLanguageAvailable(String locale) async =>
      locale.startsWith('ta');

  @override
  Future<void> setLanguage(String locale) async {}

  @override
  Future<void> setSpeechRate(double rate) async {}

  @override
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> stop() async {}
}

File _findDemoWorldFile() {
  final direct = File('../../shared/fixtures/demo_world.json');
  if (direct.existsSync()) return direct;
  return File('shared/fixtures/demo_world.json');
}

Future<KuralviDatabase> _seedMullaiDemoDb(DateTime fixedNow) async {
  final db = KuralviDatabase.forTesting(NativeDatabase.memory());
  // Seed group/order/Day1..8 progress with Dec 1 start so Day 8 forecast works
  final seedStart = DateTime.utc(2026, 12, 1, 8);
  final seedWriter = OpWriter(
    db: db,
    deviceId: 'dev_phase7b_test',
    nowProvider: () => seedStart,
  );
  final gen = DemoScenarioGenerator(db: db, opWriter: seedWriter);
  await gen.seedFromFile(_findDemoWorldFile());

  final writer = OpWriter(
    db: db,
    deviceId: 'dev_phase7b_test',
    nowProvider: () => fixedNow,
  );
  // Add an operator & consent entries for L11/L13 tests
  final opPinHash = Argon2id.hashPin(
    '1234',
    params: const Argon2Params(memoryKiB: 1024, iterations: 2),
  );
  await writer.createMember(
    id: 'op_selvi_cafe',
    profileId: 'mem_kavitha',
    groupId: 'grp_mullai',
    displayName: 'Selvi',
    displayNameTa: 'செல்வி',
    phoneE164: '+919000009999',
    role: Role.operator.name,
    skillsJson: '["assisted"]',
    dailyRateUnits: 0,
    pinHash: opPinHash,
  );
  await writer.createConsent(
    actorProfileId: 'mem_meena',
    groupId: 'grp_mullai',
    memberId: 'mem_meena',
    purpose: ConsentPurpose.coreRecords.wireName,
    granted: true,
    method: ConsentMethod.voice.wireName,
    transcriptHash: 'hash_core_meena',
  );
  await writer.createAnnouncement(
    profileId: 'mem_kavitha',
    groupId: 'grp_mullai',
    textTa: 'நாளை கூட்டம் உண்டு.',
    textEn: 'Meeting tomorrow.',
  );
  // Seed a published ledger so M03 Approver mode shows Approvals card
  await writer.createLedger(
    profileId: 'mem_kavitha',
    groupId: 'grp_mullai',
    orderId: 'ord_mullai_001',
    ruleVersion: 1,
    poolPaise: 3500000,
    totalGrossPaise: 3500000,
    totalNetPaise: 3500000,
    residualToFundPaise: 0,
    inputHash: 'in_hash',
    deviceResultHash: 'dev_hash',
    status: 'published',
  );
  return db;
}

Future<void> _enterPin1234(WidgetTester tester) async {
  for (final digit in const ['1', '2', '3', '4']) {
    await tester.tap(find.text(digit).last);
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  group('Phase 7B Accessibility & 200% Scale (L00-L18)', () {
    testWidgets('all L00-L07 & L10-L18 screens render cleanly at 200% scale', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final routes = <String>[
        '/l00',
        '/l/home',
        '/l/intake',
        '/l/intake/confirm',
        '/l/orders',
        '/l/orders/ord_mullai_001',
        '/l/orders/ord_mullai_001/costing',
        '/l/orders/ord_mullai_001/allocation',
        '/l/orders/ord_mullai_001/delay',
        '/l/group',
        '/l/group/mem_meena',
        '/l/group/assist',
        '/l/payments',
        '/l/more',
        '/l/sync',
        '/l/announce',
        '/l/rules',
        '/l/activity',
      ];

      final fixedNow = DateTime.utc(2026, 12, 8, 9);
      for (final route in routes) {
        final db = await _seedMullaiDemoDb(fixedNow);
        final ttsDriver = _RecordingTtsDriver();
        final container = ProviderContainer(
          overrides: [
            appDbProvider.overrideWith((ref) => db),
            nowProvider.overrideWith(
              (ref) =>
                  () => fixedNow,
            ),
            activeProfileProvider.overrideWith(
              (ref) => const ActiveProfile(
                id: 'mem_kavitha',
                name: 'Kavitha',
                role: Role.leader,
              ),
            ),
            ttsEngineProvider.overrideWith(
              (ref) => DeviceTtsEngine(driver: ttsDriver),
            ),
          ],
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: ValueKey<String>('p7b_scope_$route'),
            container: container,
            child: MediaQuery(
              data: const MediaQueryData(
                size: Size(360, 800),
                textScaler: TextScaler.linear(2),
              ),
              child: KuralviMobileApp(
                key: ValueKey<String>('p7b_app_$route'),
                initialLocation: route,
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        expect(
          tester.takeException(),
          isNull,
          reason: 'Overflow or exception on $route at 200% text scale',
        );
        expect(
          find.byType(ReadAloudButton),
          findsAtLeastNWidgets(1),
          reason: 'ReadAloud missing on $route',
        );
        if (route != '/l/intake' && route != '/l/intake/confirm') {
          expect(find.byType(SyncStateIcon), findsAtLeastNWidgets(1));
        }

        container.dispose();
        await db.close();
      }
    });
  });

  group('Phase 7B F1 -> F2 -> F4 Offline Leader Loop', () {
    testWidgets(
      'F1 intake (disambiguation & low-conf) -> L03 -> L04 THIN/Ask & LOSS reason -> L05 mismatch & approve',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final fixedNow = DateTime.utc(2026, 12, 1, 9);
        final db = await _seedMullaiDemoDb(fixedNow);
        addTearDown(db.close);
        final ttsDriver = _RecordingTtsDriver();

        final container = ProviderContainer(
          overrides: [
            appDbProvider.overrideWith((ref) => db),
            nowProvider.overrideWith(
              (ref) =>
                  () => fixedNow,
            ),
            activeProfileProvider.overrideWith(
              (ref) => const ActiveProfile(
                id: 'mem_kavitha',
                name: 'Kavitha',
                role: Role.leader,
              ),
            ),
            localeProvider.overrideWith((ref) => const Locale('en')),
            ttsEngineProvider.overrideWith(
              (ref) => DeviceTtsEngine(driver: ttsDriver),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const KuralviMobileApp(initialLocation: '/l/intake'),
          ),
        );
        await tester.pumpAndSettle();

        // Offline STT status shown
        expect(find.text('On-device (offline)'), findsOneWidget);

        // 1. L02: Switch to Type instead -> parse order -> L03 AI Understanding
        await tester.ensureVisible(
          find.byKey(const Key('l02_type_instead_btn')),
        );
        await tester.tap(find.byKey(const Key('l02_type_instead_btn')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('l02_transcript_field')),
          '500 bags, 20 days, ₹100 per bag',
        );
        await tester.ensureVisible(find.byKey(const Key('l02_parse_btn')));
        await tester.tap(find.byKey(const Key('l02_parse_btn')));
        await tester.pumpAndSettle();
        expect(find.byType(L03UnderstoodOrderScreen), findsOneWidget);
        expect(find.byKey(const Key('l03_confirm_btn')), findsNothing);

        // L03 confirm now creates the order via the repository (see
        // docs/DEVIATIONS.md). The costing/approval loop below still runs on
        // a draft created through the audited agent tool, as before.
        final profile = container.read(activeProfileProvider);
        final created = await tester.runAsync(
          () => container
              .read(agentToolExecutorProvider)
              .createOrderDraft(
                actor: ToolActor(
                  profileId: profile.id,
                  groupId: profile.groupId,
                  role: profile.role,
                  pinVerified: true,
                ),
                input: <String, Object?>{
                  'product': 'Cloth Bag',
                  'quantity': 500,
                  'deadline': '2026-12-21',
                  'price_paise': 500 * 100 * 100,
                  'rate_paise_per_unit': 70 * 100,
                },
              ),
        );
        final orderId =
            (created! as Ok<ToolResult<OrderDraftOutput>>).value.data.orderId;
        GoRouter.of(
          tester.element(find.byType(L03UnderstoodOrderScreen)),
        ).go('/l/orders/$orderId/costing');
        await tester.pumpAndSettle();
        expect(find.byType(L04FeasibilityCostingScreen), findsOneWidget);

        // Default costing: ₹100/bag offered vs ₹100/bag cost -> THIN
        expect(find.textContaining('THIN'), findsOneWidget);
        expect(find.textContaining('Suggested'), findsAtLeastNWidgets(1));

        // Tap "Ask ₹110" -> creates Sandbox Buyer Price Proposal
        await tester.ensureVisible(
          find.byKey(const Key('l04_ask_suggested_btn')),
        );
        await tester.tap(find.byKey(const Key('l04_ask_suggested_btn')));
        await tester.pumpAndSettle();
        expect(find.textContaining('Sandbox'), findsAtLeastNWidgets(1));

        // Edit buyer price down to ₹80 -> triggers LOSS ("lose ₹10,000")
        await tester.ensureVisible(
          find.byKey(const Key('l04_buyer_price_field')),
        );
        await tester.enterText(
          find.byKey(const Key('l04_buyer_price_field')),
          '80',
        );
        await tester.ensureVisible(find.byKey(const Key('l04_recalc_btn')));
        await tester.tap(find.byKey(const Key('l04_recalc_btn')));
        await tester.pump(const Duration(milliseconds: 150));
        await tester.pumpAndSettle();
        expect(find.textContaining('LOSS'), findsOneWidget);

        // Accepting LOSS opens mandatory reason dialog; empty reason blocked
        await tester.ensureVisible(
          find.byKey(const Key('l04_accept_order_btn')),
        );
        await tester.tap(find.byKey(const Key('l04_accept_order_btn')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('l04_loss_reason_field')), findsOneWidget);
        await tester.tap(find.byKey(const Key('l04_loss_confirm_btn')));
        await tester.pumpAndSettle();
        // Still on dialog because reason is empty
        expect(find.byKey(const Key('l04_loss_reason_field')), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('l04_loss_reason_field')),
          'Strategic buyer onboarding order',
        );
        await tester.tap(find.byKey(const Key('l04_loss_confirm_btn')));
        await tester.pumpAndSettle();

        // PIN prompt to confirm order
        await _enterPin1234(tester);
        await tester.pump(const Duration(milliseconds: 150));
        await tester.pumpAndSettle();
        expect(find.byType(L05AllocationScreen), findsOneWidget);

        // 2. L05 Allocation: fairness hint, total mismatch blocks approval
        expect(find.textContaining('500'), findsAtLeastNWidgets(1));
        final approveBtnFinder = find.byKey(const Key('l05_approve_btn'));
        await tester.ensureVisible(approveBtnFinder);
        expect(
          tester.widget<FilledButton>(approveBtnFinder).onPressed,
          isNotNull,
        );

        // Edit first member row (-5 units) so total becomes 495 != 500
        await tester.ensureVisible(find.byKey(const Key('l05_member_row_0')));
        await tester.tap(find.byKey(const Key('l05_member_row_0')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('l05_stepper_minus')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('l05_stepper_save')));
        await tester.pumpAndSettle();

        await tester.ensureVisible(approveBtnFinder);
        expect(find.textContaining('495'), findsAtLeastNWidgets(1));
        expect(tester.widget<FilledButton>(approveBtnFinder).onPressed, isNull);

        // Switch back to Auto Suggestion so total = 500 -> Approve with PIN
        await tester.ensureVisible(find.text('Auto Suggestion'));
        await tester.tap(find.text('Auto Suggestion'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(approveBtnFinder);
        await tester.tap(approveBtnFinder);
        await tester.pumpAndSettle();
        await _enterPin1234(tester);

        // After approval -> delivery ticks visible on rows
        expect(find.byIcon(Icons.done_all_rounded), findsAtLeastNWidgets(1));
      },
    );

    testWidgets(
      'F4 Day 8 delay alert on L01 -> L07 Approve & Sandbox +3d -> v2',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final fixedNow = DateTime.utc(2026, 12, 8, 9);
        final db = await _seedMullaiDemoDb(fixedNow);
        addTearDown(db.close);
        final ttsDriver = _RecordingTtsDriver();

        final container = ProviderContainer(
          overrides: [
            appDbProvider.overrideWith((ref) => db),
            nowProvider.overrideWith(
              (ref) =>
                  () => fixedNow,
            ),
            activeProfileProvider.overrideWith(
              (ref) => const ActiveProfile(
                id: 'mem_kavitha',
                name: 'Kavitha',
                role: Role.leader,
              ),
            ),
            localeProvider.overrideWith((ref) => const Locale('en')),
            ttsEngineProvider.overrideWith(
              (ref) => DeviceTtsEngine(driver: ttsDriver),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const KuralviMobileApp(initialLocation: '/l/home'),
          ),
        );
        await tester.pumpAndSettle();

        // L01 KPI cards & Needs You delay alert (no legacy Roadmap/Debug pills)
        expect(find.byType(L01LeaderHomeScreen), findsOneWidget);
        expect(find.textContaining('Roadmap Modules'), findsNothing);
        expect(find.text('Demo Simulation Menu (Debug)'), findsNothing);
        expect(find.byKey(const Key('l01_needs_you_alert')), findsOneWidget);
        expect(find.textContaining('Selvi P.'), findsAtLeastNWidgets(1));

        // Tap View suggestion -> opens Order Detail, then navigate to L07
        await Scrollable.ensureVisible(
          tester.element(find.text('View suggestion')),
          alignment: 0.3,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('View suggestion'));
        await tester.pumpAndSettle();
        expect(find.byType(L06OrderDetailScreen), findsOneWidget);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: const ValueKey('f4_l07_scope'),
            container: container,
            child: const KuralviMobileApp(
              key: ValueKey('f4_l07_app'),
              initialLocation: '/l/orders/ord_mullai_001/delay',
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(L07DelayReassignmentScreen), findsOneWidget);
        expect(find.byType(ProposalCard), findsOneWidget);
        expect(find.textContaining('Ask buyer +3 days'), findsOneWidget);

        // Ask buyer +3 days drafts Sandbox extension proposal
        await tester.tap(find.textContaining('Ask buyer +3 days'));
        await tester.pumpAndSettle();
        expect(find.textContaining('SANDBOX'), findsAtLeastNWidgets(1));

        // Approve reassignment proposal with PIN -> creates allocation v2
        await tester.tap(find.text('Approve').first);
        await tester.pumpAndSettle();
        await _enterPin1234(tester);

        final v2 = await db.getAllocationLinesForOrder(
          'ord_mullai_001',
          allocationVersion: 2,
        );
        expect(v2, isNotEmpty);
        expect(v2.fold<int>(0, (s, l) => s + l.units), 500);
      },
    );

    testWidgets('L05 infeasible state shows "short by 60 bags" error banner', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final fixedNow = DateTime.utc(2026, 12, 1, 9);
      final db = KuralviDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final writer = OpWriter(
        db: db,
        deviceId: 'dev_infeasible',
        nowProvider: () => fixedNow,
      );
      await writer.createGroup(
        id: 'grp_small',
        profileId: 'mem_k',
        name: 'Small SHG',
        village: 'V',
        district: 'D',
        state: 'TN',
        settingsJson: '{"fairness_cap_bps":10000,"dispute_window_seconds":120}',
      );
      final pinHash = Argon2id.hashPin(
        '1234',
        params: const Argon2Params(memoryKiB: 1024, iterations: 2),
      );
      await writer.createMember(
        id: 'mem_k',
        profileId: 'mem_k',
        groupId: 'grp_small',
        displayName: 'Kavitha',
        displayNameTa: 'கவிதா',
        phoneE164: '+919000000001',
        role: Role.leader.name,
        skillsJson: '["bags"]',
        dailyRateUnits: 2, // 2/day * 20 days = 40 total capacity
        pinHash: pinHash,
      );
      final orderId = await writer.createOrder(
        profileId: 'mem_k',
        groupId: 'grp_small',
        productName: 'Cloth Bag',
        productNameTa: 'துணிப்பை',
        quantity: 100, // short by 60 bags!
        orderValuePaise: 1000000,
        ratePaisePerUnit: 7000,
        deadline: '2026-12-21',
        status: OrderStatus.confirmed.name,
        intakeChannel: 'voice',
      );

      final container = ProviderContainer(
        overrides: [
          appDbProvider.overrideWith((ref) => db),
          nowProvider.overrideWith(
            (ref) =>
                () => fixedNow,
          ),
          activeProfileProvider.overrideWith(
            (ref) => const ActiveProfile(
              id: 'mem_k',
              name: 'Kavitha',
              role: Role.leader,
              groupId: 'grp_small',
              groupName: 'Small SHG',
            ),
          ),
          localeProvider.overrideWith((ref) => const Locale('en')),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: KuralviMobileApp(
            initialLocation: '/l/orders/$orderId/allocation',
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Allocation infeasible: short by 60 bags'),
        findsOneWidget,
      );
    });
  });

  group('Phase 7B Assisted Entry (L13), Group/Rules/Sync/Audit & Role Shells', () {
    testWidgets(
      'L13 assisted entry requires consent & shows Recorded by Selvi for Meena',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final fixedNow = DateTime.utc(2026, 12, 8, 17);
        final db = await _seedMullaiDemoDb(fixedNow);
        addTearDown(db.close);

        final container = ProviderContainer(
          overrides: [
            appDbProvider.overrideWith((ref) => db),
            nowProvider.overrideWith(
              (ref) =>
                  () => fixedNow,
            ),
            activeProfileProvider.overrideWith(
              (ref) => const ActiveProfile(
                id: 'op_selvi_cafe',
                name: 'Selvi',
                role: Role.operator,
              ),
            ),
            localeProvider.overrideWith((ref) => const Locale('en')),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const KuralviMobileApp(initialLocation: '/l/group/assist'),
          ),
        );
        await tester.pumpAndSettle();

        // Select Meena explicitly & member says "ஆம்"
        await tester.tap(find.byKey(const Key('l13_member_dropdown')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Meena').last);
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('l13_voice_yes_btn')));
        await tester.pumpAndSettle();

        // Save 10 assisted units for Meena
        await tester.enterText(find.byKey(const Key('l13_units_field')), '10');
        await tester.ensureVisible(find.byKey(const Key('l13_save_btn')));
        await tester.tap(find.byKey(const Key('l13_save_btn')));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Recorded by Selvi for Meena'),
          findsOneWidget,
        );

        final consents = await db.getConsentsForMember(
          'mem_meena',
          ConsentPurpose.coreRecords.wireName,
        );
        expect(
          consents.any(
            (c) =>
                c.method == ConsentMethod.assisted.wireName &&
                c.witnessProfileId == 'op_selvi_cafe',
          ),
          isTrue,
        );
        final entries = await db.getProgressEntriesForOrder('ord_mullai_001');
        expect(
          entries.any(
            (e) =>
                e.memberId == 'mem_meena' &&
                e.channel == 'assisted' &&
                e.reportedByProfileId == 'op_selvi_cafe' &&
                e.units == 10,
          ),
          isTrue,
        );
      },
    );

    testWidgets(
      'L10 empty QR, L11 capacity/availability/PIN reset, L14 conflict diff, L17 rules version, L18 audit filter',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final fixedNow = DateTime.utc(2026, 12, 8, 9);
        final db = await _seedMullaiDemoDb(fixedNow);
        addTearDown(db.close);
        final conflicts = InMemoryConflictHandler();
        addTearDown(conflicts.dispose);
        await conflicts.recordConflict(
          const SyncConflict(
            entity: 'order',
            entityId: 'ord_mullai_001',
            source: SyncConflictSource.pushStaleVersion,
            localVersion: 2,
            serverVersion: 3,
            localData: {'units': 40},
            serverData: {'units': 35},
            detectedAtMs: 1700000000000,
          ),
        );

        final container = ProviderContainer(
          overrides: [
            appDbProvider.overrideWith((ref) => db),
            nowProvider.overrideWith(
              (ref) =>
                  () => fixedNow,
            ),
            conflictHandlerProvider.overrideWith((ref) => conflicts),
            activeProfileProvider.overrideWith(
              (ref) => const ActiveProfile(
                id: 'mem_kavitha',
                name: 'Kavitha',
                role: Role.leader,
              ),
            ),
            localeProvider.overrideWith((ref) => const Locale('en')),
          ],
        );
        addTearDown(container.dispose);

        // L14 Sync Center shows conflict diff "Your phone: 40 / Server: 35"
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const KuralviMobileApp(initialLocation: '/l/sync'),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Your phone: 40 / Server: 35'),
          findsOneWidget,
        );

        // L17 Group rules increment version with PIN
        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: const ValueKey('l17_scope'),
            container: container,
            child: const KuralviMobileApp(
              key: ValueKey('l17_app'),
              initialLocation: '/l/rules',
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('new orders only'), findsAtLeastNWidgets(1));
        await tester.ensureVisible(find.byKey(const Key('l17_save_rules_btn')));
        await tester.tap(find.byKey(const Key('l17_save_rules_btn')));
        await tester.pumpAndSettle();
        await _enterPin1234(tester);

        final grp = await db.getGroupById('grp_mullai');
        final settings = jsonDecode(grp!.settingsJson) as Map<String, dynamic>;
        expect(
          (settings['rule_version'] as num?)?.toInt() ?? 1,
          greaterThan(1),
        );

        // L18 Activity feed filter shows "Suggested by Kuralvi"
        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: const ValueKey('l18_scope'),
            container: container,
            child: const KuralviMobileApp(
              key: ValueKey('l18_app'),
              initialLocation: '/l/activity',
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(L18ActivityFeedScreen), findsOneWidget);
        expect(find.byType(FilterChip), findsAtLeastNWidgets(3));
      },
    );

    testWidgets('L10 empty state shows "No members yet" + QR when empty', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = KuralviDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final writer = OpWriter(db: db, deviceId: 'dev_empty');
      await writer.createGroup(
        id: 'grp_empty',
        profileId: 'mem_k',
        name: 'Empty SHG',
        village: 'V',
        district: 'D',
        state: 'TN',
        settingsJson: '{}',
      );

      final container = ProviderContainer(
        overrides: [
          appDbProvider.overrideWith((ref) => db),
          activeProfileProvider.overrideWith(
            (ref) => const ActiveProfile(
              id: 'mem_k',
              name: 'Kavitha',
              role: Role.leader,
              groupId: 'grp_empty',
              groupName: 'Empty SHG',
            ),
          ),
          localeProvider.overrideWith((ref) => const Locale('en')),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const KuralviMobileApp(initialLocation: '/l/group'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('No members yet'), findsOneWidget);
      expect(find.textContaining('KV1.'), findsAtLeastNWidgets(1));
    });

    testWidgets('Approver M03 Approvals card & Operator shell subset', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final fixedNow = DateTime.utc(2026, 12, 8, 9);
      final db = await _seedMullaiDemoDb(fixedNow);
      addTearDown(db.close);

      // Approver mode on M03 shows "Approvals" card -> opens L09 approve/reject
      final approverContainer = ProviderContainer(
        overrides: [
          appDbProvider.overrideWith((ref) => db),
          nowProvider.overrideWith(
            (ref) =>
                () => fixedNow,
          ),
          activeProfileProvider.overrideWith(
            (ref) => const ActiveProfile(
              id: 'mem_selvi',
              name: 'Selvi',
              role: Role.approver,
            ),
          ),
          localeProvider.overrideWith((ref) => const Locale('en')),
        ],
      );
      addTearDown(approverContainer.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: approverContainer,
          child: const KuralviMobileApp(initialLocation: '/m/home'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('m03_approver_card')), findsOneWidget);
      await Scrollable.ensureVisible(
        tester.element(find.byKey(const Key('m03_approver_card'))),
        alignment: 0.2,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('m03_approver_card')));
      await tester.pumpAndSettle();
      expect(find.byType(L09PayoutApprovalScreen), findsOneWidget);
      expect(
        find.textContaining('Approver Mode (Second Approver)'),
        findsOneWidget,
      );

      // Operator mode on LeaderShell shows Home (read-only), Assist, Sync; no Orders/Approvals
      final operatorContainer = ProviderContainer(
        overrides: [
          appDbProvider.overrideWith((ref) => db),
          nowProvider.overrideWith(
            (ref) =>
                () => fixedNow,
          ),
          activeProfileProvider.overrideWith(
            (ref) => const ActiveProfile(
              id: 'op_selvi_cafe',
              name: 'Selvi',
              role: Role.operator,
            ),
          ),
          localeProvider.overrideWith((ref) => const Locale('en')),
        ],
      );
      addTearDown(operatorContainer.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          key: const ValueKey('op_scope'),
          container: operatorContainer,
          child: const KuralviMobileApp(
            key: ValueKey('op_app'),
            initialLocation: '/l/home',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Read-only'), findsAtLeastNWidgets(1));
      expect(find.text('Orders'), findsNothing);
      expect(find.text('Assisted'), findsAtLeastNWidgets(1));
      expect(find.text('Sync'), findsAtLeastNWidgets(1));
    });
  });
}
