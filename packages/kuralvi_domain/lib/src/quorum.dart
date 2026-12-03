final class QuorumResult {
  const QuorumResult({
    required this.allowed,
    required this.effectiveAcks,
    required this.requiredAcks,
    required this.missing,
  });

  final bool allowed;
  final int effectiveAcks;
  final int requiredAcks;
  final List<String> missing;
}

QuorumResult checkQuorum({
  required bool ledgerVerified,
  required int openDisputes,
  required bool disputeWindowClosed,
  required String leaderId,
  required bool leaderApproved,
  required String? secondApproverId,
  required bool secondApproverApproved,
  required int membersWithLines,
  required List<String> ackedMemberIds,
  required List<String> disputingMemberIds,
}) {
  final disputingSet = disputingMemberIds.toSet();
  final effectiveAckSet = ackedMemberIds.toSet().difference(disputingSet);
  final effectiveAcks = effectiveAckSet.length;
  final nonNegMembers = membersWithLines < 0 ? 0 : membersWithLines;
  final requiredAcks = (nonNegMembers + 1) ~/ 2;

  final missing = <String>[];
  if (!ledgerVerified) {
    missing.add('ledger_not_verified');
  }
  if (openDisputes > 0 || disputingSet.isNotEmpty) {
    missing.add('open_disputes');
  }
  if (!disputeWindowClosed) {
    missing.add('dispute_window_open');
  }
  if (!leaderApproved) {
    missing.add('leader_approval');
  }
  final secondOk = secondApproverApproved &&
      secondApproverId != null &&
      secondApproverId.isNotEmpty &&
      secondApproverId != leaderId;
  if (!secondOk) {
    missing.add('second_approver');
  }
  if (effectiveAcks < requiredAcks) {
    missing.add('member_acks');
  }

  return QuorumResult(
    allowed: missing.isEmpty,
    effectiveAcks: effectiveAcks,
    requiredAcks: requiredAcks,
    missing: missing,
  );
}
