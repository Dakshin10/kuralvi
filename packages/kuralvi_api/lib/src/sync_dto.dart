/// Server status for a pushed sync op (`docs/05` §4.1).
enum SyncOpApplyStatus {
  applied('applied'),
  duplicate('duplicate'),
  staleVersion('stale_version'),
  rejected('rejected');

  const SyncOpApplyStatus(this.wireValue);

  final String wireValue;

  static SyncOpApplyStatus fromWire(String raw) {
    for (final value in values) {
      if (value.wireValue == raw) {
        return value;
      }
    }
    return SyncOpApplyStatus.rejected;
  }
}

final class SyncPushOp {
  const SyncPushOp({
    required this.opId,
    required this.entity,
    required this.entityId,
    required this.baseVersion,
    required this.opType,
    required this.payload,
    required this.createdAt,
  });

  factory SyncPushOp.fromJson(Map<String, dynamic> json) => SyncPushOp(
    opId: json['op_id'] as String,
    entity: json['entity'] as String,
    entityId: json['entity_id'] as String,
    baseVersion: (json['base_version'] as num).toInt(),
    opType: json['op_type'] as String,
    payload: Map<String, Object?>.unmodifiable(
      (json['payload'] as Map<String, dynamic>?) ?? const <String, Object?>{},
    ),
    createdAt: (json['created_at'] as num).toInt(),
  );

  final String opId;
  final String entity;
  final String entityId;
  final int baseVersion;
  final String opType;
  final Map<String, Object?> payload;
  final int createdAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'op_id': opId,
    'entity': entity,
    'entity_id': entityId,
    'base_version': baseVersion,
    'op_type': opType,
    'payload': payload,
    'created_at': createdAt,
  };
}

final class SyncPushRequest {
  const SyncPushRequest({required this.deviceId, required this.ops});

  final String deviceId;
  final List<SyncPushOp> ops;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'device_id': deviceId,
    'ops': ops.map((op) => op.toJson()).toList(growable: false),
  };
}

final class SyncOpResult {
  const SyncOpResult({
    required this.opId,
    required this.status,
    this.serverSeq,
    this.newVersion,
    this.errorCode,
    this.message,
    this.currentVersion,
    this.currentData,
  });

  factory SyncOpResult.fromJson(Map<String, dynamic> json) {
    final rawData = json['current_data'];
    return SyncOpResult(
      opId: json['op_id'] as String,
      status: SyncOpApplyStatus.fromWire(json['status'] as String),
      serverSeq: (json['server_seq'] as num?)?.toInt(),
      newVersion: (json['new_version'] as num?)?.toInt(),
      errorCode: json['error_code'] as String?,
      message: json['message'] as String?,
      currentVersion: (json['current_version'] as num?)?.toInt(),
      currentData: rawData is Map<String, dynamic>
          ? Map<String, Object?>.unmodifiable(rawData)
          : null,
    );
  }

  final String opId;
  final SyncOpApplyStatus status;
  final int? serverSeq;
  final int? newVersion;
  final String? errorCode;
  final String? message;
  final int? currentVersion;
  final Map<String, Object?>? currentData;
}

final class SyncPushResponse {
  const SyncPushResponse({
    required this.results,
    required this.serverTimeMs,
  });

  factory SyncPushResponse.fromJson(Map<String, dynamic> json) {
    final rawResults = (json['results'] as List<dynamic>? ?? const <dynamic>[])
        .cast<Map<String, dynamic>>();
    return SyncPushResponse(
      results: rawResults.map(SyncOpResult.fromJson).toList(growable: false),
      serverTimeMs: (json['server_time_ms'] as num).toInt(),
    );
  }

  final List<SyncOpResult> results;
  final int serverTimeMs;
}

final class SyncPullChange {
  const SyncPullChange({
    required this.serverSeq,
    required this.entity,
    required this.entityId,
    required this.version,
    required this.data,
    required this.deleted,
  });

  factory SyncPullChange.fromJson(Map<String, dynamic> json) => SyncPullChange(
    serverSeq: (json['server_seq'] as num).toInt(),
    entity: json['entity'] as String,
    entityId: json['entity_id'] as String,
    version: (json['version'] as num).toInt(),
    data: Map<String, Object?>.unmodifiable(
      (json['data'] as Map<String, dynamic>?) ?? const <String, Object?>{},
    ),
    deleted: (json['deleted'] as bool?) ?? false,
  );

  final int serverSeq;
  final String entity;
  final String entityId;
  final int version;
  final Map<String, Object?> data;
  final bool deleted;
}

final class SyncPullResponse {
  const SyncPullResponse({
    required this.changes,
    required this.nextCursor,
    required this.hasMore,
    required this.serverTimeMs,
  });

  factory SyncPullResponse.fromJson(Map<String, dynamic> json) {
    final rawChanges = (json['changes'] as List<dynamic>? ?? const <dynamic>[])
        .cast<Map<String, dynamic>>();
    return SyncPullResponse(
      changes: rawChanges.map(SyncPullChange.fromJson).toList(growable: false),
      nextCursor: (json['next_cursor'] as num).toInt(),
      hasMore: (json['has_more'] as bool?) ?? false,
      serverTimeMs: (json['server_time_ms'] as num).toInt(),
    );
  }

  final List<SyncPullChange> changes;
  final int nextCursor;
  final bool hasMore;
  final int serverTimeMs;
}

final class SyncAckItem {
  const SyncAckItem({
    required this.entity,
    required this.entityId,
    this.deliveredAt,
  });

  final String entity;
  final String entityId;
  final int? deliveredAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'entity': entity,
    'entity_id': entityId,
    if (deliveredAt != null) 'delivered_at': deliveredAt,
  };
}

final class SyncAckRequest {
  const SyncAckRequest({
    required this.deviceId,
    required this.cursor,
    required this.acks,
  });

  final String deviceId;
  final int cursor;
  final List<SyncAckItem> acks;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'device_id': deviceId,
    'cursor': cursor,
    'acks': acks.map((a) => a.toJson()).toList(growable: false),
  };
}

final class SyncAckResponse {
  const SyncAckResponse({
    required this.acked,
    required this.serverTimeMs,
  });

  factory SyncAckResponse.fromJson(Map<String, dynamic> json) =>
      SyncAckResponse(
        acked: (json['acked'] as num).toInt(),
        serverTimeMs: (json['server_time_ms'] as num).toInt(),
      );

  final int acked;
  final int serverTimeMs;
}
