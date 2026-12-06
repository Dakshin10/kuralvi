import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/app/bootstrap.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/core/agent/tools.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/demo/demo_scenario_generator.dart';
import 'package:kuralvi_mobile/core/oplog/op_writer.dart';
import 'package:kuralvi_mobile/core/repositories/role_scoped_repository.dart';
import 'package:kuralvi_mobile/core/voice/tts/tts_engine.dart';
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

final class _FakeLedgerPayoutGateway implements LedgerPayoutGateway {
  bool forceMismatch = false;
  int verifyCalls = 0;
  int releaseCalls = 0;

  @override
  Future<OrderLedgerDto> getOrderLedger(String orderId) {
    throw UnimplementedError();
  }

  @override
  Future<PayoutBatchDto> getPayoutBatch(String batchId) {
    throw UnimplementedError();
  }

  @override
  Future<LedgerVerifyDto> verifyLedger(
    String ledgerId, {
    required String idempotencyKey,
  }) async {
    verifyCalls++;
    if (forceMismatch) {
      throw const ApiError(
        statusCode: 409,
        code: 'LEDGER_MISMATCH',
        message: 'Device ledger hash does not match server.',
        messageTa: 'சாதனமும் சேவையகமும் பொருந்தவில்லை.',
      );
    }
    return LedgerVerifyDto(
      ledgerId: ledgerId,
      orderId: 'ord_mullai_001',
      verified: true,
      status: 'verified',
      ruleVersion: 1,
      poolPaise: 3500000,
      totalGrossPaise: 3500000,
      totalNetPaise: 3500000,
      residualToFundPaise: 0,
      deviceResultHash: 'sha256:matched',
      serverResultHash: 'sha256:matched',
    );
  }

  @override
  Future<PayoutBatchDto> releasePayout(
    String ledgerId, {
    required String idempotencyKey,
  }) async {
    releaseCalls++;
    return PayoutBatchDto(
      batchId: 'bat_sim_$ledgerId',
      ledgerId: ledgerId,
      status: 'done',
      provider: 'SIMULATED_UPI',
      idempotencyKey: idempotencyKey,
      disclaimer: 'Simulated — no real money moved.',
      txns: const [
        PayoutTxnDto(
          id: 'txn_meena_1',
          memberId: 'mem_meena',
          amountPaise: 595000,
          status: 'done',
          providerRef: 'SIM_UPI_001',
          attempts: 1,
          lastError: null,
        ),
      ],
    );
  }
}

File _findDemoWorldFile() {
  final direct = File('../../shared/fixtures/demo_world.json');
  if (direct.existsSync()) return direct;
  return File('shared/fixtures/demo_world.json');
}

