import 'dart:convert';

import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';

const String kAuditGenesisHash = 'GENESIS';

final class AuditChainVerification {
  const AuditChainVerification({
    required this.valid,
    this.brokenIndex,
    this.brokenId,
    this.reason,
  });

  final bool valid;
  final int? brokenIndex;
  final String? brokenId;
  final String? reason;
}

String computeAuditRowHash({
  required String prevHash,
  required String id,
  required String groupId,
  required int at,
  required String? actorProfileId,
  required String actorKind,
  required String action,
  required String entity,
  required String entityId,
  required String? beforeJson,
  required String? afterJson,
  required String? proposalId,
  required String deviceId,
}) {
  final canonical = jsonEncode(<String, Object?>{
    'action': action,
    'actor_kind': actorKind,
    'actor_profile_id': actorProfileId,
    'after_json': afterJson,
    'at': at,
    'before_json': beforeJson,
    'device_id': deviceId,
    'entity': entity,
    'entity_id': entityId,
    'group_id': groupId,
    'id': id,
    'prev_hash': prevHash,
    'proposal_id': proposalId,
  });
  return sha256Hex(utf8.encode(canonical));
}

AuditChainVerification verifyAuditChain(List<AuditLogData> rows) {
  var expectedPrev = kAuditGenesisHash;
  for (var i = 0; i < rows.length; i++) {
    final row = rows[i];
    if (row.prevHash != expectedPrev) {
      return AuditChainVerification(
        valid: false,
        brokenIndex: i,
        brokenId: row.id,
        reason: 'prev_hash mismatch at index $i',
      );
    }
    final expectedHash = computeAuditRowHash(
      prevHash: row.prevHash,
      id: row.id,
      groupId: row.groupId,
      at: row.at,
      actorProfileId: row.actorProfileId,
      actorKind: row.actorKind,
      action: row.action,
      entity: row.entity,
      entityId: row.entityId,
      beforeJson: row.beforeJson,
      afterJson: row.afterJson,
      proposalId: row.proposalId,
      deviceId: row.deviceId,
    );
    if (row.rowHash != expectedHash) {
      return AuditChainVerification(
        valid: false,
        brokenIndex: i,
        brokenId: row.id,
        reason: 'row_hash mismatch at index $i',
      );
    }
    expectedPrev = row.rowHash;
  }
  return const AuditChainVerification(valid: true);
}
