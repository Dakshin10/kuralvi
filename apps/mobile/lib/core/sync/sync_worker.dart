import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/oplog/uuidv7.dart';
import 'package:kuralvi_mobile/core/sync/conflict_handler.dart';
import 'package:workmanager/workmanager.dart';

const String kuralviPeriodicSyncUniqueName = 'kuralvi-periodic-sync';
const String kuralviPeriodicSyncTaskName = 'kuralviPeriodicSync';
const int kMaxBatchOps = 200;
const int kMaxBatchBytes = 512 * 1024;
const int kDefaultPoisonThreshold = 5;
const Set<String> _appendOnlyEntities = <String>{
  'progress_entry',
  'ledger_line',
};

typedef BackgroundSyncRunner = Future<bool> Function();

BackgroundSyncRunner? _registeredBackgroundRunner;

void setBackgroundSyncRunner(BackgroundSyncRunner? runner) {
  _registeredBackgroundRunner = runner;
}

@pragma('vm:entry-point')
void kuralviWorkmanagerDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    final runner = _registeredBackgroundRunner;
    if (runner == null) return true;
    return runner();
  });
}

/// Snapshot of local op counts and overall device sync state (`docs/09` §2).
final class SyncStateSummary {
  const SyncStateSummary({
    required this.savedLocallyCount,
    required this.queuedCount,
    required this.syncedCount,
    required this.deliveredCount,
    required this.rejectedCount,
    required this.conflictCount,
    required this.worstState,
    required this.oldestUnsyncedAgeSeconds,
    this.lastSuccessAtMs,
  });

  final int savedLocallyCount;
  final int queuedCount;
  final int syncedCount;
  final int deliveredCount;
  final int rejectedCount;
  final int conflictCount;
  final SyncState worstState;
  final int oldestUnsyncedAgeSeconds;
  final int? lastSuccessAtMs;
}

/// Summary returned after one push -> pull -> ack sync cycle.
final class SyncCycleReport {
  const SyncCycleReport({
    this.pushedOps = 0,
    this.appliedOps = 0,
    this.duplicateOps = 0,
    this.staleOps = 0,
    this.rejectedOps = 0,
    this.pulledChanges = 0,
    this.ackedReceipts = 0,
    this.skippedOffline = false,
    this.deferredRetry = false,
    this.nextRetryDelay,
    this.error,
  });

  final int pushedOps;
  final int appliedOps;
  final int duplicateOps;
  final int staleOps;
  final int rejectedOps;
  final int pulledChanges;
  final int ackedReceipts;
  final bool skippedOffline;
  final bool deferredRetry;
  final Duration? nextRetryDelay;
  final Object? error;
}

typedef PullNotificationHook =
    void Function(
      List<({String entity, String entityId, int version})> pulledEntities,
    );

/// Offline-first sync engine orchestrating push -> pull -> ack (`docs/09` §3).
final class SyncWorker {
  SyncWorker({
    required KuralviDatabase db,
    required SyncApiGateway api,
    required String deviceId,
    ConflictHandler? conflictHandler,
    Future<bool> Function()? isOnlineCheck,
    Stream<bool>? onlineStream,
    bool enableConnectivityListener = false,
    bool scheduleRetryTimers = false,
    DateTime Function()? nowProvider,
    Random? random,
    int poisonThreshold = kDefaultPoisonThreshold,
    PullNotificationHook? onPullCompleted,
  }) : _db = db,
       _api = api,
       _deviceId = deviceId,
       _ownsConflictHandler = conflictHandler == null,
       _conflictHandler = conflictHandler ?? InMemoryConflictHandler(),
       _isOnlineCheck = isOnlineCheck ?? _defaultIsOnlineCheck,
       _onlineStream = onlineStream,
       _enableConnectivityListener = enableConnectivityListener,
       _scheduleRetryTimers = scheduleRetryTimers,
       _nowProvider = nowProvider ?? DateTime.now,
       _random = random ?? Random(),
       _poisonThreshold = poisonThreshold,
       _onPullCompleted = onPullCompleted {
    _stateSubscription = _db.watchAllOpLogs().listen((_) {
      unawaited(refreshState());
    });
  }

