import 'dart:convert';
import 'dart:math' as math;

import 'package:kuralvi_domain/kuralvi_domain.dart' as dom;
import 'package:kuralvi_mobile/core/auth/pin_auth_service.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/oplog/op_writer.dart';

enum ProposalStatus { pending, approved, rejected, expired, superseded }

enum ProposalKind { allocation, reassignment, buyerExtension }

final class AllocationProposalLine {
  const AllocationProposalLine({
    required this.memberId,
    required this.units,
    required this.reasonTa,
    required this.reasonEn,
  });

  factory AllocationProposalLine.fromJson(Map<String, Object?> json) {
    return AllocationProposalLine(
      memberId: json['member_id']! as String,
      units: (json['units']! as num).toInt(),
      reasonTa: json['reason_ta'] as String? ?? '',
      reasonEn: json['reason_en'] as String? ?? '',
    );
  }

  final String memberId;
  final int units;
  final String reasonTa;
  final String reasonEn;

  Map<String, Object?> toJson() => <String, Object?>{
    'member_id': memberId,
    'units': units,
    'reason_ta': reasonTa,
    'reason_en': reasonEn,
  };
}

final class AllocationProposalPayload {
  const AllocationProposalPayload({
    required this.lines,
    required this.totalAllocated,
    required this.fingerprint,
  });

  factory AllocationProposalPayload.fromJson(Map<String, Object?> json) {
    final rawLines = json['lines'] as List<Object?>? ?? const <Object?>[];
    return AllocationProposalPayload(
      lines: [
        for (final item in rawLines)
          AllocationProposalLine.fromJson(
            (item! as Map).map((k, v) => MapEntry(k.toString(), v)),
          ),
      ],
      totalAllocated: (json['total_allocated']! as num).toInt(),
      fingerprint: json['fingerprint']! as String,
    );
  }

  final List<AllocationProposalLine> lines;
  final int totalAllocated;
  final String fingerprint;

  Map<String, Object?> toJson() => <String, Object?>{
    'lines': [for (final l in lines) l.toJson()],
    'total_allocated': totalAllocated,
    'fingerprint': fingerprint,
  };
}

final class ReassignmentProposalPayload {
  const ReassignmentProposalPayload({
    required this.reassignment,
    required this.fingerprint,
    required this.reasonsEn,
    required this.reasonsTa,
  });

  factory ReassignmentProposalPayload.fromJson(Map<String, Object?> json) {
    final rawRe = (json['reassignment']! as Map).map(
      (k, v) => MapEntry(k.toString(), v),
    );
    final rawMoves = rawRe['moves'] as List<Object?>? ?? const <Object?>[];
    final moves = [
      for (final m in rawMoves)
        () {
          final map = (m! as Map).map((k, v) => MapEntry(k.toString(), v));
          return dom.ReassignMove(
            fromMemberId: map['from_member_id']! as String,
            toMemberId: map['to_member_id']! as String,
            units: (map['units']! as num).toInt(),
          );
        }(),
    ];
    final rawNew =
        (rawRe['new_allocations'] as Map? ?? const <Object?, Object?>{}).map(
          (k, v) => MapEntry(k.toString(), (v! as num).toInt()),
        );
    final result = dom.ReassignmentProposal(
      deficit: (rawRe['deficit']! as num).toInt(),
      movedTotal: (rawRe['moved_total']! as num).toInt(),
      unassignedDeficit: (rawRe['unassigned_deficit']! as num).toInt(),
      partial: rawRe['partial'] as bool? ?? false,
      suggestBuyerExtension: rawRe['suggest_buyer_extension'] as bool? ?? false,
      moves: moves,
      newAllocations: rawNew,
    );
    return ReassignmentProposalPayload(
      reassignment: result,
      fingerprint: json['fingerprint']! as String,
      reasonsEn: [
        for (final s
            in json['reasons_en'] as List<Object?>? ?? const <Object?>[])
          s.toString(),
      ],
      reasonsTa: [
        for (final s
            in json['reasons_ta'] as List<Object?>? ?? const <Object?>[])
          s.toString(),
      ],
    );
  }

  final dom.ReassignmentProposal reassignment;
  final String fingerprint;
  final List<String> reasonsEn;
  final List<String> reasonsTa;

