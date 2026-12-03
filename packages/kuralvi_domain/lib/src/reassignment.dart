import 'package:kuralvi_domain/src/money.dart';

final class ReassignBehindMember {
  const ReassignBehindMember({
    required this.memberId,
    required this.allocatedUnits,
    required this.completedUnits,
  });

  final String memberId;
  final int allocatedUnits;
  final int completedUnits;
}

final class ReassignDonor {
  const ReassignDonor({
    required this.memberId,
    required this.allocatedUnits,
    required this.completedUnits,
    required this.capacityLeft,
  });

  final String memberId;
  final int allocatedUnits;
  final int completedUnits;
  final int capacityLeft;
}

final class ReassignMove {
  const ReassignMove({
    required this.fromMemberId,
    required this.toMemberId,
    required this.units,
  });

  final String fromMemberId;
  final String toMemberId;
  final int units;
}

final class ReassignmentProposal {
  const ReassignmentProposal({
    required this.deficit,
    required this.movedTotal,
    required this.unassignedDeficit,
    required this.partial,
    required this.suggestBuyerExtension,
    required this.moves,
    required this.newAllocations,
  });

  final int deficit;
  final int movedTotal;
  final int unassignedDeficit;
  final bool partial;
  final bool suggestBuyerExtension;
  final List<ReassignMove> moves;
  final Map<String, int> newAllocations;
}

Result<ReassignmentProposal> proposeReassignment({
  required ReassignBehindMember behind,
  required List<ReassignDonor> donors,
  required int daysElapsed,
  required int daysRemaining,
}) {
  if (daysElapsed < 0 ||
      daysRemaining < 0 ||
      behind.allocatedUnits < 0 ||
      behind.completedUnits < 0) {
    return const Err(
      DomainError(
        code: DomainErrorCode.validation,
        message: 'Reassignment inputs must be non-negative.',
      ),
    );
  }

  final effectiveElapsed = daysElapsed < 1 ? 1 : daysElapsed;
  final rawBehindRem = behind.allocatedUnits - behind.completedUnits;
  final remainingBehind = rawBehindRem > 0 ? rawBehindRem : 0;
  final expectedOutput =
      (behind.completedUnits * daysRemaining) ~/ effectiveElapsed;
  final rawDeficit = remainingBehind - expectedOutput;
  final deficit = rawDeficit > 0 ? rawDeficit : 0;

  final donorSpares = <(int, String)>[];
  for (final d in donors) {
    if (d.memberId == behind.memberId) continue;
    final rawDonorRem = d.allocatedUnits - d.completedUnits;
    final donorRemaining = rawDonorRem > 0 ? rawDonorRem : 0;
    final rawSpare = d.capacityLeft - donorRemaining;
    if (rawSpare > 0) {
      donorSpares.add((rawSpare, d.memberId));
    }
  }

  donorSpares.sort((a, b) {
    final cmp = b.$1.compareTo(a.$1);
    if (cmp != 0) return cmp;
    return a.$2.compareTo(b.$2);
  });

  final newAllocations = <String, int>{
    behind.memberId: behind.allocatedUnits,
    for (final d in donors) d.memberId: d.allocatedUnits,
  };

  final moves = <ReassignMove>[];
  var toMove = deficit;
  var movedTotal = 0;

  for (final (spare, donorId) in donorSpares) {
    if (toMove <= 0) break;
    final take = toMove < spare ? toMove : spare;
    if (take > 0) {
      moves.add(
        ReassignMove(
          fromMemberId: behind.memberId,
          toMemberId: donorId,
          units: take,
        ),
      );
      newAllocations[behind.memberId] =
          newAllocations[behind.memberId]! - take;
      newAllocations[donorId] = newAllocations[donorId]! + take;
      toMove -= take;
      movedTotal += take;
    }
  }

  final unassignedDeficit = deficit - movedTotal;
  final partial = unassignedDeficit > 0;

  return Ok(
    ReassignmentProposal(
      deficit: deficit,
      movedTotal: movedTotal,
      unassignedDeficit: unassignedDeficit,
      partial: partial,
      suggestBuyerExtension: partial,
      moves: moves,
      newAllocations: newAllocations,
    ),
  );
}
