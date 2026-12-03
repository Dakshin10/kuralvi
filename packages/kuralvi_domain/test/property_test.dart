import 'dart:io';

import 'package:glados/glados.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';

class _AllocCase {
  const _AllocCase(this.members, this.quantity, this.fairnessCapBps);
  final List<MemberCapacity> members;
  final int quantity;
  final int fairnessCapBps;
}

extension _CustomGenerators on Any {
  Generator<_AllocCase> get allocCase => combine3(
        listWithLengthInRange<List<int>>(
          1,
          30,
          combine2<int, int, List<int>>(
            intInRange(1, 100),
            intInRange(0, 200),
            (int cap, int rec) => [cap, rec],
          ),
        ),
        intInRange(1, 1000),
        choose<int>([1500, 2500, 5000, 10000]),
        (List<List<int>> rawMembers, int rawQty, int fairnessCapBps) {
          final members = <MemberCapacity>[];
          var totalCap = 0;
          for (var i = 0; i < rawMembers.length; i++) {
            final cap = rawMembers[i][0];
            final recent = rawMembers[i][1];
            totalCap += cap;
            final id = 'm_${i.toString().padLeft(2, '0')}';
            members.add(
              MemberCapacity(
                memberId: id,
                name: 'Member $i',
                dailyRateUnits: cap ~/ 20 < 1 ? 1 : cap ~/ 20,
                availableDays: 20,
                capacityUnits: cap,
                recentUnits: recent,
              ),
            );
          }
          final quantity = (rawQty % (totalCap + 20)) + 1;
          return _AllocCase(members, quantity, fairnessCapBps);
        },
      );
}

void main() {
  Glados<_AllocCase>(
    any.allocCase,
    ExploreConfig(numRuns: 1000),
  ).test('allocation invariants over 1,000 random groups', (c) {
    final res1 = proposeAllocation(
      members: c.members,
      quantity: c.quantity,
      fairnessCapBps: c.fairnessCapBps,
    );
    final res2 = proposeAllocation(
      members: c.members,
      quantity: c.quantity,
      fairnessCapBps: c.fairnessCapBps,
    );

    final capById = {for (final m in c.members) m.memberId: m.capacityUnits};
    final maxFair = (c.fairnessCapBps * c.quantity) ~/ 10000;
    final feasibleCap = c.members.fold<int>(
      0,
      (sum, m) => sum + (m.capacityUnits < maxFair ? m.capacityUnits : maxFair),
    );

    if (feasibleCap < c.quantity) {
      expect(res1, isA<Err<AllocationProposal>>());
      expect(res2, isA<Err<AllocationProposal>>());
      final err1 = (res1 as Err<AllocationProposal>).error;
      final err2 = (res2 as Err<AllocationProposal>).error;
      expect(err1.code, equals(DomainErrorCode.infeasible));
      expect(err1.details['shortfall'], equals(c.quantity - feasibleCap));
      expect(err2.code, equals(err1.code));
      expect(err2.details['shortfall'], equals(err1.details['shortfall']));
    } else {
      expect(res1, isA<Ok<AllocationProposal>>());
      expect(res2, isA<Ok<AllocationProposal>>());
      final prop1 = (res1 as Ok<AllocationProposal>).value;
      final prop2 = (res2 as Ok<AllocationProposal>).value;
      expect(prop1.totalAllocated, equals(c.quantity));
      expect(prop2.totalAllocated, equals(prop1.totalAllocated));
      expect(prop2.lines.length, equals(prop1.lines.length));
      final sumLines = prop1.lines.fold<int>(0, (s, l) => s + l.units);
      expect(sumLines, equals(c.quantity));
      for (var i = 0; i < prop1.lines.length; i++) {
        final l = prop1.lines[i];
        expect(l.memberId, equals(prop2.lines[i].memberId));
        expect(l.units, equals(prop2.lines[i].units));
        expect(l.units <= capById[l.memberId]!, isTrue);
        expect(l.units <= maxFair, isTrue);
      }
    }
  });

  Glados3<List<int>, int, int>(
    any.listWithLengthInRange<int>(1, 20, any.intInRange(0, 50)),
    any.intInRange(100, 20000),
    any.intInRange(0, 50000),
    ExploreConfig(numRuns: 300),
  ).test('ledger sum(lines) == pool exactly', (unitsList, rate, extraPool) {
    final totalGross = unitsList.fold<int>(0, (s, u) => s + u * rate);
    final poolTarget = totalGross + extraPool;
    const materials = 10000;
    const other = 5000;
    final orderValue = poolTarget + materials + other;
    final members = <LedgerMemberInput>[];
    for (var i = 0; i < unitsList.length; i++) {
      members.add(
        LedgerMemberInput(
          memberId: 'm_${i.toString().padLeft(2, '0')}',
          name: 'Member $i',
          acceptedUnits: unitsList[i],
          allocatedUnits: unitsList[i],
        ),
      );
    }
    final res = computeLedger(
      orderValuePaise: orderValue,
      materialsPaise: materials,
      otherExpensesPaise: other,
      leaderStipendPaise: 0,
      rule: PayoutRule(
        ruleType: 'piece_rate',
        ruleVersion: 1,
        ratePaise: rate,
      ),
      members: members,
    );
    expect(res, isA<Ok<LedgerResult>>());
    final val = (res as Ok<LedgerResult>).value;
    expect(val.poolPaise, equals(poolTarget));
    final lineSum = val.lines.fold<int>(0, (s, l) => s + l.amountPaise);
    expect(lineSum, equals(val.poolPaise));
  });

  test('no double type or float division in kuralvi_domain/lib', () {
    final libDir = Directory('lib').existsSync()
        ? Directory('lib')
        : Directory('packages/kuralvi_domain/lib');
    final files = libDir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final code = lines[i].split('//').first;
        expect(
          RegExp(r'\bdouble\b').hasMatch(code),
          isFalse,
          reason: '${file.path}:${i + 1} uses double',
        );
        expect(
          code.contains(' / '),
          isFalse,
          reason: '${file.path}:${i + 1} uses floating-point division /',
        );
      }
    }
  });
}