  Map<String, Object?> toJson() => <String, Object?>{
    'reassignment': <String, Object?>{
      'deficit': reassignment.deficit,
      'moved_total': reassignment.movedTotal,
      'unassigned_deficit': reassignment.unassignedDeficit,
      'partial': reassignment.partial,
      'suggest_buyer_extension': reassignment.suggestBuyerExtension,
      'moves': [
        for (final m in reassignment.moves)
          <String, Object?>{
            'from_member_id': m.fromMemberId,
            'to_member_id': m.toMemberId,
            'units': m.units,
          },
      ],
      'new_allocations': reassignment.newAllocations,
    },
    'fingerprint': fingerprint,
    'reasons_en': reasonsEn,
    'reasons_ta': reasonsTa,
  };
}

final class BuyerExtensionPayload {
  const BuyerExtensionPayload({
    required this.days,
    required this.messageTa,
    required this.messageEn,
    required this.fingerprint,
    this.sandbox = true,
  });

  factory BuyerExtensionPayload.fromJson(Map<String, Object?> json) {
    return BuyerExtensionPayload(
      days: (json['days']! as num).toInt(),
      messageTa: json['message_ta'] as String? ?? '',
      messageEn: json['message_en'] as String? ?? '',
      fingerprint: json['fingerprint']! as String,
      sandbox: json['sandbox'] as bool? ?? true,
    );
  }

  final int days;
  final String messageTa;
  final String messageEn;
  final bool sandbox;
  final String fingerprint;

  Map<String, Object?> toJson() => <String, Object?>{
    'days': days,
    'message_ta': messageTa,
    'message_en': messageEn,
    'sandbox': sandbox,
    'fingerprint': fingerprint,
  };
}

sealed class Proposal<T> {
  const Proposal({
    required this.id,
    required this.groupId,
    required this.orderId,
    required this.kind,
    required this.payload,
    required this.reasonsTa,
    required this.reasonsEn,
    required this.approverRoles,
    required this.expiresAt,
    required this.status,
  });

  final String id;
  final String groupId;
  final String orderId;
  final String kind;
  final T payload;
  final List<String> reasonsTa;
  final List<String> reasonsEn;
  final Set<dom.Role> approverRoles;
  final DateTime expiresAt;
  final ProposalStatus status;
}

final class AllocationProposalRecord
    extends Proposal<AllocationProposalPayload> {
  const AllocationProposalRecord({
    required super.id,
    required super.groupId,
    required super.orderId,
    required super.kind,
    required super.payload,
    required super.reasonsTa,
    required super.reasonsEn,
    required super.approverRoles,
    required super.expiresAt,
    required super.status,
  });
}

final class ReassignmentProposalRecord
    extends Proposal<ReassignmentProposalPayload> {
  const ReassignmentProposalRecord({
    required super.id,
    required super.groupId,
    required super.orderId,
    required super.kind,
    required super.payload,
    required super.reasonsTa,
    required super.reasonsEn,
    required super.approverRoles,
    required super.expiresAt,
    required super.status,
  });
}

final class BuyerExtensionProposalRecord
    extends Proposal<BuyerExtensionPayload> {
  const BuyerExtensionProposalRecord({
    required super.id,
    required super.groupId,
    required super.orderId,
    required super.kind,
    required super.payload,
    required super.reasonsTa,
    required super.reasonsEn,
    required super.approverRoles,
    required super.expiresAt,
    required super.status,
  });
}

final class ApprovalOutcome {
  const ApprovalOutcome({
    required this.proposalId,
    required this.status,
    this.appliedAllocationVersion,
  });

  final String proposalId;
  final ProposalStatus status;
  final int? appliedAllocationVersion;
}

DateTime _parseIsoDateUtc(String isoDate) {
  final parsed = DateTime.parse(isoDate);
  return DateTime.utc(parsed.year, parsed.month, parsed.day);
}

DateTime? _tryParseIsoDateUtc(String isoDate) {
  final parsed = DateTime.tryParse(isoDate);
  if (parsed == null) return null;
  return DateTime.utc(parsed.year, parsed.month, parsed.day);
}