  final KuralviDatabase _db;
  final SyncApiGateway _api;
  final String _deviceId;
  final bool _ownsConflictHandler;
  final ConflictHandler _conflictHandler;
  final Future<bool> Function() _isOnlineCheck;
  final Stream<bool>? _onlineStream;
  final bool _enableConnectivityListener;
  final bool _scheduleRetryTimers;
  final DateTime Function() _nowProvider;
  final Random _random;
  final int _poisonThreshold;
  final PullNotificationHook? _onPullCompleted;

  final StreamController<SyncStateSummary> _stateController =
      StreamController<SyncStateSummary>.broadcast();

  StreamSubscription<List<OpLogData>>? _stateSubscription;
  StreamSubscription<bool>? _onlineSubscription;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _retryTimer;
  Completer<SyncCycleReport>? _activeCycle;
  Completer<SyncCycleReport>? _nextCycleCompleter;
  bool _rerunRequested = false;
  bool _disposed = false;
  int _consecutiveFailures = 0;

  ConflictHandler get conflictHandler => _conflictHandler;

  Stream<SyncStateSummary> get stateStream => _stateController.stream;

  int get consecutiveFailures => _consecutiveFailures;

  static Future<bool> _defaultIsOnlineCheck() async {
    final results = await Connectivity().checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }

  /// Computes bounded exponential backoff (`2 s -> 5 min`) with `+/- 20%` jitter.
  static Duration calculateBackoff(int consecutiveFailures, {Random? random}) {
    if (consecutiveFailures <= 0) {
      return Duration.zero;
    }
    const baseMs = 2000;
    const maxMs = 300000;
    final shift = min(consecutiveFailures - 1, 10);
    final rawMs = min(maxMs, baseMs * (1 << shift));
    final jitterFactor = 0.8 + ((random ?? Random()).nextDouble() * 0.4);
    final jitteredMs = (rawMs * jitterFactor).round();
    return Duration(milliseconds: jitteredMs);
  }

