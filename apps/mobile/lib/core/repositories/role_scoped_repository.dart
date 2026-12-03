import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';

final class ActiveViewer {
  const ActiveViewer({
    required this.profileId,
    required this.groupId,
    required this.role,
  });

  final String profileId;
  final String groupId;
  final Role role;
}

/// Role-scoped read repositories (`docs/16` §2 RBAC matrix, `T-SEC-1`).
final class RoleScopedRepository {
  RoleScopedRepository({required KuralviDatabase db}) : _db = db;

  final KuralviDatabase _db;

  Future<Result<List<AllocationLineData>>> getAllocationLines(
    ActiveViewer viewer,
    String orderId, {
    String? targetMemberId,
    int? allocationVersion,
  }) async {
    if (viewer.role == Role.member &&
        targetMemberId != null &&
        targetMemberId != viewer.profileId) {
      return const Err(
        DomainError(
          code: DomainErrorCode.notAuthorised,
          message: 'Members can only view their own allocation lines.',
        ),
      );
    }
    final all = await _db.getAllocationLinesForOrder(
      orderId,
      allocationVersion: allocationVersion,
    );
    final inGroup = all.where((r) => r.groupId == viewer.groupId);
    if (viewer.role == Role.member) {
      return Ok(inGroup.where((r) => r.memberId == viewer.profileId).toList());
    }
    if (targetMemberId != null) {
      return Ok(inGroup.where((r) => r.memberId == targetMemberId).toList());
    }
    return Ok(inGroup.toList());
  }

  Future<Result<List<ProgressEntryData>>> getProgressEntries(
    ActiveViewer viewer,
    String orderId, {
    String? targetMemberId,
  }) async {
    if (viewer.role == Role.member &&
        targetMemberId != null &&
        targetMemberId != viewer.profileId) {
      return const Err(
        DomainError(
          code: DomainErrorCode.notAuthorised,
          message: 'Members can only view their own progress entries.',
        ),
      );
    }
    final all = await _db.getProgressEntriesForOrder(orderId);
    final inGroup = all.where((r) => r.groupId == viewer.groupId);
    if (viewer.role == Role.member) {
      return Ok(inGroup.where((r) => r.memberId == viewer.profileId).toList());
    }
    if (targetMemberId != null) {
      return Ok(inGroup.where((r) => r.memberId == targetMemberId).toList());
    }
    return Ok(inGroup.toList());
  }

  Future<Result<List<LedgerLineData>>> getLedgerLines(
    ActiveViewer viewer,
    String ledgerId, {
    String? targetMemberId,
  }) async {
    if (viewer.role == Role.operator) {
      return const Err(
        DomainError(
          code: DomainErrorCode.notAuthorised,
          message: 'Operators cannot access earnings or ledger lines.',
        ),
      );
    }
    if (viewer.role == Role.member &&
        targetMemberId != null &&
        targetMemberId != viewer.profileId) {
      return const Err(
        DomainError(
          code: DomainErrorCode.notAuthorised,
          message: 'Members can only view their own ledger lines.',
        ),
      );
    }
    final all = await _db.getLedgerLinesForLedger(ledgerId);
    final inGroup = all.where((r) => r.groupId == viewer.groupId);
    if (viewer.role == Role.member) {
      return Ok(inGroup.where((r) => r.memberId == viewer.profileId).toList());
    }
    if (targetMemberId != null) {
      return Ok(inGroup.where((r) => r.memberId == targetMemberId).toList());
    }
    return Ok(inGroup.toList());
  }

  Future<List<AnnouncementData>> getAnnouncements(ActiveViewer viewer) {
    return _db.getAnnouncementsForGroup(viewer.groupId);
  }

  Future<Result<List<PayoutTxnData>>> getPayoutTxnsForMember(
    ActiveViewer viewer, {
    String? targetMemberId,
  }) async {
    if (viewer.role == Role.operator) {
      return const Err(
        DomainError(
          code: DomainErrorCode.notAuthorised,
          message: 'Operators cannot view payout transactions.',
        ),
      );
    }
    if (viewer.role == Role.member &&
        targetMemberId != null &&
        targetMemberId != viewer.profileId) {
      return const Err(
        DomainError(
          code: DomainErrorCode.notAuthorised,
          message: 'Members can only view their own payout receipts.',
        ),
      );
    }
    final memberId = viewer.role == Role.member
        ? viewer.profileId
        : (targetMemberId ?? viewer.profileId);
    final rows = await _db.getPayoutTxnsForMember(memberId);
    return Ok(rows.where((r) => r.groupId == viewer.groupId).toList());
  }
}