/// Computes a deterministic fingerprint over order state, active allocation,
/// and recorded progress entries so stale proposals are caught cleanly.
Future<String> computeOrderProposalFingerprint({
  required KuralviDatabase db,
  required String orderId,
}) async {
  final order = await db.getOrderById(orderId);
  if (order == null) return 'missing';

  final allocs = await db.getAllocationLinesForOrder(orderId);
  var maxVer = 0;
  for (final a in allocs) {
    if (a.allocationVersion > maxVer) maxVer = a.allocationVersion;
  }
  final activeAllocs =
      allocs.where((a) => a.allocationVersion == maxVer).toList()
        ..sort((a, b) => a.memberId.compareTo(b.memberId));

  final progress = await db.getProgressEntriesForOrder(orderId);
  final progressByMember = <String, int>{};
  for (final p in progress) {
    progressByMember[p.memberId] =
        (progressByMember[p.memberId] ?? 0) + p.units;
  }
  final sortedProgress = progressByMember.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));

  final canonical = <String, Object?>{
    'order_version': order.version,
    'order_status': order.status,
    'order_quantity': order.quantity,
    'order_deadline': order.deadline,
    'alloc_version': maxVer,
    'alloc_lines': [
      for (final a in activeAllocs) '${a.memberId}:${a.units}:${a.version}',
    ],
    'progress_count': progress.length,
    'progress_by_member': [
      for (final e in sortedProgress) '${e.key}:${e.value}',
    ],
  };
  return dom.sha256Hex(utf8.encode(jsonEncode(canonical)));
}

/// Computes forecast inputs cleanly from DB rows.
({
  int elapsedDays,
  int remainingDays,
  List<dom.MemberProgress> memberProgress,
  Map<String, int> allocByMember,
  Map<String, int> doneByMember,
})
buildForecastInputs({
  required OrderData order,
  required List<AllocationLineData> activeAllocs,
  required List<ProgressEntryData> progress,
  required DateTime nowUtc,
}) {
  final createdUtc = DateTime.fromMillisecondsSinceEpoch(
    order.createdAt,
    isUtc: true,
  );
  final today = DateTime.utc(nowUtc.year, nowUtc.month, nowUtc.day);
  final startDay = DateTime.utc(
    createdUtc.year,
    createdUtc.month,
    createdUtc.day,
  );
  final deadlineDay = _parseIsoDateUtc(order.deadline);

  final elapsedDays = math.max(1, today.difference(startDay).inDays);
  final remainingDays = math.max(1, deadlineDay.difference(today).inDays);

  final doneByMember = <String, int>{};
  final latestWorkDateByMember = <String, DateTime>{};
  for (final p in progress) {
    doneByMember[p.memberId] = (doneByMember[p.memberId] ?? 0) + p.units;
    final parsed = _tryParseIsoDateUtc(p.workDate);
    if (parsed != null) {
      final prev = latestWorkDateByMember[p.memberId];
      if (prev == null || parsed.isAfter(prev)) {
        latestWorkDateByMember[p.memberId] = parsed;
      }
    }
  }

  final allocByMember = <String, int>{
    for (final a in activeAllocs) a.memberId: a.units,
  };

  final memberProgress = <dom.MemberProgress>[
    for (final a in activeAllocs)
      dom.MemberProgress(
        memberId: a.memberId,
        allocatedUnits: a.units,
        completedUnits: doneByMember[a.memberId] ?? 0,
        daysSinceLastReport: latestWorkDateByMember.containsKey(a.memberId)
            ? math.max(
                0,
                today.difference(latestWorkDateByMember[a.memberId]!).inDays,
              )
            : elapsedDays,
      ),
  ];

  return (
    elapsedDays: elapsedDays,
    remainingDays: remainingDays,
    memberProgress: memberProgress,
    allocByMember: allocByMember,
    doneByMember: doneByMember,
  );
}