  /// Registers periodic background sync every 15 minutes (`docs/09` §3).
  static Future<void> registerPeriodicBackgroundSync({
    Workmanager? workmanager,
    bool registerDispatcher = true,
  }) async {
    final wm = workmanager ?? Workmanager();
    if (registerDispatcher) {
      await wm.initialize(kuralviWorkmanagerDispatcher);
    }
    await wm.registerPeriodicTask(
      kuralviPeriodicSyncUniqueName,
      kuralviPeriodicSyncTaskName,
      frequency: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }

  Future<void> start() async {
    await refreshState();
    if (_onlineStream != null) {
      await _onlineSubscription?.cancel();
      _onlineSubscription = _onlineStream.listen((online) {
        if (online) {
          unawaited(syncNow(reason: 'connectivity'));
        }
      });
    } else if (_enableConnectivityListener) {
      await _connectivitySubscription?.cancel();
      _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
        results,
      ) {
        final online = results.any((r) => r != ConnectivityResult.none);
        if (online) {
          unawaited(syncNow(reason: 'connectivity'));
        }
      });
    }
    await syncNow(reason: 'start');
  }

  Future<SyncCycleReport> onAppOpened() => syncNow(reason: 'app_open');

  void onOpCommitted() {
    if (_disposed) return;
    unawaited(refreshState());
    unawaited(syncNow(reason: 'op_committed'));
  }

  Future<SyncCycleReport> syncNow({String reason = 'manual'}) async {
    if (_disposed) {
      return const SyncCycleReport(skippedOffline: true);
    }
    final active = _activeCycle;
    if (active != null) {
      _rerunRequested = true;
      final next = _nextCycleCompleter ??= Completer<SyncCycleReport>();
      return next.future;
    }

    late SyncCycleReport lastReport;
    Completer<SyncCycleReport>? nextCompleter;
    do {
      _rerunRequested = false;
      final completer = nextCompleter ?? Completer<SyncCycleReport>();
      nextCompleter = null;
      _activeCycle = completer;
      try {
        lastReport = await _runCycle(reason: reason);
        if (!completer.isCompleted) {
          completer.complete(lastReport);
        }
      } catch (e, st) {
        if (!completer.isCompleted) {
          completer.completeError(e, st);
        }
        rethrow;
      } finally {
        _activeCycle = null;
        nextCompleter = _nextCycleCompleter;
        _nextCycleCompleter = null;
      }
    } while (_rerunRequested && !_disposed);

    if (nextCompleter != null && !nextCompleter.isCompleted) {
      nextCompleter.complete(const SyncCycleReport(skippedOffline: true));
    }

    return lastReport;
  }

  Future<SyncCycleReport> _runCycle({required String reason}) async {
    final online = await _isOnlineCheck();
    if (!online) {
      await _recordQueueMetrics(lastSuccessAtMs: null);
      await refreshState();
      return const SyncCycleReport(skippedOffline: true);
    }

    _retryTimer?.cancel();
    var pushed = 0;
    var applied = 0;
    var duplicate = 0;
    var stale = 0;
    var rejected = 0;
    var pulled = 0;
    var acked = 0;

    try {
      // 1. Push oldest <= 200 pending ops
      final pending = await _db.getPendingOps();
      if (pending.isNotEmpty) {
        await _db.markOpsQueued(pending.map((e) => e.opId).toList());
        await refreshState();

        final batchOps = await _buildSizedPushBatch(pending);
        pushed = batchOps.length;
        final opById = <String, OpLogData>{
          for (final op in pending.take(batchOps.length)) op.opId: op,
        };

        final pushResp = await _api.push(
          SyncPushRequest(deviceId: _deviceId, ops: batchOps),
        );

        for (final result in pushResp.results) {
          final localOp = opById[result.opId];
          if (localOp == null) continue;
          switch (result.status) {
            case SyncOpApplyStatus.applied:
              await _db.markOpSynced(
                opId: result.opId,
                serverSeq: result.serverSeq,
              );
              applied += 1;
            case SyncOpApplyStatus.duplicate:
              await _db.markOpSynced(
                opId: result.opId,
                serverSeq: result.serverSeq,
              );
              duplicate += 1;
            case SyncOpApplyStatus.staleVersion:
              stale += 1;
              await _db.markOpConflict(
                result.opId,
                result.message ?? result.errorCode ?? 'STALE_VERSION',
              );
              final localMap = Map<String, Object?>.unmodifiable(
                jsonDecode(localOp.payloadJson) as Map<String, dynamic>,
              );
              await _conflictHandler.recordConflict(
                SyncConflict(
                  opId: localOp.opId,
                  entity: localOp.entity,
                  entityId: localOp.entityId,
                  source: SyncConflictSource.pushStaleVersion,
                  localVersion: localOp.baseVersion,
                  serverVersion:
                      result.currentVersion ?? (localOp.baseVersion + 1),
                  localData: localMap,
                  serverData: result.currentData ?? const <String, Object?>{},
                  detectedAtMs: _nowMs(),
                ),
              );
            case SyncOpApplyStatus.rejected:
              rejected += 1;
              final nextAttempts = localOp.attempts + 1;
              final nextState = nextAttempts >= _poisonThreshold
                  ? 'rejected'
                  : 'queued';
              await _db.markOpAttemptFailed(
                opId: localOp.opId,
                attempts: nextAttempts,
                state: nextState,
                error: result.errorCode ?? result.message ?? 'REJECTED',
              );
          }
        }
        await _db.saveSyncCursor(
          lastPullSeq: (await _db.getSyncCursor())?.lastPullSeq ?? 0,
          lastPushAt: _nowMs(),
        );
      }

      // 2. Pull monotonic server changes since cursor
      var cursor = (await _db.getSyncCursor())?.lastPullSeq ?? 0;
      var hasMore = true;
      var pages = 0;
      final pulledForNotif =
          <({String entity, String entityId, int version})>[];
      while (hasMore && pages < 50) {
        pages += 1;
        final pullResp = await _api.pull(cursor: cursor);
        final pendingKeys = await _db.getPendingEntityKeys();

        for (final change in pullResp.changes) {
          final key = (change.entity, change.entityId);
          final hasLocalUnsynced = pendingKeys.contains(key);
          if (hasLocalUnsynced &&
              !_appendOnlyEntities.contains(change.entity)) {
            final localOp = await _db.findLatestUnsyncedOpForEntity(
              change.entity,
              change.entityId,
            );
            final localSnapshot = await _db.getLocalEntitySnapshot(
              change.entity,
              change.entityId,
            );
            await _conflictHandler.recordConflict(
              SyncConflict(
                opId: localOp?.opId,
                entity: change.entity,
                entityId: change.entityId,
                source: SyncConflictSource.pullDeferred,
                localVersion:
                    (localSnapshot?['version'] as int?) ??
                    ((localOp?.baseVersion ?? 0) + 1),
                serverVersion: change.version,
                localData: localSnapshot ?? const <String, Object?>{},
                serverData: change.data,
                detectedAtMs: _nowMs(),
              ),
            );
            continue;
          }
          await _db.applyPulledEntity(
            entity: change.entity,
            entityId: change.entityId,
            version: change.version,
            data: change.data,
            deleted: change.deleted,
          );
          pulled += 1;
          pulledForNotif.add((
            entity: change.entity,
            entityId: change.entityId,
            version: change.version,
          ));
        }

        cursor = pullResp.nextCursor;
        hasMore = pullResp.hasMore;
        await _db.saveSyncCursor(lastPullSeq: cursor, lastPullAt: _nowMs());
      }
      _onPullCompleted?.call(pulledForNotif);

      // 3. Deliver acks for unacknowledged receipts
      final undelivered = await _db.getUndeliveredReceipts();
      if (undelivered.isNotEmpty) {
        final nowMs = _nowMs();
        final ackResp = await _api.ack(
          SyncAckRequest(
            deviceId: _deviceId,
            cursor: cursor,
            acks: undelivered
                .map(
                  (r) => SyncAckItem(
                    entity: 'announcement_receipt',
                    entityId: r.id,
                    deliveredAt: nowMs,
                  ),
                )
                .toList(growable: false),
          ),
        );
        acked = ackResp.acked;
        for (final receipt in undelivered) {
          await _db.markAnnouncementReceiptDelivered(receipt.id, nowMs);
        }
      }

      _consecutiveFailures = 0;
      await _recordQueueMetrics(lastSuccessAtMs: _nowMs());
      await refreshState();
      return SyncCycleReport(
        pushedOps: pushed,
        appliedOps: applied,
        duplicateOps: duplicate,
        staleOps: stale,
        rejectedOps: rejected,
        pulledChanges: pulled,
        ackedReceipts: acked,
      );
    } on ApiError catch (err) {
      if (!err.retryable) {
        await _recordQueueMetrics(lastSuccessAtMs: null);
        await refreshState();
        return SyncCycleReport(
          pushedOps: pushed,
          appliedOps: applied,
          error: err,
        );
      }
      return _handleTransientFailure(err, pushed: pushed, applied: applied);
    } on Object catch (err) {
      return _handleTransientFailure(err, pushed: pushed, applied: applied);
    }
  }

  Future<SyncCycleReport> _handleTransientFailure(
    Object err, {
    required int pushed,
    required int applied,
  }) async {
    _consecutiveFailures += 1;
    final delay = calculateBackoff(_consecutiveFailures, random: _random);
    if (_scheduleRetryTimers && !_disposed) {
      _retryTimer?.cancel();
      _retryTimer = Timer(delay, () {
        unawaited(syncNow(reason: 'backoff_retry'));
      });
    }
    await _recordQueueMetrics(lastSuccessAtMs: null);
    await refreshState();
    return SyncCycleReport(
      pushedOps: pushed,
      appliedOps: applied,
      deferredRetry: true,
      nextRetryDelay: delay,
      error: err,
    );
  }

  Future<List<SyncPushOp>> _buildSizedPushBatch(List<OpLogData> ops) async {
    final result = <SyncPushOp>[];
    var totalBytes = 40;
    for (final op in ops) {
      final payload = await _db.enrichOpPayload(op);
      final pushOp = SyncPushOp(
        opId: op.opId,
        entity: op.entity,
        entityId: op.entityId,
        baseVersion: op.baseVersion,
        opType: op.opType,
        payload: payload,
        createdAt: op.createdAt,
      );
      final encodedLen = utf8.encode(jsonEncode(pushOp.toJson())).length + 2;
      if (result.isNotEmpty && totalBytes + encodedLen > kMaxBatchBytes) {
        break;
      }
      result.add(pushOp);
      totalBytes += encodedLen;
    }
    return result;
  }

  /// Resolves a surfaced L14 conflict (`acceptServer` or `keepLocal`).
  Future<void> resolveConflict({
    required String entity,
    required String entityId,
    required ConflictResolution resolution,
  }) async {
    final matching = _conflictHandler.pendingConflicts.where(
      (c) => c.entity == entity && c.entityId == entityId,
    );
    if (matching.isEmpty) return;
    final conflict = matching.first;

    switch (resolution) {
      case ConflictResolution.acceptServer:
        await _db.applyPulledEntity(
          entity: entity,
          entityId: entityId,
          version: conflict.serverVersion,
          data: conflict.serverData,
          deleted: false,
        );
        await _db.markEntityOpsSuperseded(entity, entityId);
        await _conflictHandler.clearConflict(entity, entityId);
      case ConflictResolution.keepLocal:
        final opId =
            conflict.opId ??
            (await _db.findLatestUnsyncedOpForEntity(entity, entityId))?.opId;
        if (opId != null) {
          await _db.supersedeAndRequeueOp(
            oldOpId: opId,
            newOpId: UuidV7.generate(now: _nowProvider()),
            newBaseVersion: conflict.serverVersion,
            createdAt: _nowMs(),
          );
        }
        await _conflictHandler.clearConflict(entity, entityId);
    }
    await refreshState();
  }

  Future<SyncStateSummary> refreshState() async {
    if (_disposed) {
      return const SyncStateSummary(
        savedLocallyCount: 0,
        queuedCount: 0,
        syncedCount: 0,
        deliveredCount: 0,
        rejectedCount: 0,
        conflictCount: 0,
        worstState: SyncState.delivered,
        oldestUnsyncedAgeSeconds: 0,
      );
    }
    final ops = await _db.getAllOps();
    if (_disposed) {
      return const SyncStateSummary(
        savedLocallyCount: 0,
        queuedCount: 0,
        syncedCount: 0,
        deliveredCount: 0,
        rejectedCount: 0,
        conflictCount: 0,
        worstState: SyncState.delivered,
        oldestUnsyncedAgeSeconds: 0,
      );
    }
    final cursor = await _db.getSyncCursor();
    final undelivered = await _db.getUndeliveredReceipts();
    final nowMs = _nowMs();

    var savedLocally = 0;
    var queued = 0;
    var synced = 0;
    var delivered = 0;
    var rejected = 0;
    var conflict = 0;
    int? oldestUnsyncedMs;

    for (final op in ops) {
      switch (op.state) {
        case 'savedLocally':
          savedLocally += 1;
          oldestUnsyncedMs = oldestUnsyncedMs == null
              ? op.createdAt
              : min(oldestUnsyncedMs, op.createdAt);
        case 'queued':
          queued += 1;
          oldestUnsyncedMs = oldestUnsyncedMs == null
              ? op.createdAt
              : min(oldestUnsyncedMs, op.createdAt);
        case 'synced':
          synced += 1;
        case 'delivered':
          delivered += 1;
        case 'rejected':
          rejected += 1;
        case 'conflict':
          conflict += 1;
      }
    }

    final SyncState worst;
    if (savedLocally > 0) {
      worst = SyncState.savedLocally;
    } else if (queued > 0) {
      worst = SyncState.queued;
    } else if (undelivered.isNotEmpty) {
      worst = SyncState.synced;
    } else {
      worst = SyncState.delivered;
    }

    final oldestAgeS = oldestUnsyncedMs == null
        ? 0
        : max(0, (nowMs - oldestUnsyncedMs) ~/ 1000);

    final summary = SyncStateSummary(
      savedLocallyCount: savedLocally,
      queuedCount: queued,
      syncedCount: synced,
      deliveredCount: delivered,
      rejectedCount: rejected,
      conflictCount: conflict,
      worstState: worst,
      oldestUnsyncedAgeSeconds: oldestAgeS,
      lastSuccessAtMs: cursor?.lastPullAt ?? cursor?.lastPushAt,
    );

    if (!_disposed && !_stateController.isClosed) {
      _stateController.add(summary);
    }
    return summary;
  }

  Future<void> _recordQueueMetrics({required int? lastSuccessAtMs}) async {
    if (_disposed) return;
    final ops = await _db.getAllOps();
    if (_disposed) return;
    final nowMs = _nowMs();
    var unsynced = 0;
    int? oldestMs;
    for (final op in ops) {
      if (op.state == 'savedLocally' || op.state == 'queued') {
        unsynced += 1;
        oldestMs = oldestMs == null
            ? op.createdAt
            : min(oldestMs, op.createdAt);
      }
    }
    final ageSeconds = oldestMs == null
        ? 0
        : max(0, (nowMs - oldestMs) ~/ 1000);

    await _db.insertLocalMetric(
      id: UuidV7.generate(now: _nowProvider()),
      ts: nowMs,
      name: 'sync.queue_depth',
      valueMilli: unsynced * 1000,
      tags: <String, Object?>{'device_id': _deviceId},
    );
    await _db.insertLocalMetric(
      id: UuidV7.generate(now: _nowProvider()),
      ts: nowMs,
      name: 'sync.oldest_unsynced_age_s',
      valueMilli: ageSeconds * 1000,
      tags: <String, Object?>{'device_id': _deviceId},
    );
    if (lastSuccessAtMs != null) {
      await _db.insertLocalMetric(
        id: UuidV7.generate(now: _nowProvider()),
        ts: nowMs,
        name: 'sync.last_success_at',
        valueMilli: lastSuccessAtMs,
        tags: <String, Object?>{'device_id': _deviceId},
      );
    }
  }

  int _nowMs() => _nowProvider().toUtc().millisecondsSinceEpoch;

  Future<void> dispose() async {
    _disposed = true;
    _retryTimer?.cancel();
    await _stateSubscription?.cancel();
    await _onlineSubscription?.cancel();
    await _connectivitySubscription?.cancel();
    final active = _activeCycle;
    if (active != null) {
      try {
        await active.future;
      } on Object catch (_) {}
    }
    final queued = _nextCycleCompleter;
    if (queued != null && !queued.isCompleted) {
      queued.complete(const SyncCycleReport(skippedOffline: true));
    }
    await _stateController.close();
    if (_ownsConflictHandler && _conflictHandler is InMemoryConflictHandler) {
      await _conflictHandler.dispose();
    }
  }
}
