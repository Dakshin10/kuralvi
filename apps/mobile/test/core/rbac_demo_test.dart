import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/demo/demo_scenario_generator.dart';
import 'package:kuralvi_mobile/core/oplog/op_writer.dart';
import 'package:kuralvi_mobile/core/repositories/role_scoped_repository.dart';

File _locateDemoWorld() {
  final candidates = [
    File('../../shared/fixtures/demo_world.json'),
    File('shared/fixtures/demo_world.json'),
  ];
  for (final f in candidates) {
    if (f.existsSync()) return f;
  }
  throw StateError('demo_world.json not found');
}

void main() {
  group('Role-scoped repositories (T-SEC-1 device side)', () {
    late KuralviDatabase db;
    late OpWriter writer;
    late RoleScopedRepository repo;
    late String groupId;
    late String orderId;
    late String ledgerId;

    setUp(() async {
      db = KuralviDatabase.forTesting(NativeDatabase.memory());
      writer = OpWriter(db: db, deviceId: 'dev_rbac_01');
      repo = RoleScopedRepository(db: db);

      groupId = await writer.createGroup(
        profileId: 'mem_kavitha',
        name: 'Mullai SHG',
        village: 'Thondamuthur',
        district: 'Coimbatore',
        state: 'Tamil Nadu',
        settingsJson: '{}',
      );
      orderId = await writer.createOrder(
        profileId: 'mem_kavitha',
        groupId: groupId,
        productName: 'Cloth Bag',
        productNameTa: 'துணிப் பை',
        quantity: 80,
        orderValuePaise: 800000,
        ratePaisePerUnit: 7000,
        deadline: '2026-12-20',
        status: OrderStatus.inProgress.name,
        intakeChannel: 'voice',
      );

      await writer.writeAllocationLine(
        profileId: 'mem_kavitha',
        groupId: groupId,
        orderId: orderId,
        memberId: 'mem_meena',
        units: 40,
        reasonTa: 'மீனா',
        reasonEn: 'Meena',
        allocationVersion: 1,
      );
      await writer.writeAllocationLine(
        profileId: 'mem_kavitha',
        groupId: groupId,
        orderId: orderId,
        memberId: 'mem_revathi',
        units: 40,
        reasonTa: 'ரேவதி',
        reasonEn: 'Revathi',
        allocationVersion: 1,
      );

      await writer.appendProgressEntry(
        profileId: 'mem_meena',
        groupId: groupId,
        orderId: orderId,
        memberId: 'mem_meena',
        workDate: '2026-12-08',
        units: 20,
        channel: 'voice',
        reportedByProfileId: 'mem_meena',
      );
      await writer.appendProgressEntry(
        profileId: 'mem_revathi',
        groupId: groupId,
        orderId: orderId,
        memberId: 'mem_revathi',
        workDate: '2026-12-08',
        units: 25,
        channel: 'voice',
        reportedByProfileId: 'mem_revathi',
      );

      ledgerId = await writer.createLedger(
        profileId: 'mem_kavitha',
        groupId: groupId,
        orderId: orderId,
        ruleVersion: 1,
        poolPaise: 560000,
        totalGrossPaise: 560000,
        totalNetPaise: 560000,
        residualToFundPaise: 0,
        inputHash: 'in_h',
        deviceResultHash: 'dev_h',
        status: 'published',
      );
      await writer.appendLedgerLine(
        profileId: 'mem_kavitha',
        groupId: groupId,
        ledgerId: ledgerId,
        memberId: 'mem_meena',
        kind: 'earning',
        units: 40,
        ratePaise: 7000,
        amountPaise: 280000,
        explanationTa: 'மீனா',
        explanationEn: 'Meena',
      );
      await writer.appendLedgerLine(
        profileId: 'mem_kavitha',
        groupId: groupId,
        ledgerId: ledgerId,
        memberId: 'mem_revathi',
        kind: 'earning',
        units: 40,
        ratePaise: 7000,
        amountPaise: 280000,
        explanationTa: 'ரேவதி',
        explanationEn: 'Revathi',
      );
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'member reads only her own lines and is denied another member',
      () async {
        final meena = ActiveViewer(
          profileId: 'mem_meena',
          groupId: groupId,
          role: Role.member,
        );

        final allocs = await repo.getAllocationLines(meena, orderId);
        expect(
          (allocs as Ok<List<AllocationLineData>>).value.length,
          equals(1),
        );
        expect(allocs.value.first.memberId, equals('mem_meena'));

        final prog = await repo.getProgressEntries(meena, orderId);
        expect((prog as Ok<List<ProgressEntryData>>).value.length, equals(1));
        expect(prog.value.first.memberId, equals('mem_meena'));

        final ledger = await repo.getLedgerLines(meena, ledgerId);
        expect((ledger as Ok<List<LedgerLineData>>).value.length, equals(1));
        expect(ledger.value.first.memberId, equals('mem_meena'));

        // Explicit cross-member query is rejected
        final forbidden = await repo.getLedgerLines(
          meena,
          ledgerId,
          targetMemberId: 'mem_revathi',
        );
        expect(forbidden, isA<Err<List<LedgerLineData>>>());
        expect(
          (forbidden as Err<List<LedgerLineData>>).error.code,
          equals(DomainErrorCode.notAuthorised),
        );
      },
    );

    test(
      'leader and approver see all lines; operator cannot read ledger',
      () async {
        final leader = ActiveViewer(
          profileId: 'mem_kavitha',
          groupId: groupId,
          role: Role.leader,
        );
        final approver = ActiveViewer(
          profileId: 'mem_selvi',
          groupId: groupId,
          role: Role.approver,
        );
        final op = ActiveViewer(
          profileId: 'op_cafe',
          groupId: groupId,
          role: Role.operator,
        );

        expect(
          ((await repo.getLedgerLines(leader, ledgerId))
                  as Ok<List<LedgerLineData>>)
              .value
              .length,
          equals(2),
        );
        expect(
          ((await repo.getLedgerLines(approver, ledgerId))
                  as Ok<List<LedgerLineData>>)
              .value
              .length,
          equals(2),
        );

        final opLedger = await repo.getLedgerLines(op, ledgerId);
        expect(opLedger, isA<Err<List<LedgerLineData>>>());
        expect(
          (opLedger as Err<List<LedgerLineData>>).error.code,
          equals(DomainErrorCode.notAuthorised),
        );
      },
    );
  });

  group('Demo scenario generator (reads demo_world.json)', () {
    test(
      'day 8 ~68% progress, Jaya >= 3 days late, reassignment valid',
      () async {
        final db = KuralviDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final writer = OpWriter(db: db, deviceId: 'dev_demo_seed');
        final generator = DemoScenarioGenerator(db: db, opWriter: writer);

        final summary = await generator.seedFromFile(_locateDemoWorld());

        expect(summary.totalAllocated, equals(500));
        expect(summary.memberCount, equals(15));
        expect(summary.disputeWindowSeconds, equals(120));

        // Group progress on day 8 must be ~68% (340/500 = 68%)
        expect(summary.day8CompletedTotal, equals(340));
        expect(summary.day8ProgressPct, inInclusiveRange(65, 71));

        // Jaya forecast at least 3 days late
        expect(summary.jayaForecast.atRisk, isTrue);
        expect(summary.jayaForecast.daysLate, isNotNull);
        expect(summary.jayaForecast.daysLate, greaterThanOrEqualTo(3));

        // Reassignment moves units only within donors' spare capacity,
        // sum == 500
        expect(summary.reassignment.movedTotal, greaterThan(0));
        expect(summary.totalAllocatedAfterReassignment, equals(500));
        for (final move in summary.reassignment.moves) {
          expect(move.fromMemberId, equals('mem_jaya'));
          expect(
            move.units,
            lessThanOrEqualTo(summary.donorSpareCapacity[move.toMemberId]!),
          );
        }
      },
    );
  });
}
