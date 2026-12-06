import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:kuralvi_mobile/core/db/secure_key_store.dart';
import 'package:kuralvi_mobile/core/db/tables.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:sqlite3/open.dart';

part 'kuralvi_database.g.dart';

const List<String> _doc04Indexes = [
  '''
CREATE INDEX IF NOT EXISTS idx_orders_group_status_deadline
ON orders(group_id, status, deadline)''',
  '''
CREATE INDEX IF NOT EXISTS idx_alloc_order_ver
ON allocation_lines(order_id, allocation_version DESC)''',
  '''
CREATE INDEX IF NOT EXISTS idx_progress_order_member_date
ON progress_entries(order_id, member_id, work_date)''',
  '''
CREATE INDEX IF NOT EXISTS idx_ledger_lines_ledger_member
ON ledger_lines(ledger_id, member_id)''',
  'CREATE INDEX IF NOT EXISTS idx_approvals_ledger ON approvals(ledger_id)',
  '''
CREATE INDEX IF NOT EXISTS idx_audit_group_at
ON audit_logs(group_id, at DESC)''',
  '''
CREATE INDEX IF NOT EXISTS idx_oplog_state_created
ON op_logs(state, created_at)''',
  '''
CREATE INDEX IF NOT EXISTS idx_members_group_active
ON members(group_id, active)''',
];

/// Transaction-scoped write handle passed exclusively to `OpWriter`.
/// Append-only tables (`AuditLogs`, `ProgressEntries`, `LedgerLines`) expose
/// insert-only methods; no update/delete exists on them.
final class OpWriteExecutor {
  OpWriteExecutor._(this._db);

  final KuralviDatabase _db;

  Future<void> insertGroup(GroupsCompanion row) =>
      _db.into(_db.groups).insert(row);

  Future<void> updateGroup(String id, GroupsCompanion row) =>
      (_db.update(_db.groups)..where((t) => t.id.equals(id))).write(row);

  Future<void> insertMember(MembersCompanion row) =>
      _db.into(_db.members).insert(row);

  Future<void> updateMember(String id, MembersCompanion row) =>
      (_db.update(_db.members)..where((t) => t.id.equals(id))).write(row);

  Future<void> insertAvailability(AvailabilitiesCompanion row) =>
      _db.into(_db.availabilities).insert(row);

  Future<void> insertBomLine(BomLinesCompanion row) =>
      _db.into(_db.bomLines).insert(row);

  Future<void> insertConsent(ConsentsCompanion row) =>
      _db.into(_db.consents).insert(row);

  Future<void> updateConsent(String id, ConsentsCompanion row) =>
      (_db.update(_db.consents)..where((t) => t.id.equals(id))).write(row);

  Future<void> insertOrder(OrdersCompanion row) =>
      _db.into(_db.orders).insert(row);

  Future<void> updateOrder(String id, OrdersCompanion row) =>
      (_db.update(_db.orders)..where((t) => t.id.equals(id))).write(row);

  Future<void> insertPayoutRule(PayoutRulesCompanion row) =>
      _db.into(_db.payoutRules).insert(row);

  Future<void> updatePayoutRule(String id, PayoutRulesCompanion row) =>
      (_db.update(_db.payoutRules)..where((t) => t.id.equals(id))).write(row);

  Future<void> insertAllocationLine(AllocationLinesCompanion row) =>
      _db.into(_db.allocationLines).insert(row);

  Future<void> insertProgressEntry(ProgressEntriesCompanion row) =>
      _db.into(_db.progressEntries).insert(row);

  Future<void> insertProposal(ProposalsCompanion row) =>
      _db.into(_db.proposals).insert(row);

  Future<void> updateProposal(String id, ProposalsCompanion row) =>
      (_db.update(_db.proposals)..where((t) => t.id.equals(id))).write(row);

  Future<void> insertDelayAlert(DelayAlertsCompanion row) =>
      _db.into(_db.delayAlerts).insert(row);

  Future<void> updateDelayAlert(String id, DelayAlertsCompanion row) =>
      (_db.update(_db.delayAlerts)..where((t) => t.id.equals(id))).write(row);

  Future<void> insertLedger(LedgersCompanion row) =>
      _db.into(_db.ledgers).insert(row);

  Future<void> updateLedger(String id, LedgersCompanion row) =>
      (_db.update(_db.ledgers)..where((t) => t.id.equals(id))).write(row);

  Future<void> insertLedgerLine(LedgerLinesCompanion row) =>
      _db.into(_db.ledgerLines).insert(row);

  Future<void> updateLedgerLine(String id, LedgerLinesCompanion row) =>
      (_db.update(_db.ledgerLines)..where((t) => t.id.equals(id))).write(row);