Future<KuralviDatabase> _seedDemoDb() async {
  final db = KuralviDatabase.forTesting(NativeDatabase.memory());
  final seedStart = DateTime.utc(2026, 12, 1, 8);
  final seedWriter = OpWriter(
    db: db,
    deviceId: 'dev_phase8_test',
    nowProvider: () => seedStart,
  );
  final gen = DemoScenarioGenerator(db: db, opWriter: seedWriter);
  await gen.seedFromFile(_findDemoWorldFile());
  await seedWriter.createPayoutRule(
    profileId: 'mem_kavitha',
    groupId: 'grp_mullai',
    orderId: 'ord_mullai_001',
    ruleVersion: 1,
    ruleJson:
        '{"rule_type":"piece_rate","rate_paise":7000,'
        '"materials_paise":0,"other_expenses_paise":0,'
        '"leader_stipend_paise":0,"group_fund_pct":0,'
        '"deductions_allowed":["advance","waste_damage"]}',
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
  group('Phase 8 — Ledger, Disputes, Quorum & Simulated Payout (M5)', () {
    test(
      'deductions require approval_id and disallowed categories are rejected',
      () async {
        final fixedNow = DateTime.utc(2026, 12, 10, 9);
        final db = await _seedDemoDb();
        addTearDown(db.close);
        final writer = OpWriter(
          db: db,
          deviceId: 'dev_phase8_test',
          nowProvider: () => fixedNow,
        );
        final tools = AgentToolExecutor(
          db: db,
          opWriter: writer,
          nowProvider: () => fixedNow,
        );
        const actor = ToolActor(
          profileId: 'mem_kavitha',
          groupId: 'grp_mullai',
          role: Role.leader,
          pinVerified: true,
        );

        // Disallowed deduction category fails
        final badCat = await tools.computeLedgerTool(
          actor: actor,
          input: const <String, Object?>{
            'order_id': 'ord_mullai_001',
            'deductions': <Map<String, Object?>>[
              {'category': 'arbitrary_fine', 'amount_paise': 1000},
            ],
          },
        );
        expect(badCat, isA<Err<ToolResult<LedgerToolOutput>>>());

        // Missing approval_id fails
        final missingApproval = await tools.computeLedgerTool(
          actor: actor,
          input: const <String, Object?>{
            'order_id': 'ord_mullai_001',
            'deductions': <Map<String, Object?>>[
              {'category': 'waste_damage', 'amount_paise': 1000},
            ],
          },
        );
        expect(missingApproval, isA<Err<ToolResult<LedgerToolOutput>>>());
      },
    );

    test(
      'pace anomaly helper flags >2x daily rate or > allocated units',
      () async {
        expect(
          AgentToolExecutor.isPaceAnomaly(
            entryUnits: 25,
            memberDailyRate: 10,
            allocatedUnits: 30,
            cumulativeUnits: 25,
          ),
          isTrue,
        );
        expect(
          AgentToolExecutor.isPaceAnomaly(
            entryUnits: 12,
            memberDailyRate: 10,
            allocatedUnits: 30,
            cumulativeUnits: 12,
          ),
          isFalse,
        );
      },
    );

    testWidgets(
      'M5 full loop: compute -> publish (2m demo window) -> M06/M07 -> '
      'M09 agree -> M08 dispute withdraws ack -> L08 reject note + accept '
      'recomputes single line -> verify mismatch & match -> L09 offline guard '
      '+ approver PIN + SIMULATED_UPI -> M06 spoken receipt',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        var clock = DateTime.utc(2026, 12, 10, 9);
        final db = await _seedDemoDb();
        addTearDown(db.close);

        final writer = OpWriter(
          db: db,
          deviceId: 'dev_phase8_test',
          nowProvider: () => clock,
        );
        // Add a pace-anomaly entry (>2x rate & > allocated) so L08 flags it
        await writer.appendProgressEntry(
          profileId: 'mem_meena',
          groupId: 'grp_mullai',
          orderId: 'ord_mullai_001',
          memberId: 'mem_meena',
          workDate: '2026-12-09',
          units: 45,
          channel: 'keypad',
          reportedByProfileId: 'mem_meena',
        );

        final ttsDriver = _RecordingTtsDriver();
        final gateway = _FakeLedgerPayoutGateway();
        var isOnline = false;

        // 1. Leader opens L08 -> Compute Ledger (PIN) -> Publish (PIN)
        final leaderContainer = ProviderContainer(
          overrides: [
            appDbProvider.overrideWith((ref) => db),
            nowProvider.overrideWith(
              (ref) =>
                  () => clock,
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
            onlineConnectivityProvider.overrideWith((ref) => isOnline),
            ledgerPayoutGatewayProvider.overrideWith((ref) => gateway),
          ],
        );
        addTearDown(leaderContainer.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: leaderContainer,
            child: const KuralviMobileApp(
              initialLocation: '/l/orders/ord_mullai_001/ledger',
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('l08_compute_btn')), findsOneWidget);
        await tester.tap(find.byKey(const Key('l08_compute_btn')));
        await tester.pumpAndSettle();
        await _enterPin1234(tester);

        expect(find.textContaining('Σ members = ₹'), findsOneWidget);
        expect(find.textContaining('✓'), findsAtLeastNWidgets(1));
        expect(
          find.textContaining('⚠ Pace anomaly (>2x rate or > capacity)'),
          findsAtLeastNWidgets(1),
        );

        await tester.tap(find.byKey(const Key('l08_publish_btn')));
        await tester.pumpAndSettle();
        await _enterPin1234(tester);

        final ledgerAfterPub = await db.getLedgerForOrder('ord_mullai_001');
        expect(ledgerAfterPub, isNotNull);
        expect(ledgerAfterPub!.status, equals('published'));
        final ledgerId = ledgerAfterPub.id;
        // Demo window is 2 minutes (120s = 120000ms)
        expect(
          ledgerAfterPub.disputeWindowEndsAt! - ledgerAfterPub.publishedAt!,
          equals(120000),
        );

        // 2. Member Meena opens M06 (auto-speaks) -> M07 -> M09 -> M08 Dispute
        ttsDriver.spoken.clear();
        final meenaContainer = ProviderContainer(
          overrides: [
            appDbProvider.overrideWith((ref) => db),
            nowProvider.overrideWith(
              (ref) =>
                  () => clock,
            ),
            activeProfileProvider.overrideWith(
              (ref) => const ActiveProfile(
                id: 'mem_meena',
                name: 'Meena',
                role: Role.member,
              ),
            ),
            localeProvider.overrideWith((ref) => const Locale('en')),
            ttsEngineProvider.overrideWith(
              (ref) => DeviceTtsEngine(driver: ttsDriver),
            ),
          ],
        );
        addTearDown(meenaContainer.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: UniqueKey(),
            container: meenaContainer,
            child: const KuralviMobileApp(initialLocation: '/m/earnings'),
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        // T-SEC-1: RoleScopedRepository returns only Meena's lines
        final scopedRepo = RoleScopedRepository(db: db);
        final meenaRes = await scopedRepo.getLedgerLines(
          const ActiveViewer(
            profileId: 'mem_meena',
            groupId: 'grp_mullai',
            role: Role.member,
          ),
          ledgerId,
        );
        final meenaOnly = (meenaRes as Ok<List<LedgerLineData>>).value;
        expect(meenaOnly.every((l) => l.memberId == 'mem_meena'), isTrue);
        // Never autoplay on open; tapping Listen reads summary aloud
        expect(ttsDriver.spoken, isEmpty);
        await tester.tap(find.byType(ReadAloudButton).first);
        await tester.pump();
        expect(ttsDriver.spoken, isNotEmpty);

        // Navigate M06 -> M07
        await tester.tap(find.byKey(const Key('m06_why_btn')));
        await tester.pumpAndSettle();
        expect(find.textContaining('Hear in simple words'), findsOneWidget);

        // Open M09 and agree (PIN)
        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: UniqueKey(),
            container: meenaContainer,
            child: KuralviMobileApp(
              initialLocation: '/m/earnings/$ledgerId/agree',
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('m09_agree_btn')));
        await tester.pumpAndSettle();
        await _enterPin1234(tester);

        final acksAfterAgree = await db.getApprovalsForLedger(ledgerId);
        expect(
          acksAfterAgree.any(
            (a) =>
                a.profileId == 'mem_meena' &&
                a.roleAtApproval == 'member_ack' &&
                (a.decision == 'ack' || a.decision == 'approved'),
          ),
          isTrue,
        );

        // Open M08 and raise dispute ("I made 125, not 120")
        // -> withdraws ack (T-Q-2)
        final meenaEarningId = meenaOnly
            .firstWhere((l) => l.kind == 'earning')
            .id;

        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: UniqueKey(),
            container: meenaContainer,
            child: KuralviMobileApp(
              initialLocation: '/m/earnings/$meenaEarningId/dispute',
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('m08_claim_field')),
          'I made 125, not 120',
        );
        await tester.enterText(find.byKey(const Key('m08_units_field')), '125');
        await tester.tap(find.byKey(const Key('m08_submit_btn')));
        await tester.pumpAndSettle();
        await _enterPin1234(tester);

        final acksAfterDispute = await db.getApprovalsForLedger(ledgerId);
        expect(
          acksAfterDispute.any(
            (a) =>
                a.profileId == 'mem_meena' &&
                a.roleAtApproval == 'member_ack' &&
                (a.decision == 'ack' || a.decision == 'approved'),
          ),
          isFalse,
        );

        // 3. Leader opens L08, accepts Meena's dispute -> only Meena changes
        final linesBeforeResolve = await db.getLedgerLinesForLedger(ledgerId);
        final jayaBefore = linesBeforeResolve
            .firstWhere((l) => l.memberId == 'mem_jaya' && l.kind == 'earning')
            .amountPaise;
        final meenaBefore = linesBeforeResolve
            .firstWhere((l) => l.memberId == 'mem_meena' && l.kind == 'earning')
            .amountPaise;

        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: UniqueKey(),
            container: leaderContainer,
            child: const KuralviMobileApp(
              initialLocation: '/l/orders/ord_mullai_001/ledger',
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        final disputes = await db.getDisputesForLedgerLines(
          linesBeforeResolve.map((l) => l.id).toList(),
        );
        final openDispute = disputes.first;
        final acceptBtn = find.byKey(
          ValueKey<String>('l08_accept_${openDispute.id}'),
        );
        await tester.ensureVisible(acceptBtn);
        await tester.pumpAndSettle();
        await tester.tap(acceptBtn);
        await tester.pumpAndSettle();
        await _enterPin1234(tester);

        final linesAfterResolve = await db.getLedgerLinesForLedger(ledgerId);
        final jayaAfter = linesAfterResolve
            .firstWhere((l) => l.memberId == 'mem_jaya' && l.kind == 'earning')
            .amountPaise;
        final meenaAfter = linesAfterResolve
            .firstWhere((l) => l.memberId == 'mem_meena' && l.kind == 'earning')
            .amountPaise;
        expect(jayaAfter, equals(jayaBefore));
        expect(meenaAfter, greaterThan(meenaBefore));

        // Verify with Server (online): mismatch first, then match
        final onlineVerifyContainer = ProviderContainer(
          overrides: [
            appDbProvider.overrideWith((ref) => db),
            nowProvider.overrideWith(
              (ref) =>
                  () => clock,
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
            onlineConnectivityProvider.overrideWith((ref) => true),
            ledgerPayoutGatewayProvider.overrideWith((ref) => gateway),
          ],
        );
        addTearDown(onlineVerifyContainer.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: UniqueKey(),
            container: onlineVerifyContainer,
            child: const KuralviMobileApp(
              initialLocation: '/l/orders/ord_mullai_001/ledger',
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        gateway.forceMismatch = true;
        await tester.tap(find.byKey(const Key('l08_verify_btn')));
        await tester.pumpAndSettle();
        expect(find.textContaining('LEDGER_MISMATCH'), findsOneWidget);

        gateway.forceMismatch = false;
        await tester.tap(find.byKey(const Key('l08_verify_btn')));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Phone = Server ✓'),
          findsAtLeastNWidgets(1),
        );

        // 4. Advance clock past 2-minute demo dispute window, record acks,
        //    and check L09 offline guard + Approver PIN + SIMULATED_UPI
        clock = clock.add(const Duration(minutes: 3));
        for (final mid in const [
          'mem_meena',
          'mem_jaya',
          'mem_anitha',
          'mem_lakshmi',
          'mem_revathi',
          'mem_priya',
          'mem_devi',
          'mem_kala',
        ]) {
          await writer.createApproval(
            profileId: mid,
            groupId: 'grp_mullai',
            ledgerId: ledgerId,
            roleAtApproval: 'member_ack',
            decision: 'ack',
            pinVerified: true,
          );
        }

        // Approver Mode (mem_selvi) approves via PIN (T-Q-1 distinct approver)
        final approverContainer = ProviderContainer(
          overrides: [
            appDbProvider.overrideWith((ref) => db),
            nowProvider.overrideWith(
              (ref) =>
                  () => clock,
            ),
            activeProfileProvider.overrideWith(
              (ref) => const ActiveProfile(
                id: 'mem_selvi',
                name: 'Selvi',
                role: Role.approver,
              ),
            ),
            localeProvider.overrideWith((ref) => const Locale('en')),
            ttsEngineProvider.overrideWith(
              (ref) => DeviceTtsEngine(driver: ttsDriver),
            ),
          ],
        );
        addTearDown(approverContainer.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: UniqueKey(),
            container: approverContainer,
            child: const KuralviMobileApp(
              initialLocation: '/l/orders/ord_mullai_001/payout',
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('l09_approver_approve_btn')));
        await tester.pumpAndSettle();
        await _enterPin1234(tester);

        // Leader opens L09 while offline -> "Connect to release"
        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: UniqueKey(),
            container: leaderContainer,
            child: const KuralviMobileApp(
              initialLocation: '/l/orders/ord_mullai_001/payout',
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Connect to release'),
          findsAtLeastNWidgets(1),
        );

        // Go online, leader approves + releases simulated UPI
        isOnline = true;
        final onlineLeaderContainer = ProviderContainer(
          overrides: [
            appDbProvider.overrideWith((ref) => db),
            nowProvider.overrideWith(
              (ref) =>
                  () => clock,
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
            onlineConnectivityProvider.overrideWith((ref) => isOnline),
            ledgerPayoutGatewayProvider.overrideWith((ref) => gateway),
          ],
        );
        addTearDown(onlineLeaderContainer.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: UniqueKey(),
            container: onlineLeaderContainer,
            child: const KuralviMobileApp(
              initialLocation: '/l/orders/ord_mullai_001/payout',
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('l09_leader_approve_btn')),
        );
        await tester.tap(find.byKey(const Key('l09_leader_approve_btn')));
        await tester.pumpAndSettle();
        await _enterPin1234(tester);

        await tester.ensureVisible(find.text('Release Payout (UPI)'));
        await tester.tap(find.text('Release Payout (UPI)'));
        await tester.pumpAndSettle();
        await _enterPin1234(tester);

        expect(gateway.releaseCalls, equals(1));
        expect(find.textContaining('UPI payout'), findsAtLeastNWidgets(1));

        // 5. Meena opens M06 and hears simulated UPI receipt via speakNumbers
        ttsDriver.spoken.clear();
        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: UniqueKey(),
            container: meenaContainer,
            child: const KuralviMobileApp(initialLocation: '/m/earnings'),
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        expect(find.textContaining('UPI (SIM_UPI_001)'), findsOneWidget);
        await tester.tap(find.byType(ReadAloudButton).first);
        await tester.pump();
        expect(ttsDriver.spoken.any((s) => s.contains('SIM_UPI_001')), isTrue);
      },
    );

    testWidgets('all Phase 8 screens render cleanly at 200% text scale', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final fixedNow = DateTime.utc(2026, 12, 10, 9);
      final db = await _seedDemoDb();
      addTearDown(db.close);

      final writer = OpWriter(
        db: db,
        deviceId: 'dev_phase8_scale',
        nowProvider: () => fixedNow,
      );
      final tools = AgentToolExecutor(
        db: db,
        opWriter: writer,
        nowProvider: () => fixedNow,
      );
      await tools.computeLedgerTool(
        actor: const ToolActor(
          profileId: 'mem_kavitha',
          groupId: 'grp_mullai',
          role: Role.leader,
          pinVerified: true,
        ),
        input: const <String, Object?>{'order_id': 'ord_mullai_001'},
      );
      final ledger = (await db.getLedgerForOrder('ord_mullai_001'))!;
      final line = (await db.getLedgerLinesForLedger(
        ledger.id,
      )).firstWhere((l) => l.memberId == 'mem_meena');

      for (final entry in <(String, Role, String)>[
        ('/l/orders/ord_mullai_001/ledger', Role.leader, 'mem_kavitha'),
        ('/l/orders/ord_mullai_001/payout', Role.leader, 'mem_kavitha'),
        ('/m/earnings', Role.member, 'mem_meena'),
        ('/m/earnings/${line.id}', Role.member, 'mem_meena'),
        ('/m/earnings/${line.id}/dispute', Role.member, 'mem_meena'),
        ('/m/earnings/${ledger.id}/agree', Role.member, 'mem_meena'),
      ]) {
        final container = ProviderContainer(
          overrides: [
            appDbProvider.overrideWith((ref) => db),
            nowProvider.overrideWith(
              (ref) =>
                  () => fixedNow,
            ),
            activeProfileProvider.overrideWith(
              (ref) =>
                  ActiveProfile(id: entry.$3, name: 'Test', role: entry.$2),
            ),
            localeProvider.overrideWith((ref) => const Locale('en')),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: UncontrolledProviderScope(
              container: container,
              child: KuralviMobileApp(initialLocation: entry.$1),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Failed on ${entry.$1}');
      }
    });
  });
}
