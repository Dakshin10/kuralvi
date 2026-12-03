import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/core/agent/case_memory.dart';
import 'package:kuralvi_mobile/core/agent/monitor.dart';
import 'package:kuralvi_mobile/core/agent/orchestrator.dart';
import 'package:kuralvi_mobile/core/agent/proposals.dart';
import 'package:kuralvi_mobile/core/agent/recovery.dart';
import 'package:kuralvi_mobile/core/agent/tools.dart';
import 'package:kuralvi_mobile/core/auth/argon2id.dart';
import 'package:kuralvi_mobile/core/auth/pin_auth_service.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/demo/simulation_service.dart';
import 'package:kuralvi_mobile/core/oplog/op_writer.dart';
import 'package:kuralvi_mobile/core/voice/nlu/grammar.dart';
import 'package:kuralvi_mobile/core/voice/nlu/nlu_router.dart';

final class _FakeOneOffScheduler implements MonitorWorkScheduler {
  int oneOffCount = 0;
  int periodicCount = 0;
  String? lastUniqueName;
  Duration? lastInitialDelay;

  @override
  Future<void> scheduleDaily0800OneOff({
    required String uniqueName,
    required Duration initialDelay,
  }) async {
    oneOffCount += 1;
    lastUniqueName = uniqueName;
    lastInitialDelay = initialDelay;
  }

  @override
  Future<void> cancelDailyMonitor({required String uniqueName}) async {}
}

File _findDemoWorldFile() {
  final direct = File('../../shared/fixtures/demo_world.json');
  if (direct.existsSync()) return direct;
  return File('shared/fixtures/demo_world.json');
}