/// Parses DB [ProposalData] into a typed sealed [Proposal].
Proposal<Object?> proposalFromRow(ProposalData row) {
  final decoded = (jsonDecode(row.payloadJson) as Map).map(
    (k, v) => MapEntry(k.toString(), v),
  );
  final status = ProposalStatus.values.firstWhere(
    (s) => s.name == row.status,
    orElse: () => ProposalStatus.pending,
  );
  final expiresAt = DateTime.fromMillisecondsSinceEpoch(
    row.expiresAt,
    isUtc: true,
  );

  if (row.kind == ProposalKind.allocation.name) {
    final payload = AllocationProposalPayload.fromJson(decoded);
    return AllocationProposalRecord(
      id: row.id,
      groupId: row.groupId,
      orderId: row.orderId,
      kind: row.kind,
      payload: payload,
      reasonsTa: [for (final l in payload.lines) l.reasonTa],
      reasonsEn: [for (final l in payload.lines) l.reasonEn],
      approverRoles: const <dom.Role>{dom.Role.leader},
      expiresAt: expiresAt,
      status: status,
    );
  }
  if (row.kind == ProposalKind.reassignment.name) {
    final payload = ReassignmentProposalPayload.fromJson(decoded);
    return ReassignmentProposalRecord(
      id: row.id,
      groupId: row.groupId,
      orderId: row.orderId,
      kind: row.kind,
      payload: payload,
      reasonsTa: payload.reasonsTa,
      reasonsEn: payload.reasonsEn,
      approverRoles: const <dom.Role>{dom.Role.leader},
      expiresAt: expiresAt,
      status: status,
    );
  }
  final payload = BuyerExtensionPayload.fromJson(decoded);
  return BuyerExtensionProposalRecord(
    id: row.id,
    groupId: row.groupId,
    orderId: row.orderId,
    kind: row.kind,
    payload: payload,
    reasonsTa: [payload.messageTa],
    reasonsEn: [payload.messageEn],
    approverRoles: const <dom.Role>{dom.Role.leader},
    expiresAt: expiresAt,
    status: status,
  );
}

/// Deterministic approval gate enforcing PIN verification, expiry windows
/// (24h allocation, 12h reassignment/extension), staleness superseding with
/// automatic regeneration, and full `OpWriter` auditing (`docs/03` §7, `07` §4).
final class ApprovalGate {
  ApprovalGate({
    required KuralviDatabase db,
    required OpWriter opWriter,
    PinAuthService? pinAuth,
    DateTime Function()? nowProvider,
  }) : _db = db,
       _opWriter = opWriter,
       _pinAuth = pinAuth,
       _nowProvider = nowProvider ?? DateTime.now;

  static const Duration allocationExpiry = Duration(hours: 24);
  static const Duration reassignmentExpiry = Duration(hours: 12);
  static const Duration buyerExtensionExpiry = Duration(hours: 12);

  final KuralviDatabase _db;
  final OpWriter _opWriter;
  final PinAuthService? _pinAuth;
  final DateTime Function() _nowProvider;

