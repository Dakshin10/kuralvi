import 'package:kuralvi_domain/src/money.dart';

final class MemberCapacity {
  const MemberCapacity({
    required this.memberId,
    required this.name,
    required this.dailyRateUnits,
    required this.availableDays,
    required this.capacityUnits,
    this.recentUnits = 0,
    this.optedIn = true,
  });

  final String memberId;
  final String name;
  final int dailyRateUnits;
  final int availableDays;
  final int capacityUnits;
  final int recentUnits;
  final bool optedIn;
}

final class AllocationLine {
  const AllocationLine({
    required this.memberId,
    required this.units,
    required this.reasonEn,
  });

  final String memberId;
  final int units;
  final String reasonEn;
}

final class AllocationProposal {
  const AllocationProposal({
    required this.lines,
    required this.totalAllocated,
  });

  final List<AllocationLine> lines;
  final int totalAllocated;
}

bool checkCapacityFeasible({
  required List<MemberCapacity> members,
  required int quantity,
  int safetyPct = 110,
}) {
  if (quantity <= 0) return false;
  var totalCapacity = 0;
  for (final m in members) {
    if (m.optedIn && m.capacityUnits > 0) {
      totalCapacity += m.capacityUnits;
    }
  }
  return totalCapacity * 100 >= quantity * safetyPct;
}

Result<AllocationProposal> proposeAllocation({
  required List<MemberCapacity> members,
  required int quantity,
  int fairnessCapBps = 1500,
}) {
  if (quantity < 0 || fairnessCapBps <= 0 || fairnessCapBps > 10000) {
    return const Err(
      DomainError(
        code: DomainErrorCode.validation,
        message: 'Invalid allocation quantity or fairness cap.',
      ),
    );
  }

  if (quantity == 0) {
    return Ok(
      AllocationProposal(
        lines: [
          for (final m in members)
            AllocationLine(
              memberId: m.memberId,
              units: 0,
              reasonEn:
                  '${m.name}: ${m.dailyRateUnits}/day x ${m.availableDays} days = ${m.capacityUnits}; given 0',
            ),
        ],
        totalAllocated: 0,
      ),
    );
  }

  final eligible = [
    for (final m in members)
      if (m.optedIn && m.capacityUnits > 0) m,
  ];
  final totalCapacity =
      eligible.fold<int>(0, (sum, m) => sum + m.capacityUnits);
  if (totalCapacity == 0) {
    return Err(
      DomainError(
        code: DomainErrorCode.infeasible,
        message: 'No eligible member capacity available.',
        details: {'shortfall': quantity},
      ),
    );
  }

  final maxFair = (fairnessCapBps * quantity) ~/ 10000;
  final caps = <String, int>{
    for (final m in eligible)
      m.memberId: m.capacityUnits < maxFair ? m.capacityUnits : maxFair,
  };
  final feasibleTotal = caps.values.fold<int>(0, (a, b) => a + b);
  if (feasibleTotal < quantity) {
    return Err(
      DomainError(
        code: DomainErrorCode.infeasible,
        message: 'Total capped capacity is below order quantity.',
        details: {'shortfall': quantity - feasibleTotal},
      ),
    );
  }

  final units = <String, int>{};
  var assigned = 0;
  for (final m in eligible) {
    final rawFloor = (quantity * m.capacityUnits) ~/ totalCapacity;
    final cap = caps[m.memberId]!;
    final base = rawFloor < cap ? rawFloor : cap;
    units[m.memberId] = base;
    assigned += base;
  }

  var remaining = quantity - assigned;
  while (remaining > 0) {
    MemberCapacity? chosen;
    var bestRem = 0;
    for (final m in eligible) {
      final current = units[m.memberId]!;
      if (current >= caps[m.memberId]!) continue;
      final rem = quantity * m.capacityUnits - current * totalCapacity;
      if (chosen == null) {
        chosen = m;
        bestRem = rem;
        continue;
      }
      if (rem > bestRem) {
        chosen = m;
        bestRem = rem;
      } else if (rem == bestRem) {
        if (m.recentUnits < chosen.recentUnits ||
            (m.recentUnits == chosen.recentUnits &&
                m.memberId.compareTo(chosen.memberId) < 0)) {
          chosen = m;
        }
      }
    }
    if (chosen == null) break;
    units[chosen.memberId] = units[chosen.memberId]! + 1;
    remaining -= 1;
  }

  final lines = [
    for (final m in eligible)
      AllocationLine(
        memberId: m.memberId,
        units: units[m.memberId]!,
        reasonEn:
            '${m.name}: ${m.dailyRateUnits}/day x ${m.availableDays} days = ${m.capacityUnits}; given ${units[m.memberId]}',
      ),
  ];

  return Ok(
    AllocationProposal(
      lines: lines,
      totalAllocated: lines.fold<int>(0, (s, l) => s + l.units),
    ),
  );
}
