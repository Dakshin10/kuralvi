import 'dart:convert';

import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/oplog/uuidv7.dart';

/// Per-order conversational turn memory capped deterministically at [maxTurns]
/// (default 200 per `docs/07` §4). Older turns collapse into a single
/// deterministic `'summary'` turn without any LLM call.
final class CaseMemoryService {
  CaseMemoryService({
    required KuralviDatabase db,
    this.maxTurns = 200,
    DateTime Function()? nowProvider,
  }) : _db = db,
       _nowProvider = nowProvider ?? DateTime.now;

  final KuralviDatabase _db;
  final int maxTurns;
  final DateTime Function() _nowProvider;

  Future<void> appendTurn({
    required String groupId,
    required String orderId,
    required String role,
    required Map<String, Object?> content,
  }) async {
    final now = _nowProvider().toUtc();
    final nowMs = now.millisecondsSinceEpoch;
    final existing = await _db.getCaseMemoriesForOrder(orderId);
    final nextTurnNo = existing.isEmpty ? 1 : existing.last.turnNo + 1;

    await _db.insertCaseMemory(
      CaseMemoriesCompanion.insert(
        id: UuidV7.generate(now: now),
        groupId: groupId,
        orderId: orderId,
        turnNo: nextTurnNo,
        role: role,
        contentJson: jsonEncode(content),
        createdAt: nowMs,
      ),
    );

    await _compactIfNeeded(groupId: groupId, orderId: orderId, now: now);
  }

  Future<List<CaseMemoryData>> readTurns(String orderId) =>
      _db.getCaseMemoriesForOrder(orderId);

  Future<void> _compactIfNeeded({
    required String groupId,
    required String orderId,
    required DateTime now,
  }) async {
    final all = await _db.getCaseMemoriesForOrder(orderId);
    if (all.length <= maxTurns) return;

    // Keep (maxTurns - 1) most recent raw turns and merge all older turns into
    // one leading deterministic summary record so length <= maxTurns.
    final keepTail = maxTurns - 1;
    final cutCount = all.length - keepTail;
    final toSummarize = all.sublist(0, cutCount);
    final oldIds = toSummarize.map((r) => r.id).toList();

    var totalSummarizedCount = 0;
    var fromTurn = toSummarize.first.turnNo;
    final roleCounts = <String, int>{};
    final highlights = <String>[];

    for (final row in toSummarize) {
      final decoded = _tryDecode(row.contentJson);
      if (row.role == 'summary' && decoded['kind'] == 'deterministic_summary') {
        totalSummarizedCount += (decoded['covered_turns'] as int?) ?? 1;
        final prevFrom = decoded['from_turn'] as int?;
        if (prevFrom != null && prevFrom < fromTurn) {
          fromTurn = prevFrom;
        }
        final prevRoles = decoded['role_counts'] as Map<String, Object?>?;
        if (prevRoles != null) {
          for (final entry in prevRoles.entries) {
            final v = entry.value;
            if (v is int) {
              roleCounts[entry.key] = (roleCounts[entry.key] ?? 0) + v;
            }
          }
        }
        final prevHighlights = decoded['highlights'] as List<Object?>?;
        if (prevHighlights != null) {
          for (final h in prevHighlights) {
            if (h is String && highlights.length < 8) {
              highlights.add(h);
            }
          }
        }
      } else {
        totalSummarizedCount += 1;
        roleCounts[row.role] = (roleCounts[row.role] ?? 0) + 1;
        final summaryPiece =
            decoded['intent']?.toString() ??
            decoded['action']?.toString() ??
            decoded['turn']?.toString() ??
            row.role;
        if (highlights.length < 8) {
          highlights.add('${row.turnNo}:$summaryPiece');
        }
      }
    }

    final summaryPayload = <String, Object?>{
      'kind': 'deterministic_summary',
      'from_turn': fromTurn,
      'to_turn': toSummarize.last.turnNo,
      'covered_turns': totalSummarizedCount,
      'role_counts': Map<String, int>.fromEntries(
        roleCounts.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
      ),
      'highlights': highlights,
    };

    await _db.deleteCaseMemoryRowsByIds(oldIds);
    await _db.insertCaseMemory(
      CaseMemoriesCompanion.insert(
        id: UuidV7.generate(now: now),
        groupId: groupId,
        orderId: orderId,
        turnNo: toSummarize.last.turnNo,
        role: 'summary',
        contentJson: jsonEncode(summaryPayload),
        createdAt: now.millisecondsSinceEpoch,
      ),
    );
  }

  Map<String, Object?> _tryDecode(String raw) {
    try {
      final v = jsonDecode(raw);
      if (v is Map<String, Object?>) return v;
      if (v is Map) return v.map((k, val) => MapEntry(k.toString(), val));
    } on Object catch (_) {}
    return const <String, Object?>{};
  }
}