void main() {
  group('Phase 6 Agent Orchestrator, Proposals, Tools & Monitor (M3)', () {
    late KuralviDatabase db;
    late OpWriter writer;
    late PinAuthService pinAuth;
    late ApprovalGate gate;
    late AgentToolExecutor tools;
    late CaseMemoryService memory;
    late _FakeOneOffScheduler scheduler;
    late OrderMonitor monitor;
    late DateTime now;

    setUp(() {
      now = DateTime.utc(2026, 12, 1, 7, 30);
      db = KuralviDatabase.forTesting(NativeDatabase.memory());
      writer = OpWriter(
        db: db,
        deviceId: 'dev_phase6_test',
        nowProvider: () => now,
      );
      pinAuth = PinAuthService(
        db: db,
        opWriter: writer,
        nowProvider: () => now,
        params: const Argon2Params(memoryKiB: 1024, iterations: 2),
      );
      gate = ApprovalGate(
        db: db,
        opWriter: writer,
        pinAuth: pinAuth,
        nowProvider: () => now,
      );
      tools = AgentToolExecutor(
        db: db,
        opWriter: writer,
        nowProvider: () => now,
      );
      memory = CaseMemoryService(db: db, nowProvider: () => now);
      scheduler = _FakeOneOffScheduler();
      monitor = OrderMonitor(
        db: db,
        tools: tools,
        gate: gate,
        scheduler: scheduler,
        nowProvider: () => now,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('Orchestrator FSM matches doc 07 §2 states & persists nothing before '
        'explicit confirmation', () async {
      final sim = DemoSimulationService(
        db: db,
        opWriter: writer,
        monitor: monitor,
        demoWorldFile: _findDemoWorldFile(),
        pinParams: const Argon2Params(memoryKiB: 1024, iterations: 2),
      );
      await sim.resetDemo();

      final fsm = OrchestratorFsm(
        nlu: NluRouter(grammar: const RulesNluGrammar()),
        tools: tools,
        memory: memory,
        monitor: monitor,
      );

      expect(fsm.state, OrchestratorState.idle);

      // Illegal skip Idle -> Executing must fail cleanly
      final illegal = fsm.transitionTo(OrchestratorState.executing);
      expect(illegal, isA<Err<OrchestratorState>>());

      // Hold critical slots in AwaitingConfirm with 0 writes
      expect(fsm.startListening(), isA<Ok<OrchestratorState>>());
      expect(fsm.state, OrchestratorState.listening);

      final understood = await fsm.submitUtterance(
        transcript: '500 பை ஆர்டர், 20 நாள், பைக்கு 100 ரூபாய்',
        actor: const ToolActor(
          profileId: 'mem_kavitha',
          groupId: 'grp_mullai',
          role: Role.leader,
          pinVerified: true,
        ),
      );
      expect(understood, isA<Ok<OrchestratorStepOutput>>());
      expect(fsm.state, OrchestratorState.awaitingConfirm);

      final ordersBeforeConfirm = await db.getOrdersForGroup('grp_mullai');
      expect(ordersBeforeConfirm.length, 1); // Only seeded order, NOT new draft

      // Cancel returns to Idle with zero writes
      expect(fsm.cancelPending(), isA<Ok<OrchestratorState>>());
      expect(fsm.state, OrchestratorState.idle);
      expect((await db.getOrdersForGroup('grp_mullai')).length, 1);

      // Missing slot routes through Clarifying before Planning/AwaitingConfirm
      fsm.startListening();
      final missingRes = await fsm.submitUtterance(
        transcript: '400 பை ஆர்டர் பைக்கு 95 ரூபாய்',
        actor: const ToolActor(
          profileId: 'mem_kavitha',
          groupId: 'grp_mullai',
          role: Role.leader,
          pinVerified: true,
        ),
      );
      expect(missingRes, isA<Ok<OrchestratorStepOutput>>());
      expect(fsm.state, OrchestratorState.clarifying);

      final clarified = await fsm.submitUtterance(
        transcript: '400 பை ஆர்டர் 20 நாள் பைக்கு 95 ரூபாய்',
        actor: const ToolActor(
          profileId: 'mem_kavitha',
          groupId: 'grp_mullai',
          role: Role.leader,
          pinVerified: true,
        ),
      );
      expect(clarified, isA<Ok<OrchestratorStepOutput>>());
      expect(fsm.state, OrchestratorState.awaitingConfirm);

      // Confirmation persists draft order cleanly and moves to Idle
      final execRes = await fsm.confirmPending();
      expect(execRes, isA<Ok<OrchestratorStepOutput>>());
      expect(fsm.state, OrchestratorState.idle);
      expect((await db.getOrdersForGroup('grp_mullai')).length, 2);
    });

    test('M3 offline E2E: order -> allocation -> progress -> monitor -> '
        'reassignment -> approve v2 + audit', () async {
      // Seed Mullai SHG members cleanly (without demo order)
      await writer.createGroup(
        id: 'grp_mullai',
        profileId: 'mem_kavitha',
        name: 'Mullai SHG',
        village: 'Thondamuthur',
        district: 'Coimbatore',
        state: 'Tamil Nadu',
        settingsJson:
            '{"fairness_cap_bps": 1500, "dispute_window_seconds": 120}',
      );
      final rates = <int>[
        40,
        40,
        40,
        40,
        40,
        35,
        35,
        35,
        35,
        35,
        25,
        25,
        25,
        25,
        25,
      ];
      final ids = <String>[
        'mem_kavitha',
        'mem_selvi',
        'mem_meena',
        'mem_revathi',
        'mem_jaya',
        'mem_06',
        'mem_07',
        'mem_08',
        'mem_09',
        'mem_10',
        'mem_11',
        'mem_12',
        'mem_13',
        'mem_14',
        'mem_15',
      ];
      final roles = <String>[
        'leader',
        'approver',
        'member',
        'member',
        'member',
        'member',
        'member',
        'member',
        'member',
        'member',
        'member',
        'member',
        'member',
        'member',
        'member',
      ];
      for (var i = 0; i < ids.length; i += 1) {
        await writer.createMember(
          id: ids[i],
          profileId: 'mem_kavitha',
          groupId: 'grp_mullai',
          displayName: ids[i],
          displayNameTa: ids[i],
          phoneE164: '+91900000${2000 + i}',
          role: roles[i],
          skillsJson: '["stitching"]',
          dailyRateUnits: rates[i],
          pinHash: Argon2id.hashPin(
            '1234',
            params: const Argon2Params(memoryKiB: 1024, iterations: 2),
          ),
        );
      }

      const leader = ToolActor(
        profileId: 'mem_kavitha',
        groupId: 'grp_mullai',
        role: Role.leader,
        pinVerified: true,
      );

      // 1. Draft order -> costing (T-COST-1) -> confirm
      final draftRes = await tools.createOrderDraft(
        actor: leader,
        input: const <String, Object?>{
          'product': 'Cloth Bag',
          'quantity': 500,
          'deadline': '2026-12-20',
          'price_paise': 5000000,
          'buyer': 'Coimbatore Co-op',
        },
      );
      final orderId =
          (draftRes as Ok<ToolResult<OrderDraftOutput>>).value.data.orderId;

      final feasRes = await tools.checkFeasibility(
        actor: leader,
        input: <String, Object?>{'order_id': orderId},
      );
      expect(
        (feasRes as Ok<ToolResult<FeasibilityOutput>>).value.data.feasible,
        isTrue,
      );

      final costRes = await tools.costOrderTool(
        actor: leader,
        input: <String, Object?>{
          'order_id': orderId,
          'bom': const <Map<String, Object?>>[
            {'item': 'Fabric', 'qty_per_unit': 1, 'unit_price_paise': 2400},
          ],
          // Overhead ₹3,000 + Rate ₹70 passed cleanly via costing params
        },
        otherFixedPaise: 300000,
        ratePaisePerUnit: 7000,
      );
      final costing =
          (costRes as Ok<ToolResult<CostingToolOutput>>).value.data.costing;
      expect(costing.unitCostPaise, 10000);
      expect(costing.status, CostingStatus.thin);
      expect(costing.suggestedPricePerUnitPaise, 11000);

      final confirmRes = await tools.confirmOrder(
        actor: leader,
        input: <String, Object?>{'order_id': orderId},
      );
      expect(confirmRes, isA<Ok<ToolResult<String>>>());

      // 2. Propose allocation: zero allocation_lines rows before approve
      final allocToolRes = await tools.proposeAllocationTool(
        actor: leader,
        input: <String, Object?>{'order_id': orderId},
      );
      final allocProposal =
          (allocToolRes as Ok<ToolResult<AllocationProposalPayload>>)
              .value
              .proposal!;
      expect(await db.getAllocationLinesForOrder(orderId), isEmpty);

      // PIN required for approval
      final blockedPin = await gate.approve(
        proposalId: allocProposal.id,
        approverProfileId: 'mem_kavitha',
        approverRole: Role.leader,
        pinVerified: false,
      );
      expect(
        (blockedPin as Err<ApprovalOutcome>).error.code,
        DomainErrorCode.notAuthorised,
      );

      final allocApproved = await gate.approve(
        proposalId: allocProposal.id,
        approverProfileId: 'mem_kavitha',
        approverRole: Role.leader,
        pinVerified: true,
      );
      expect(allocApproved, isA<Ok<ApprovalOutcome>>());
      final v1Lines = await db.getAllocationLinesForOrder(
        orderId,
        allocationVersion: 1,
      );
      expect(v1Lines.fold<int>(0, (s, l) => s + l.units), 500);

      // 3. Advance to Day 8 with Jaya behind -> alert & reassignment
      now = DateTime.utc(2026, 12, 8, 18);
      await tools.recordProgress(
        actor: const ToolActor(
          profileId: 'mem_jaya',
          groupId: 'grp_mullai',
          role: Role.member,
          pinVerified: true,
        ),
        input: <String, Object?>{
          'order_id': orderId,
          'member_id': 'mem_jaya',
          'units': 10,
          'date': '2026-12-08',
        },
      );
      await tools.recordProgress(
        actor: const ToolActor(
          profileId: 'mem_meena',
          groupId: 'grp_mullai',
          role: Role.member,
          pinVerified: true,
        ),
        input: <String, Object?>{
          'order_id': orderId,
          'member_id': 'mem_meena',
          'units': 24,
          'date': '2026-12-08',
        },
      );

      final monTick = await monitor.runOnAppOpen(groupId: 'grp_mullai');
      expect(scheduler.oneOffCount, greaterThanOrEqualTo(1));
      expect(scheduler.periodicCount, 0);
      expect(monTick.alertsCreated, greaterThanOrEqualTo(1));
      expect(monTick.inboxProposals, isNotEmpty);

      final reassignProp = monTick.inboxProposals.firstWhere(
        (p) => p.kind == ProposalKind.reassignment.name,
      );

      // Approve reassignment -> allocation v2 + audit trail
      final approveRe = await gate.approve(
        proposalId: reassignProp.id,
        approverProfileId: 'mem_kavitha',
        approverRole: Role.leader,
        pinVerified: true,
      );
      expect(approveRe, isA<Ok<ApprovalOutcome>>());

      final v2Lines = await db.getAllocationLinesForOrder(
        orderId,
        allocationVersion: 2,
      );
      expect(v2Lines.fold<int>(0, (s, l) => s + l.units), 500);

      final audits = await db.getAuditLogsForGroup('grp_mullai');
      expect(
        audits.any(
          (a) =>
              a.actorKind == 'agent' &&
              a.action == 'create_proposal' &&
              a.proposalId == reassignProp.id,
        ),
        isTrue,
      );
      expect(
        audits.any(
          (a) =>
              a.actorKind == 'human' &&
              a.actorProfileId == 'mem_kavitha' &&
              a.action == 'approve_proposal' &&
              a.proposalId == reassignProp.id,
        ),
        isTrue,
      );
      expect(
        audits.any(
          (a) =>
              a.actorKind == 'agent' &&
              a.action == 'write_allocation_line' &&
              a.proposalId == reassignProp.id,
        ),
        isTrue,
      );
    });

    test(
      'stale proposal superseded & regenerated; expired proposal blocked',
      () async {
        final sim = DemoSimulationService(
          db: db,
          opWriter: writer,
          monitor: monitor,
          demoWorldFile: _findDemoWorldFile(),
          pinParams: const Argon2Params(memoryKiB: 1024, iterations: 2),
        );
        final seeded = await sim.resetDemo();
        now = DateTime.utc(2026, 12, 8, 9);

        const leader = ToolActor(
          profileId: 'mem_kavitha',
          groupId: 'grp_mullai',
          role: Role.leader,
          pinVerified: true,
        );

        final propRes = await tools.proposeReassignmentTool(
          actor: leader,
          input: <String, Object?>{'order_id': seeded.orderId},
        );
        final firstProp =
            (propRes as Ok<ToolResult<ReassignmentProposalPayload>>)
                .value
                .proposal!;

        // Underlying data changes: Jaya reports 5 more units
        await tools.recordProgress(
          actor: const ToolActor(
            profileId: 'mem_jaya',
            groupId: 'grp_mullai',
            role: Role.member,
            pinVerified: true,
          ),
          input: <String, Object?>{
            'order_id': seeded.orderId,
            'member_id': 'mem_jaya',
            'units': 5,
            'date': '2026-12-08',
          },
        );

        // Approving stale proposal -> superseded + regenerated automatically!
        final staleAttempt = await gate.approve(
          proposalId: firstProp.id,
          approverProfileId: 'mem_kavitha',
          approverRole: Role.leader,
          pinVerified: true,
        );
        expect(staleAttempt, isA<Err<ApprovalOutcome>>());
        final err = (staleAttempt as Err<ApprovalOutcome>).error;
        expect(err.code, DomainErrorCode.staleVersion);
        final regenId = err.details['regenerated_proposal_id'] as String?;
        expect(regenId, isNotNull);

        final oldRow = await db.getProposalById(firstProp.id);
        expect(oldRow!.status, ProposalStatus.superseded.name);

        // Advance clock > 12 h past expiry -> regenerated proposal expires
        now = now.add(const Duration(hours: 13));
        final expiredAttempt = await gate.approve(
          proposalId: regenId!,
          approverProfileId: 'mem_kavitha',
          approverRole: Role.leader,
          pinVerified: true,
        );
        expect(expiredAttempt, isA<Err<ApprovalOutcome>>());
        final expiredRow = await db.getProposalById(regenId);
        expect(expiredRow!.status, ProposalStatus.expired.name);
      },
    );

    test(
      'security guards, T-FC-1, T-RE-1..3, case memory <=200 & recovery',
      () async {
        // 1. Cloud manifest never contains money or server-only tools
        final cloudManifest = AgentToolExecutor.cloudToolSchemaManifest();
        final cloudNames = cloudManifest.map((t) => t['name']).toSet();
        expect(cloudNames, isNot(contains('cost_order')));
        expect(cloudNames, isNot(contains('compute_ledger')));
        expect(cloudNames, isNot(contains('publish_ledger')));
        expect(cloudNames, isNot(contains('open_dispute')));
        expect(cloudNames, isNot(contains('resolve_dispute')));
        expect(cloudNames, isNot(contains('record_approval')));
        expect(cloudNames, isNot(contains('request_release')));

        const llmLeader = ToolActor(
          profileId: 'mem_kavitha',
          groupId: 'grp_mullai',
          role: Role.leader,
          pinVerified: true,
          fromLlm: true,
        );
        final llmMoneyErr = await tools.computeLedgerTool(
          actor: llmLeader,
          input: const <String, Object?>{'order_id': 'ord_demo'},
        );
        expect(
          (llmMoneyErr as Err<ToolResult<LedgerToolOutput>>).error.code,
          DomainErrorCode.notAuthorised,
        );

        final releaseErr = await tools.requestRelease(
          actor: const ToolActor(
            profileId: 'mem_kavitha',
            groupId: 'grp_mullai',
            role: Role.leader,
            pinVerified: true,
          ),
          input: const <String, Object?>{'ledger_id': 'led_01'},
        );
        expect(
          (releaseErr as Err<ToolResult<void>>).error.code,
          DomainErrorCode.notAuthorised,
        );

        // 2. T-FC-1 & T-RE-1..3 through tool layer
        await writer.createGroup(
          id: 'grp_fc',
          profileId: 'mem_l',
          name: 'Test SHG',
          village: 'V',
          district: 'D',
          state: 'TN',
          settingsJson: '{}',
        );
        await writer.createMember(
          id: 'mem_l',
          profileId: 'mem_l',
          groupId: 'grp_fc',
          displayName: 'L',
          displayNameTa: 'L',
          phoneE164: '+919111111111',
          role: 'leader',
          skillsJson: '[]',
          dailyRateUnits: 2,
          pinHash: 'x',
        );
        await writer.createMember(
          id: 'mem_b',
          profileId: 'mem_l',
          groupId: 'grp_fc',
          displayName: 'Behind',
          displayNameTa: 'Behind',
          phoneE164: '+919111111112',
          role: 'member',
          skillsJson: '[]',
          dailyRateUnits: 2,
          pinHash: 'x',
        );
        final orderId = await writer.createOrder(
          profileId: 'mem_l',
          groupId: 'grp_fc',
          productName: 'Bag',
          productNameTa: 'பை',
          quantity: 20,
          orderValuePaise: 200000,
          deadline: '2026-12-10',
          status: OrderStatus.inProgress.name,
          intakeChannel: 'voice',
        );
        await writer.writeAllocationLine(
          profileId: 'mem_l',
          groupId: 'grp_fc',
          orderId: orderId,
          memberId: 'mem_l',
          units: 10,
          reasonTa: 'L',
          reasonEn: 'L',
          allocationVersion: 1,
        );
        await writer.writeAllocationLine(
          profileId: 'mem_l',
          groupId: 'grp_fc',
          orderId: orderId,
          memberId: 'mem_b',
          units: 10,
          reasonTa: 'B',
          reasonEn: 'B',
          allocationVersion: 1,
        );
        // Two days elapsed with 0 progress on mem_b -> T-FC-1 noReportFlag
        now = DateTime.utc(2026, 12, 4, 10);
        final monRes = await tools.monitorOrder(
          actor: const ToolActor(
            profileId: 'mem_l',
            groupId: 'grp_fc',
            role: Role.leader,
            pinVerified: true,
          ),
          input: <String, Object?>{'order_id': orderId},
        );
        final monData = (monRes as Ok<ToolResult<MonitorOutput>>).value.data;
        final memB = monData.forecast.members.firstWhere(
          (m) => m.memberId == 'mem_b',
        );
        expect(memB.noReportFlag, isTrue);
        expect(memB.etaDays, isNull);

        // Check T-RE-3 buyer extension hint when donor spare is short
        final reRes = await tools.proposeReassignmentTool(
          actor: const ToolActor(
            profileId: 'mem_l',
            groupId: 'grp_fc',
            role: Role.leader,
            pinVerified: true,
          ),
          input: <String, Object?>{'order_id': orderId},
        );
        final reData =
            (reRes as Ok<ToolResult<ReassignmentProposalPayload>>).value.data;
        expect(reData.reassignment.suggestBuyerExtension, isTrue);

        // 3. Case memory cap <= 200 turns with deterministic summaries
        for (var t = 1; t <= 205; t += 1) {
          await memory.appendTurn(
            groupId: 'grp_fc',
            orderId: orderId,
            role: 'user',
            content: <String, Object?>{'turn': t, 'units': 1},
          );
        }
        final storedTurns = await db.getCaseMemoriesForOrder(orderId);
        expect(storedTurns.length, lessThanOrEqualTo(200));
        expect(storedTurns.first.role, 'summary');

        // 4. Recovery matrix covers every DomainErrorCode in doc 03 §10
        for (final code in DomainErrorCode.values) {
          final rec = AgentRecovery.fromDomainError(
            DomainError(code: code, message: 'test'),
          );
          expect(rec.messageTa, isNotEmpty);
          expect(rec.messageEn, isNotEmpty);
          expect(rec.spokenTa, isNotEmpty);
        }
      },
    );
  });
}