  Future<dom.Result<ApprovalOutcome>> approve({
    required String proposalId,
    required String approverProfileId,
    required dom.Role approverRole,
    required bool pinVerified,
    String? rawPin,
  }) async {
    final row = await _db.getProposalById(proposalId);
    if (row == null) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Proposal not found.',
        ),
      );
    }

    final parsed = proposalFromRow(row);
    if (!parsed.approverRoles.contains(approverRole)) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.notAuthorised,
          message: 'Approver role is not permitted for this proposal.',
        ),
      );
    }

    if (rawPin != null && _pinAuth != null) {
      final pinCheck = await _pinAuth.verifyMemberPin(
        memberId: approverProfileId,
        pin: rawPin,
      );
      if (!pinCheck.ok) {
        return dom.Err(
          dom.DomainError(
            code: dom.DomainErrorCode.notAuthorised,
            message: pinCheck.errorMessage ?? 'PIN verification failed.',
          ),
        );
      }
    } else if (!pinVerified) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.notAuthorised,
          message: 'PIN verification is required to approve proposals.',
        ),
      );
    }

    if (parsed.status != ProposalStatus.pending) {
      return dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.staleVersion,
          message: 'Proposal is already ${parsed.status.name}.',
        ),
      );
    }

    final now = _nowProvider().toUtc();
    final nowMs = now.millisecondsSinceEpoch;
    if (nowMs > row.expiresAt) {
      await _opWriter.updateProposalState(
        profileId: approverProfileId,
        groupId: row.groupId,
        proposalId: row.id,
        newStatus: ProposalStatus.expired.name,
        actorKind: 'system',
        action: 'expire_proposal',
        decidedAtMs: nowMs,
      );
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Proposal has expired; generate a fresh proposal.',
        ),
      );
    }

    final expectedFp = switch (parsed) {
      AllocationProposalRecord(:final payload) => payload.fingerprint,
      ReassignmentProposalRecord(:final payload) => payload.fingerprint,
      BuyerExtensionProposalRecord(:final payload) => payload.fingerprint,
    };
    final currentFp = await computeOrderProposalFingerprint(
      db: _db,
      orderId: row.orderId,
    );

    if (currentFp != expectedFp) {
      await _opWriter.updateProposalState(
        profileId: approverProfileId,
        groupId: row.groupId,
        proposalId: row.id,
        newStatus: ProposalStatus.superseded.name,
        actorKind: 'agent',
        action: 'supersede_proposal',
        decidedAtMs: nowMs,
      );

      final freshRes = await regenerateProposalForOrder(
        orderId: row.orderId,
        groupId: row.groupId,
        actorProfileId: approverProfileId,
        kind: parsed.kind,
        noteEn: 'Updated with new progress',
        noteTa: 'புதிய முன்னேற்றத்துடன் புதுப்பிக்கப்பட்டது',
      );
      final regenId = switch (freshRes) {
        dom.Ok(:final value) => value.id,
        dom.Err() => null,
      };
      return dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.staleVersion,
          message:
              'Proposal was superseded because order data changed; '
              'regenerated.',
          details: <String, Object>{
            if (regenId != null) 'regenerated_proposal_id': regenId,
          },
        ),
      );
    }

    await _opWriter.updateProposalState(
      profileId: approverProfileId,
      groupId: row.groupId,
      proposalId: row.id,
      newStatus: ProposalStatus.approved.name,
      actorKind: 'human',
      action: 'approve_proposal',
      decidedByProfileId: approverProfileId,
      decidedAtMs: nowMs,
    );

    int? appliedVersion;
    switch (parsed) {
      case AllocationProposalRecord(:final payload):
        final existing = await _db.getAllocationLinesForOrder(row.orderId);
        final nextVersion = existing.isEmpty
            ? 1
            : existing.map((l) => l.allocationVersion).reduce(math.max) + 1;
        appliedVersion = nextVersion;
        for (final line in payload.lines) {
          await _opWriter.writeAllocationLine(
            profileId: approverProfileId,
            groupId: row.groupId,
            orderId: row.orderId,
            memberId: line.memberId,
            units: line.units,
            reasonTa: line.reasonTa,
            reasonEn: line.reasonEn,
            allocationVersion: nextVersion,
            actorKind: 'agent',
            proposalId: row.id,
          );
        }
        final order = await _db.getOrderById(row.orderId);
        if (order != null && order.status == dom.OrderStatus.confirmed.name) {
          await _opWriter.updateOrderStatus(
            profileId: approverProfileId,
            groupId: row.groupId,
            orderId: row.orderId,
            newStatus: dom.OrderStatus.allocated.name,
            actorKind: 'agent',
            proposalId: row.id,
          );
        }
      case ReassignmentProposalRecord(:final payload):
        final existing = await _db.getAllocationLinesForOrder(row.orderId);
        final maxVer = existing.isEmpty
            ? 1
            : existing.map((l) => l.allocationVersion).reduce(math.max);
        final active = existing.where((l) => l.allocationVersion == maxVer);
        final reasonByMemberEn = <String, String>{
          for (final l in active) l.memberId: l.reasonEn,
        };
        final reasonByMemberTa = <String, String>{
          for (final l in active) l.memberId: l.reasonTa,
        };
        for (final move in payload.reassignment.moves) {
          final descEn =
              'Reassigned ${move.units} units ${move.fromMemberId} -> '
              '${move.toMemberId}';
          final descTa =
              '${move.fromMemberId} இடமிருந்து ${move.toMemberId} '
              'அவர்களுக்கு ${move.units} அலகுகள் மாற்றம்';
          reasonByMemberEn[move.fromMemberId] = descEn;
          reasonByMemberTa[move.fromMemberId] = descTa;
          reasonByMemberEn[move.toMemberId] = descEn;
          reasonByMemberTa[move.toMemberId] = descTa;
        }
        appliedVersion = maxVer + 1;
        for (final entry in payload.reassignment.newAllocations.entries) {
          await _opWriter.writeAllocationLine(
            profileId: approverProfileId,
            groupId: row.groupId,
            orderId: row.orderId,
            memberId: entry.key,
            units: math.max(0, entry.value),
            reasonTa:
                reasonByMemberTa[entry.key] ?? 'மறு ஒதுக்கீடு v$appliedVersion',
            reasonEn:
                reasonByMemberEn[entry.key] ?? 'Reassignment v$appliedVersion',
            allocationVersion: appliedVersion,
            actorKind: 'agent',
            proposalId: row.id,
          );
        }
        final openAlerts = await _db.getDelayAlertsForOrder(row.orderId);
        for (final alert in openAlerts) {
          if (alert.status == 'open') {
            await _opWriter.resolveDelayAlert(
              profileId: approverProfileId,
              groupId: row.groupId,
              alertId: alert.id,
              newStatus: 'reassigned',
              actorKind: 'agent',
              proposalId: row.id,
            );
          }
        }
      case BuyerExtensionProposalRecord(:final payload):
        final order = await _db.getOrderById(row.orderId);
        if (order != null) {
          final currentDeadline = _parseIsoDateUtc(order.deadline);
          final extended = currentDeadline.add(Duration(days: payload.days));
          final formatted = _formatIsoDate(extended);
          await _opWriter.updateOrderDetails(
            profileId: approverProfileId,
            groupId: row.groupId,
            orderId: row.orderId,
            newDeadline: formatted,
            actorKind: 'agent',
            proposalId: row.id,
          );
        }
    }

    return dom.Ok(
      ApprovalOutcome(
        proposalId: row.id,
        status: ProposalStatus.approved,
        appliedAllocationVersion: appliedVersion,
      ),
    );
  }

  /// Marks every pending proposal for [orderId] as superseded when underlying
  /// progress or order fields change, returning how many were superseded.
  Future<int> supersedePendingForOrder({
    required String orderId,
    required String groupId,
    required String profileId,
    String? kindFilter,
  }) async {
    final rows = await _db.getProposalsForOrder(orderId);
    final nowMs = _nowProvider().toUtc().millisecondsSinceEpoch;
    var count = 0;
    for (final row in rows) {
      if (row.status != ProposalStatus.pending.name) continue;
      if (kindFilter != null && row.kind != kindFilter) continue;
      await _opWriter.updateProposalState(
        profileId: profileId,
        groupId: groupId,
        proposalId: row.id,
        newStatus: ProposalStatus.superseded.name,
        actorKind: 'agent',
        action: 'supersede_proposal',
        decidedAtMs: nowMs,
      );
      count += 1;
    }
    return count;
  }

  Future<dom.Result<Proposal<Object?>>> regenerateProposalForOrder({
    required String orderId,
    required String groupId,
    required String actorProfileId,
    required String kind,
    String? behindMemberId,
    String? noteEn,
    String? noteTa,
    int extensionDays = 3,
    int? fairnessCapBpsOverride,
    int? availableDaysOverride,
  }) async {
    final order = await _db.getOrderById(orderId);
    if (order == null) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Order not found.',
        ),
      );
    }
    final members = await _db.getMembersForGroup(groupId);
    final now = _nowProvider().toUtc();
    final fp = await computeOrderProposalFingerprint(db: _db, orderId: orderId);

    if (kind == ProposalKind.allocation.name) {
      final availDays =
          availableDaysOverride ??
          math.max(
            1,
            _parseIsoDateUtc(
              order.deadline,
            ).difference(DateTime.utc(now.year, now.month, now.day)).inDays,
          );
      final domainRes = dom.proposeAllocation(
        quantity: order.quantity,
        fairnessCapBps: fairnessCapBpsOverride ?? 1500,
        members: [
          for (final m in members)
            dom.MemberCapacity(
              memberId: m.id,
              name: m.displayName,
              dailyRateUnits: m.dailyRateUnits,
              availableDays: availDays,
              capacityUnits: m.dailyRateUnits * availDays,
            ),
        ],
      );
      return switch (domainRes) {
        dom.Err(:final error) => dom.Err(error),
        dom.Ok(:final value) => () async {
          final payload = AllocationProposalPayload(
            lines: [
              for (final l in value.lines)
                AllocationProposalLine(
                  memberId: l.memberId,
                  units: l.units,
                  reasonTa: noteTa ?? l.reasonEn,
                  reasonEn: noteEn ?? l.reasonEn,
                ),
            ],
            totalAllocated: value.totalAllocated,
            fingerprint: fp,
          );
          final expiresAt = now.add(allocationExpiry);
          final reasonsEn = [for (final l in payload.lines) l.reasonEn];
          final reasonsTa = [for (final l in payload.lines) l.reasonTa];
          final id = await _opWriter.createProposal(
            profileId: actorProfileId,
            groupId: groupId,
            orderId: orderId,
            kind: ProposalKind.allocation.name,
            payloadJson: jsonEncode(payload.toJson()),
            reasonsJson: jsonEncode(<String, Object?>{
              'ta': reasonsTa,
              'en': reasonsEn,
            }),
            expiresAtMs: expiresAt.millisecondsSinceEpoch,
          );
          return dom.Ok<Proposal<Object?>>(
            AllocationProposalRecord(
              id: id,
              groupId: groupId,
              orderId: orderId,
              kind: ProposalKind.allocation.name,
              payload: payload,
              reasonsTa: reasonsTa,
              reasonsEn: reasonsEn,
              approverRoles: const <dom.Role>{dom.Role.leader},
              expiresAt: expiresAt,
              status: ProposalStatus.pending,
            ),
          );
        }(),
      };
    }

    if (kind == ProposalKind.reassignment.name) {
      final allocs = await _db.getAllocationLinesForOrder(orderId);
      final maxVer = allocs.isEmpty
          ? 0
          : allocs.map((a) => a.allocationVersion).reduce(math.max);
      final activeAllocs = allocs
          .where((a) => a.allocationVersion == maxVer)
          .toList();
      final progress = await _db.getProgressEntriesForOrder(orderId);

      final fcInputs = buildForecastInputs(
        order: order,
        activeAllocs: activeAllocs,
        progress: progress,
        nowUtc: now,
      );

      final fcRes = dom.forecastOrder(
        members: fcInputs.memberProgress,
        daysElapsed: fcInputs.elapsedDays,
        daysRemaining: fcInputs.remainingDays,
      );
      if (fcRes is dom.Err<dom.OrderForecast>) return dom.Err(fcRes.error);
      final fc = (fcRes as dom.Ok<dom.OrderForecast>).value;

      String targetBehind;
      if (behindMemberId != null &&
          fcInputs.allocByMember.containsKey(behindMemberId)) {
        targetBehind = behindMemberId;
      } else {
        final atRiskWithProgress =
            fc.members
                .where(
                  (m) =>
                      m.atRisk && (fcInputs.doneByMember[m.memberId] ?? 0) > 0,
                )
                .toList()
              ..sort((a, b) => (b.daysLate ?? 0).compareTo(a.daysLate ?? 0));
        if (atRiskWithProgress.isNotEmpty) {
          targetBehind = atRiskWithProgress.first.memberId;
        } else {
          final atRiskAll = fc.members.where((m) => m.atRisk).toList()
            ..sort((a, b) => (b.daysLate ?? 999).compareTo(a.daysLate ?? 999));
          targetBehind = atRiskAll.isNotEmpty
              ? atRiskAll.first.memberId
              : (activeAllocs.isNotEmpty ? activeAllocs.first.memberId : '');
        }
      }

      final donors = <dom.ReassignDonor>[];
      for (final m in members) {
        final allocated = fcInputs.allocByMember[m.id] ?? 0;
        if (allocated == 0 || m.id == targetBehind) continue;
        donors.add(
          dom.ReassignDonor(
            memberId: m.id,
            allocatedUnits: allocated,
            completedUnits: fcInputs.doneByMember[m.id] ?? 0,
            capacityLeft: m.dailyRateUnits * fcInputs.remainingDays,
          ),
        );
      }

      final reRes = dom.proposeReassignment(
        behind: dom.ReassignBehindMember(
          memberId: targetBehind,
          allocatedUnits: fcInputs.allocByMember[targetBehind] ?? 0,
          completedUnits: fcInputs.doneByMember[targetBehind] ?? 0,
        ),
        donors: donors,
        daysElapsed: fcInputs.elapsedDays,
        daysRemaining: fcInputs.remainingDays,
      );

      return switch (reRes) {
        dom.Err(:final error) => dom.Err(error),
        dom.Ok(:final value) => () async {
          final extReasonEn =
              'Remaining shortfall ${value.unassignedDeficit}; '
              'buyer extension suggested.';
          final extReasonTa =
              'மீதமுள்ள பற்றாக்குறை ${value.unassignedDeficit}; '
              'வாங்குபவரிடம் அவகாசம் கேட்கவும்.';
          final reasonsEn = <String>[
            if (noteEn != null) noteEn,
            for (final m in value.moves)
              'Move ${m.units} units from ${m.fromMemberId} to ${m.toMemberId}',
            if (value.suggestBuyerExtension) extReasonEn,
          ];
          final reasonsTa = <String>[
            if (noteTa != null) noteTa,
            for (final m in value.moves) _formatMoveTa(m),
            if (value.suggestBuyerExtension) extReasonTa,
          ];
          final payload = ReassignmentProposalPayload(
            reassignment: value,
            fingerprint: fp,
            reasonsEn: reasonsEn,
            reasonsTa: reasonsTa,
          );
          final expiresAt = now.add(reassignmentExpiry);
          final id = await _opWriter.createProposal(
            profileId: actorProfileId,
            groupId: groupId,
            orderId: orderId,
            kind: ProposalKind.reassignment.name,
            payloadJson: jsonEncode(payload.toJson()),
            reasonsJson: jsonEncode(<String, Object?>{
              'ta': reasonsTa,
              'en': reasonsEn,
            }),
            expiresAtMs: expiresAt.millisecondsSinceEpoch,
          );
          return dom.Ok<Proposal<Object?>>(
            ReassignmentProposalRecord(
              id: id,
              groupId: groupId,
              orderId: orderId,
              kind: ProposalKind.reassignment.name,
              payload: payload,
              reasonsTa: reasonsTa,
              reasonsEn: reasonsEn,
              approverRoles: const <dom.Role>{dom.Role.leader},
              expiresAt: expiresAt,
              status: ProposalStatus.pending,
            ),
          );
        }(),
      };
    }

    final payload = BuyerExtensionPayload(
      days: extensionDays,
      messageTa:
          noteTa ??
          '[SANDBOX] தாமதம் காரணமாக $extensionDays நாள் அவகாசம் கோருகிறோம்.',
      messageEn:
          noteEn ??
          '[SANDBOX] Requesting $extensionDays-day extension due to backlog.',
      fingerprint: fp,
    );
    final expiresAt = now.add(buyerExtensionExpiry);
    final id = await _opWriter.createProposal(
      profileId: actorProfileId,
      groupId: groupId,
      orderId: orderId,
      kind: ProposalKind.buyerExtension.name,
      payloadJson: jsonEncode(payload.toJson()),
      reasonsJson: jsonEncode(<String, Object?>{
        'ta': [payload.messageTa],
        'en': [payload.messageEn],
      }),
      expiresAtMs: expiresAt.millisecondsSinceEpoch,
    );
    return dom.Ok<Proposal<Object?>>(
      BuyerExtensionProposalRecord(
        id: id,
        groupId: groupId,
        orderId: orderId,
        kind: ProposalKind.buyerExtension.name,
        payload: payload,
        reasonsTa: [payload.messageTa],
        reasonsEn: [payload.messageEn],
        approverRoles: const <dom.Role>{dom.Role.leader},
        expiresAt: expiresAt,
        status: ProposalStatus.pending,
      ),
    );
  }

  static String _formatMoveTa(dom.ReassignMove m) =>
      '${m.fromMemberId} இடமிருந்து ${m.toMemberId} (${m.units} அலகுகள்)';

  static String _formatIsoDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }
}