  Future<void> insertDispute(DisputesCompanion row) =>
      _db.into(_db.disputes).insert(row);

  Future<void> updateDispute(String id, DisputesCompanion row) =>
      (_db.update(_db.disputes)..where((t) => t.id.equals(id))).write(row);

  Future<void> insertApproval(ApprovalsCompanion row) =>
      _db.into(_db.approvals).insert(row);

  Future<void> updateApproval(String id, ApprovalsCompanion row) =>
      (_db.update(_db.approvals)..where((t) => t.id.equals(id))).write(row);

  Future<void> upsertPayoutBatch(PayoutBatchesCompanion row) =>
      _db.into(_db.payoutBatches).insertOnConflictUpdate(row);

  Future<void> upsertPayoutTxn(PayoutTxnsCompanion row) =>
      _db.into(_db.payoutTxns).insertOnConflictUpdate(row);

  Future<void> updatePayoutTxn(String id, PayoutTxnsCompanion row) =>
      (_db.update(_db.payoutTxns)..where((t) => t.id.equals(id))).write(row);

  Future<void> insertAnnouncement(AnnouncementsCompanion row) =>
      _db.into(_db.announcements).insert(row);

  Future<void> insertAnnouncementReceipt(AnnouncementReceiptsCompanion row) =>
      _db.into(_db.announcementReceipts).insert(row);

  Future<void> updateAnnouncementReceipt(
    String id,
    AnnouncementReceiptsCompanion row,
  ) => (_db.update(
    _db.announcementReceipts,
  )..where((t) => t.id.equals(id))).write(row);

  Future<void> insertOpLog(OpLogsCompanion row) =>
      _db.into(_db.opLogs).insert(row);

  Future<void> insertAuditLog(AuditLogsCompanion row) =>
      _db.into(_db.auditLogs).insert(row);
}

@DriftDatabase(
  tables: [
    Groups,
    Members,
    Availabilities,
    Consents,
    Orders,
    BomLines,
    PayoutRules,
    AllocationLines,
    ProgressEntries,
    DelayAlerts,
    Proposals,
    Ledgers,
    LedgerLines,
    Disputes,
    Approvals,
    PayoutBatches,
    PayoutTxns,
    Announcements,
    AnnouncementReceipts,
    AuditLogs,
    CaseMemories,
    OpLogs,
    SyncCursors,
    ModelRegistries,
    LocalMetrics,
  ],
)
class KuralviDatabase extends _$KuralviDatabase {
  KuralviDatabase(super.e);

  factory KuralviDatabase.inMemory() {
    ensureSqliteLibraryLoaded();
    return KuralviDatabase.forTesting(NativeDatabase.memory());
  }

  KuralviDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      for (final sql in _doc04Indexes) {
        await customStatement(sql);
      }
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createAll();
        for (final sql in _doc04Indexes) {
          await customStatement(sql);
        }
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON;');
      await customStatement('PRAGMA synchronous = FULL;');
    },
  );

  /// Only entry point for mutating business tables (called solely by OpWriter).
  Future<T> runOpTransaction<T>(
    Future<T> Function(OpWriteExecutor exec) action,
  ) {
    return transaction(() => action(OpWriteExecutor._(this)));
  }

  // Read queries
  Future<List<GroupData>> getAllGroups() => select(groups).get();

  Future<GroupData?> getGroupById(String id) =>
      (select(groups)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<MemberData?> getMemberById(String id) =>
      (select(members)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<MemberData>> getMembersForGroup(String groupId) => (select(
    members,
  )..where((t) => t.groupId.equals(groupId) & t.deletedAt.isNull())).get();

  Future<ConsentData?> getConsentById(String id) =>
      (select(consents)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<ConsentData>> getConsentsForMember(
    String memberId,
    String purpose,
  ) =>
      (select(consents)
            ..where(
              (t) => t.memberId.equals(memberId) & t.purpose.equals(purpose),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.grantedAt)]))
          .get();

  Future<OrderData?> getOrderById(String id) =>
      (select(orders)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<OrderData>> getOrdersForGroup(String groupId) =>
      (select(orders)
            ..where((t) => t.groupId.equals(groupId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<List<BomLineData>> getBomLinesForOrder(String orderId) => (select(
    bomLines,
  )..where((t) => t.orderId.equals(orderId) & t.deletedAt.isNull())).get();

  Future<PayoutRuleData?> getPayoutRuleForOrder(String orderId) =>
      (select(payoutRules)
            ..where((t) => t.orderId.equals(orderId) & t.deletedAt.isNull()))
          .getSingleOrNull();

  Future<ProposalData?> getProposalById(String id) =>
      (select(proposals)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<ProposalData>> getProposalsForOrder(String orderId) =>
      (select(proposals)
            ..where((t) => t.orderId.equals(orderId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<List<ProposalData>> getPendingProposalsForGroup(String groupId) =>
      (select(proposals)
            ..where(
              (t) =>
                  t.groupId.equals(groupId) &
                  t.status.equals('pending') &
                  t.deletedAt.isNull(),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<List<ProposalData>> getAllProposalsForGroup(String groupId) =>
      (select(proposals)
            ..where((t) => t.groupId.equals(groupId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<List<AvailabilityData>> getAvailabilitiesForMember(String memberId) =>
      (select(availabilities)
            ..where((t) => t.memberId.equals(memberId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.dateFrom)]))
          .get();

  Future<List<AvailabilityData>> getAvailabilitiesForGroup(String groupId) =>
      (select(availabilities)
            ..where((t) => t.groupId.equals(groupId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.dateFrom)]))
          .get();

  Future<List<DelayAlertData>> getDelayAlertsForOrder(String orderId) =>
      (select(delayAlerts)
            ..where((t) => t.orderId.equals(orderId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<List<DelayAlertData>> getOpenDelayAlertsForGroup(String groupId) =>
      (select(delayAlerts)
            ..where(
              (t) =>
                  t.groupId.equals(groupId) &
                  t.status.equals('open') &
                  t.deletedAt.isNull(),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<LedgerData?> getLedgerById(String id) =>
      (select(ledgers)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<LedgerData?> getLedgerForOrder(String orderId) =>
      (select(ledgers)
            ..where((t) => t.orderId.equals(orderId) & t.deletedAt.isNull()))
          .getSingleOrNull();

  Future<LedgerLineData?> getLedgerLineById(String id) =>
      (select(ledgerLines)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<DisputeData>> getDisputesForLedgerLines(List<String> lineIds) {
    if (lineIds.isEmpty) return Future.value(const <DisputeData>[]);
    return (select(
      disputes,
    )..where((t) => t.ledgerLineId.isIn(lineIds) & t.deletedAt.isNull())).get();
  }

  Future<DisputeData?> getDisputeById(String id) =>
      (select(disputes)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<ApprovalData>> getApprovalsForLedger(String ledgerId) => (select(
    approvals,
  )..where((t) => t.ledgerId.equals(ledgerId) & t.deletedAt.isNull())).get();

  Future<PayoutBatchData?> getPayoutBatchForLedger(String ledgerId) =>
      (select(payoutBatches)
            ..where((t) => t.ledgerId.equals(ledgerId) & t.deletedAt.isNull()))
          .getSingleOrNull();

  Future<List<PayoutTxnData>> getPayoutTxnsForBatch(String batchId) =>
      (select(payoutTxns)
            ..where((t) => t.batchId.equals(batchId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.memberId)]))
          .get();

  Future<List<PayoutTxnData>> getPayoutTxnsForMember(String memberId) =>
      (select(payoutTxns)
            ..where((t) => t.memberId.equals(memberId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<List<CaseMemoryData>> getCaseMemoriesForOrder(String orderId) =>
      (select(caseMemories)
            ..where((t) => t.orderId.equals(orderId))
            ..orderBy([
              (t) => OrderingTerm.asc(t.turnNo),
              (t) => OrderingTerm.asc(t.createdAt),
            ]))
          .get();

  Future<void> insertCaseMemory(CaseMemoriesCompanion row) =>
      into(caseMemories).insert(row);

  Future<void> deleteCaseMemoryRowsByIds(List<String> ids) {
    if (ids.isEmpty) return Future.value();
    return (delete(caseMemories)..where((t) => t.id.isIn(ids))).go();
  }

  /// Clears all rows strictly for debug/demo scenario reset without exposing
  /// DAO update/delete APIs on append-only tables.
  Future<void> clearAllTablesForDemo() async {
    await transaction(() async {
      for (final table in allTables.toList().reversed) {
        await customStatement('DELETE FROM ${table.actualTableName}');
      }
    });
  }

  Future<List<AllocationLineData>> getAllocationLinesForOrder(
    String orderId, {
    int? allocationVersion,
  }) {
    final query = select(allocationLines)
      ..where((t) => t.orderId.equals(orderId) & t.deletedAt.isNull());
    if (allocationVersion != null) {
      query.where((t) => t.allocationVersion.equals(allocationVersion));
    }
    return query.get();
  }

  Future<List<ProgressEntryData>> getProgressEntriesForOrder(String orderId) =>
      (select(progressEntries)
            ..where((t) => t.orderId.equals(orderId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm.asc(t.workDate),
              (t) => OrderingTerm.asc(t.createdAt),
            ]))
          .get();

  Future<List<ProgressEntryData>> getProgressEntriesForGroup(String groupId) =>
      (select(progressEntries)
            ..where((t) => t.groupId.equals(groupId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<List<LedgerLineData>> getLedgerLinesForLedger(String ledgerId) =>
      (select(ledgerLines)
            ..where((t) => t.ledgerId.equals(ledgerId) & t.deletedAt.isNull()))
          .get();

  Future<List<AnnouncementData>> getAnnouncementsForGroup(String groupId) =>
      (select(announcements)
            ..where((t) => t.groupId.equals(groupId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<List<AnnouncementReceiptData>> getAnnouncementReceiptsForMember(
    String memberId,
  ) => (select(
    announcementReceipts,
  )..where((t) => t.memberId.equals(memberId) & t.deletedAt.isNull())).get();

  Future<List<AnnouncementReceiptData>> getAnnouncementReceiptsForGroup(
    String groupId,
  ) => (select(
    announcementReceipts,
  )..where((t) => t.groupId.equals(groupId) & t.deletedAt.isNull())).get();

  Future<AnnouncementReceiptData?> getAnnouncementReceipt(
    String announcementId,
    String memberId,
  ) =>
      (select(announcementReceipts)..where(
            (t) =>
                t.announcementId.equals(announcementId) &
                t.memberId.equals(memberId) &
                t.deletedAt.isNull(),
          ))
          .getSingleOrNull();

  Future<List<LedgerData>> getLedgersForGroup(String groupId) =>
      (select(ledgers)
            ..where((t) => t.groupId.equals(groupId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<List<OpLogData>> getAllOps() =>
      (select(opLogs)..orderBy([(t) => OrderingTerm.asc(t.createdAt)])).get();

  Future<List<AuditLogData>> getAllAuditLogs() =>
      (select(auditLogs)..orderBy([
            (t) => OrderingTerm.asc(t.at),
            (t) => OrderingTerm.asc(t.id),
          ]))
          .get();

  Future<List<AuditLogData>> getAuditLogsForGroup(String groupId) =>
      (select(auditLogs)
            ..where((t) => t.groupId.equals(groupId))
            ..orderBy([
              (t) => OrderingTerm.asc(t.at),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .get();

  Future<AuditLogData?> getLatestAuditForGroup(String groupId) =>
      (select(auditLogs)
            ..where((t) => t.groupId.equals(groupId))
            ..orderBy([
              (t) => OrderingTerm.desc(t.at),
              (t) => OrderingTerm.desc(t.id),
            ])
            ..limit(1))
          .getSingleOrNull();

  // SyncWorker DB gateway (all Drift writes remain in KuralviDatabase).

  Stream<List<OpLogData>> watchAllOpLogs() =>
      (select(opLogs)..orderBy([(t) => OrderingTerm.asc(t.createdAt)])).watch();

  Future<List<OpLogData>> getPendingOps({int limit = 200}) =>
      (select(opLogs)
            ..where((t) => t.state.isIn(const ['savedLocally', 'queued']))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
            ..limit(limit))
          .get();

  Future<List<OpLogData>> getRejectedOps() =>
      (select(opLogs)
            ..where((t) => t.state.equals('rejected'))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

  Future<Set<(String, String)>> getPendingEntityKeys() async {
    final rows =
        await (select(opLogs)..where(
              (t) => t.state.isIn(const ['savedLocally', 'queued', 'conflict']),
            ))
            .get();
    return rows.map((r) => (r.entity, r.entityId)).toSet();
  }

  Future<OpLogData?> findLatestUnsyncedOpForEntity(
    String entity,
    String entityId,
  ) =>
      (select(opLogs)
            ..where(
              (t) =>
                  t.entity.equals(entity) &
                  t.entityId.equals(entityId) &
                  t.state.isIn(const ['savedLocally', 'queued', 'conflict']),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
            ..limit(1))
          .getSingleOrNull();

  Future<void> markOpsQueued(List<String> opIds) async {
    if (opIds.isEmpty) return;
    await (update(opLogs)
          ..where((t) => t.opId.isIn(opIds) & t.state.equals('savedLocally')))
        .write(const OpLogsCompanion(state: Value('queued')));
  }

  Future<void> markOpSynced({required String opId, int? serverSeq}) =>
      (update(opLogs)..where((t) => t.opId.equals(opId))).write(
        OpLogsCompanion(
          state: const Value('synced'),
          serverSeq: Value(serverSeq),
          lastError: const Value(null),
        ),
      );

  Future<void> markOpAttemptFailed({
    required String opId,
    required int attempts,
    required String state,
    required String error,
  }) => (update(opLogs)..where((t) => t.opId.equals(opId))).write(
    OpLogsCompanion(
      attempts: Value(attempts),
      state: Value(state),
      lastError: Value(error),
    ),
  );

  Future<void> markOpConflict(String opId, String error) =>
      (update(opLogs)..where((t) => t.opId.equals(opId))).write(
        OpLogsCompanion(
          state: const Value('conflict'),
          lastError: Value(error),
        ),
      );

  Future<void> supersedeAndRequeueOp({
    required String oldOpId,
    required String newOpId,
    required int newBaseVersion,
    required int createdAt,
  }) => transaction(() async {
    final old = await (select(
      opLogs,
    )..where((t) => t.opId.equals(oldOpId))).getSingleOrNull();
    if (old == null) return;
    await (update(opLogs)..where((t) => t.opId.equals(oldOpId))).write(
      const OpLogsCompanion(state: Value('superseded')),
    );
    await into(opLogs).insert(
      OpLogsCompanion.insert(
        opId: newOpId,
        deviceId: old.deviceId,
        profileId: old.profileId,
        entity: old.entity,
        entityId: old.entityId,
        baseVersion: newBaseVersion,
        opType: old.opType,
        payloadJson: old.payloadJson,
        createdAt: createdAt,
        state: 'queued',
      ),
    );
  });

  Future<void> markEntityOpsSuperseded(String entity, String entityId) =>
      (update(opLogs)..where(
            (t) =>
                t.entity.equals(entity) &
                t.entityId.equals(entityId) &
                t.state.isIn(const [
                  'savedLocally',
                  'queued',
                  'conflict',
                  'rejected',
                ]),
          ))
          .write(const OpLogsCompanion(state: Value('superseded')));

  Future<SyncCursorData?> getSyncCursor() =>
      (select(syncCursors)..where((t) => t.id.equals(1))).getSingleOrNull();

  Future<void> saveSyncCursor({
    required int lastPullSeq,
    int? lastPushAt,
    int? lastPullAt,
  }) async {
    final existing = await getSyncCursor();
    await into(syncCursors).insertOnConflictUpdate(
      SyncCursorsCompanion.insert(
        id: const Value(1),
        lastPullSeq: Value(lastPullSeq),
        lastPushAt: Value(lastPushAt ?? existing?.lastPushAt),
        lastPullAt: Value(lastPullAt ?? existing?.lastPullAt),
      ),
    );
  }

  Future<void> insertLocalMetric({
    required String id,
    required int ts,
    required String name,
    required int valueMilli,
    required Map<String, Object?> tags,
  }) => into(localMetrics).insert(
    LocalMetricsCompanion.insert(
      id: id,
      ts: ts,
      name: name,
      valueMilli: valueMilli,
      tagsJson: jsonEncode(tags),
    ),
  );

  Future<List<LocalMetricData>> getLocalMetricsByName(String name) =>
      (select(localMetrics)
            ..where((t) => t.name.equals(name))
            ..orderBy([(t) => OrderingTerm.asc(t.ts)]))
          .get();

  /// Reads a serialized JSON snapshot stored in the device-local metrics store.
  Future<String?> getLocalSnapshot(String key) async {
    final row = await (select(
      localMetrics,
    )..where((t) => t.id.equals(key))).getSingleOrNull();
    return row?.tagsJson;
  }

  /// Upserts a serialized JSON snapshot into the device-local metrics store.
  Future<void> saveLocalSnapshot({
    required String key,
    required String jsonPayload,
    required int updatedAtMs,
  }) => into(localMetrics).insertOnConflictUpdate(
    LocalMetricsCompanion.insert(
      id: key,
      ts: updatedAtMs,
      name: 'repo_snapshot',
      valueMilli: 1,
      tagsJson: jsonPayload,
    ),
  );

  /// Deletes a serialized JSON snapshot from the device-local metrics store.
  Future<void> deleteLocalSnapshot(String key) =>
      (delete(localMetrics)..where((t) => t.id.equals(key))).go();

  Future<List<AnnouncementReceiptData>> getUndeliveredReceipts() => (select(
    announcementReceipts,
  )..where((t) => t.deliveredAt.isNull() & t.deletedAt.isNull())).get();

  Future<void> markAnnouncementReceiptDelivered(
    String receiptId,
    int deliveredAt,
  ) => (update(announcementReceipts)..where((t) => t.id.equals(receiptId)))
      .write(AnnouncementReceiptsCompanion(deliveredAt: Value(deliveredAt)));

  Future<Map<String, Object?>?> getLocalEntitySnapshot(
    String entity,
    String entityId,
  ) async {
    switch (entity) {
      case 'order':
        final row = await getOrderById(entityId);
        if (row == null) return null;
        return <String, Object?>{
          'id': row.id,
          'quantity': row.quantity,
          'status': row.status,
          'order_value_paise': row.orderValuePaise,
          'deadline': row.deadline,
          'version': row.version,
        };
      case 'allocation_line':
        final row = await (select(
          allocationLines,
        )..where((t) => t.id.equals(entityId))).getSingleOrNull();
        if (row == null) return null;
        return <String, Object?>{
          'id': row.id,
          'order_id': row.orderId,
          'member_id': row.memberId,
          'units': row.units,
          'version': row.version,
        };
      case 'group':
        final row = await getGroupById(entityId);
        if (row == null) return null;
        return <String, Object?>{
          'id': row.id,
          'name': row.name,
          'version': row.version,
        };
      default:
        return null;
    }
  }

  Future<Map<String, Object?>> enrichOpPayload(OpLogData op) async {
    final base = Map<String, Object?>.from(
      jsonDecode(op.payloadJson) as Map<String, dynamic>,
    );
    if (op.opType != 'create') return base;
    switch (op.entity) {
      case 'order':
        final row = await getOrderById(op.entityId);
        if (row != null) {
          base
            ..putIfAbsent('product_name_ta', () => row.productNameTa)
            ..putIfAbsent('intake_channel', () => row.intakeChannel);
        }
      case 'announcement':
        final row = await (select(
          announcements,
        )..where((t) => t.id.equals(op.entityId))).getSingleOrNull();
        if (row != null) {
          base.putIfAbsent('author_profile_id', () => row.authorProfileId);
        }
      case 'allocation_line':
        final row = await (select(
          allocationLines,
        )..where((t) => t.id.equals(op.entityId))).getSingleOrNull();
        if (row != null) {
          base
            ..putIfAbsent('reason_ta', () => row.reasonTa)
            ..putIfAbsent('reason_en', () => row.reasonEn);
        }
    }
    return base;
  }

  Future<void> applyPulledEntity({
    required String entity,
    required String entityId,
    required int version,
    required Map<String, Object?> data,
    required bool deleted,
  }) async {
    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    final deletedAt = deleted
        ? ((data['deleted_at'] as num?)?.toInt() ?? nowMs)
        : null;
    final createdAt = (data['created_at'] as num?)?.toInt() ?? nowMs;
    final updatedAt = (data['updated_at'] as num?)?.toInt() ?? nowMs;
    final origin = (data['origin_device_id'] as String?) ?? 'server';
    final groupId = (data['group_id'] as String?) ?? '';

    switch (entity) {
      case 'group':
        await into(groups).insertOnConflictUpdate(
          GroupsCompanion.insert(
            id: entityId,
            name: (data['name'] as String?) ?? '',
            village: (data['village'] as String?) ?? '',
            district: (data['district'] as String?) ?? '',
            state: (data['state'] as String?) ?? 'TN',
            language: Value((data['language'] as String?) ?? 'ta'),
            timezone: Value((data['timezone'] as String?) ?? 'Asia/Kolkata'),
            settingsJson:
                (data['settings_json'] as String?) ??
                jsonEncode(data['settings'] ?? const <String, Object?>{}),
            upiVpaMasked: Value(data['upi_vpa_masked'] as String?),
            version: Value(version),
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: Value(deletedAt),
            originDeviceId: origin,
          ),
        );
      case 'member':
        await into(members).insertOnConflictUpdate(
          MembersCompanion.insert(
            id: entityId,
            groupId: groupId,
            displayName: (data['display_name'] as String?) ?? '',
            displayNameTa: (data['display_name_ta'] as String?) ?? '',
            phoneE164: (data['phone_e164'] as String?) ?? '',
            role: (data['role'] as String?) ?? 'member',
            skillsJson: (data['skills_json'] as String?) ?? '[]',
            dailyRateUnits: (data['daily_rate_units'] as num?)?.toInt() ?? 1,
            pinHash: (data['pin_hash'] as String?) ?? '',
            version: Value(version),
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: Value(deletedAt),
            originDeviceId: origin,
          ),
        );
      case 'order':
        await into(orders).insertOnConflictUpdate(
          OrdersCompanion.insert(
            id: entityId,
            groupId: groupId,
            productName: (data['product_name'] as String?) ?? '',
            productNameTa: (data['product_name_ta'] as String?) ?? '',
            quantity: (data['quantity'] as num?)?.toInt() ?? 0,
            orderValuePaise: (data['order_value_paise'] as num?)?.toInt() ?? 0,
            ratePaisePerUnit: Value(
              (data['rate_paise_per_unit'] as num?)?.toInt(),
            ),
            buyerName: Value(data['buyer_name'] as String?),
            buyerPhone: Value(data['buyer_phone'] as String?),
            deadline: (data['deadline'] as String?) ?? '',
            status: (data['status'] as String?) ?? 'confirmed',
            intakeChannel: (data['intake_channel'] as String?) ?? 'voice',
            intakeTranscript: Value(data['intake_transcript'] as String?),
            intakeConfidenceBps: Value(
              (data['intake_confidence_bps'] as num?)?.toInt(),
            ),
            costingSnapshotJson: Value(
              data['costing_snapshot_json'] as String?,
            ),
            version: Value(version),
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: Value(deletedAt),
            originDeviceId: origin,
          ),
        );
      case 'allocation_line':
        await into(allocationLines).insertOnConflictUpdate(
          AllocationLinesCompanion.insert(
            id: entityId,
            groupId: groupId,
            orderId: (data['order_id'] as String?) ?? '',
            memberId: (data['member_id'] as String?) ?? '',
            units: (data['units'] as num?)?.toInt() ?? 0,
            reasonTa: (data['reason_ta'] as String?) ?? '',
            reasonEn: (data['reason_en'] as String?) ?? '',
            allocationVersion:
                (data['allocation_version'] as num?)?.toInt() ?? 1,
            version: Value(version),
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: Value(deletedAt),
            originDeviceId: origin,
          ),
        );
      case 'progress_entry':
        // Append-only: insertOrIgnore only; never update or delete.
        await into(progressEntries).insert(
          ProgressEntriesCompanion.insert(
            id: entityId,
            groupId: groupId,
            orderId: (data['order_id'] as String?) ?? '',
            memberId: (data['member_id'] as String?) ?? '',
            workDate: (data['work_date'] as String?) ?? '',
            units: (data['units'] as num?)?.toInt() ?? 0,
            acceptedUnits: Value((data['accepted_units'] as num?)?.toInt()),
            channel: (data['channel'] as String?) ?? 'voice',
            transcript: Value(data['transcript'] as String?),
            sttConfidenceBps: Value(
              (data['stt_confidence_bps'] as num?)?.toInt(),
            ),
            reportedByProfileId:
                (data['reported_by_profile_id'] as String?) ?? '',
            version: Value(version),
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: Value(deletedAt),
            originDeviceId: origin,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      case 'ledger':
        await into(ledgers).insertOnConflictUpdate(
          LedgersCompanion.insert(
            id: entityId,
            groupId: groupId,
            orderId: (data['order_id'] as String?) ?? '',
            ruleVersion: (data['rule_version'] as num?)?.toInt() ?? 1,
            poolPaise: (data['pool_paise'] as num?)?.toInt() ?? 0,
            totalGrossPaise: (data['total_gross_paise'] as num?)?.toInt() ?? 0,
            totalNetPaise: (data['total_net_paise'] as num?)?.toInt() ?? 0,
            residualToFundPaise:
                (data['residual_to_fund_paise'] as num?)?.toInt() ?? 0,
            inputHash: (data['input_hash'] as String?) ?? '',
            deviceResultHash: (data['device_result_hash'] as String?) ?? '',
            serverResultHash: Value(data['server_result_hash'] as String?),
            verified: Value((data['verified'] as bool?) ?? false),
            status: (data['status'] as String?) ?? 'published',
            publishedAt: Value((data['published_at'] as num?)?.toInt()),
            disputeWindowEndsAt: Value(
              (data['dispute_window_ends_at'] as num?)?.toInt(),
            ),
            version: Value(version),
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: Value(deletedAt),
            originDeviceId: origin,
          ),
        );
      case 'ledger_line':
        // Append-only: insertOrIgnore only; never update or delete.
        await into(ledgerLines).insert(
          LedgerLinesCompanion.insert(
            id: entityId,
            groupId: groupId,
            ledgerId: (data['ledger_id'] as String?) ?? '',
            memberId: Value(data['member_id'] as String?),
            kind: (data['kind'] as String?) ?? 'base',
            units: Value((data['units'] as num?)?.toInt()),
            ratePaise: Value((data['rate_paise'] as num?)?.toInt()),
            amountPaise: (data['amount_paise'] as num?)?.toInt() ?? 0,
            explanationTa: (data['explanation_ta'] as String?) ?? '',
            explanationEn: (data['explanation_en'] as String?) ?? '',
            version: Value(version),
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: Value(deletedAt),
            originDeviceId: origin,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      case 'announcement':
        await into(announcements).insertOnConflictUpdate(
          AnnouncementsCompanion.insert(
            id: entityId,
            groupId: groupId,
            authorProfileId: (data['author_profile_id'] as String?) ?? '',
            textTa: (data['text_ta'] as String?) ?? '',
            textEn: (data['text_en'] as String?) ?? '',
            audioRef: Value(data['audio_ref'] as String?),
            version: Value(version),
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: Value(deletedAt),
            originDeviceId: origin,
          ),
        );
      case 'announcement_receipt':
        await into(announcementReceipts).insertOnConflictUpdate(
          AnnouncementReceiptsCompanion.insert(
            id: entityId,
            groupId: groupId,
            announcementId: (data['announcement_id'] as String?) ?? '',
            memberId: (data['member_id'] as String?) ?? '',
            deliveredAt: Value((data['delivered_at'] as num?)?.toInt()),
            heardAt: Value((data['heard_at'] as num?)?.toInt()),
            version: Value(version),
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: Value(deletedAt),
            originDeviceId: origin,
          ),
        );
      case 'delay_alert':
        await into(delayAlerts).insertOnConflictUpdate(
          DelayAlertsCompanion.insert(
            id: entityId,
            groupId: groupId,
            orderId: (data['order_id'] as String?) ?? '',
            memberId: Value(data['member_id'] as String?),
            forecastFinish: (data['forecast_finish'] as String?) ?? '',
            daysLate: (data['days_late'] as num?)?.toInt() ?? 0,
            severity: (data['severity'] as String?) ?? 'medium',
            status: (data['status'] as String?) ?? 'open',
            version: Value(version),
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: Value(deletedAt),
            originDeviceId: origin,
          ),
        );
      case 'dispute':
        await into(disputes).insertOnConflictUpdate(
          DisputesCompanion.insert(
            id: entityId,
            groupId: groupId,
            ledgerLineId: (data['ledger_line_id'] as String?) ?? '',
            raisedByMemberId: (data['raised_by_member_id'] as String?) ?? '',
            reasonCode: (data['reason_code'] as String?) ?? '',
            voiceTranscript: Value(data['voice_transcript'] as String?),
            claimedUnits: Value((data['claimed_units'] as num?)?.toInt()),
            status: (data['status'] as String?) ?? 'open',
            resolutionNote: Value(data['resolution_note'] as String?),
            resolvedBy: Value(data['resolved_by'] as String?),
            resolvedAt: Value((data['resolved_at'] as num?)?.toInt()),
            version: Value(version),
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: Value(deletedAt),
            originDeviceId: origin,
          ),
        );
    }
  }

  // Model registry DB gateway methods (`docs/06` §6)

  Future<ModelRegistryData?> getModelRegistryEntry(String name) => (select(
    modelRegistries,
  )..where((t) => t.name.equals(name))).getSingleOrNull();

  Future<List<ModelRegistryData>> listModelRegistryEntries() =>
      select(modelRegistries).get();

  Future<void> upsertModelRegistryEntry({
    required String name,
    required String kind,
    required String version,
    required String sha256,
    required String path,
    required int sizeBytes,
    required String status,
  }) => into(modelRegistries).insertOnConflictUpdate(
    ModelRegistriesCompanion.insert(
      name: name,
      kind: kind,
      version: version,
      sha256: sha256,
      path: path,
      sizeBytes: sizeBytes,
      status: status,
    ),
  );
}

/// Ensures Android resolves SQLite via the bundled SQLCipher library.
void ensureSqliteLibraryLoaded() {
  if (Platform.isAndroid) {
    open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
  }
}

/// Opens an encrypted SQLCipher Drift database (`docs/08`, `docs/16` §4).
Future<KuralviDatabase> openEncryptedKuralviDatabase({
  required File dbFile,
  required KeyStore keyStore,
  bool? isAndroidOverride,
}) async {
  final isAndroid = isAndroidOverride ?? Platform.isAndroid;
  if (isAndroid) {
    open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
  }
  final hexKey = await DatabaseKeyProvider.getOrCreateKey(keyStore);
  final db = NativeDatabase(
    dbFile,
    setup: (rawDb) {
      rawDb
        ..execute("PRAGMA key = \"x'$hexKey'\";")
        ..execute('PRAGMA synchronous = FULL;')
        ..execute('PRAGMA foreign_keys = ON;');
    },
  );
  return KuralviDatabase(db);
}
