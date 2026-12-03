import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/oplog/op_writer.dart';
import 'package:kuralvi_mobile/core/sync/conflict_handler.dart';
import 'package:kuralvi_mobile/core/sync/sync_worker.dart';

final class _FakeSyncServerAdapter implements HttpClientAdapter {
  _FakeSyncServerAdapter({this.roleByToken = const <String, String>{}});

  final Map<String, String> roleByToken;
  final Map<String, Map<String, Object?>> appliedOps =
      <String, Map<String, Object?>>{};
  final List<Map<String, Object?>> changeLog = <Map<String, Object?>>[];
  final Map<String, Map<String, Object?>> entities =
      <String, Map<String, Object?>>{};
  final Set<String> forceRejectEntities = <String>{};
  final Set<String> ackedReceipts = <String>{};

  bool failPushNetwork = false;
  bool failPullOnce = false;
  int nextSeq = 1;
  int progressEntryCount = 0;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/v1/sync/push') {
      if (failPushNetwork) {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          message: 'Simulated airplane mode / socket drop',
        );
      }
      final body = options.data! as Map<String, dynamic>;
      final ops = (body['ops'] as List<dynamic>).cast<Map<String, dynamic>>();
      final results = <Map<String, Object?>>[];

      for (final op in ops) {
        final opId = op['op_id'] as String;
        final entity = op['entity'] as String;
        final entityId = op['entity_id'] as String;
        final baseVer = (op['base_version'] as num).toInt();
        final opType = op['op_type'] as String;
        final payload =
            (op['payload'] as Map<String, dynamic>).cast<String, Object?>();

        if (appliedOps.containsKey(opId)) {
          final prev = appliedOps[opId]!;
          results.add(<String, Object?>{
            'op_id': opId,
            'status': 'duplicate',
            'server_seq': prev['server_seq'],
            'new_version': prev['new_version'],
          });
          continue;
        }

        if (forceRejectEntities.contains(entity)) {
          results.add(<String, Object?>{
            'op_id': opId,
            'status': 'rejected',
            'error_code': 'FORBIDDEN',
            'message': 'Rejected by server policy',
          });
          continue;
        }

        final key = '$entity:$entityId';
        final current = entities[key];
        final isCommutative = entity == 'progress_entry';

        if (!isCommutative && opType == 'create' && current != null) {
          results.add(<String, Object?>{
            'op_id': opId,
            'status': 'stale_version',
            'error_code': 'STALE_VERSION',
            'current_version': current['version'],
            'current_data': current['data'],
          });
          continue;
        }

        if (!isCommutative &&
            opType != 'create' &&
            current != null &&
            current['version'] != baseVer) {
          results.add(<String, Object?>{
            'op_id': opId,
            'status': 'stale_version',
            'error_code': 'STALE_VERSION',
            'current_version': current['version'],
            'current_data': current['data'],
          });
          continue;
        }

        final newVer =
            isCommutative || current == null
                ? 1
                : (current['version']! as int) + 1;
        final mergedData = <String, Object?>{
          if (current != null)
            ...(current['data']! as Map<String, Object?>),
          ...payload,
          'id': entityId,
          'group_id': (payload['group_id'] as String?) ?? 'grp_mullai',
          'version': newVer,
        };
        entities[key] = <String, Object?>{
          'version': newVer,
          'data': mergedData,
        };
        if (isCommutative) {
          progressEntryCount += 1;
        }

        final seq = nextSeq++;
        final owner =
            entity == 'progress_entry'
                ? mergedData['member_id'] as String?
                : null;
        changeLog.add(<String, Object?>{
          'server_seq': seq,
          'entity': entity,
          'entity_id': entityId,
          'owner_member_id': owner,
          'version': newVer,
          'data': mergedData,
          'deleted': opType == 'delete',
        });
        appliedOps[opId] = <String, Object?>{
          'server_seq': seq,
          'new_version': newVer,
        };
        results.add(<String, Object?>{
          'op_id': opId,
          'status': 'applied',
          'server_seq': seq,
          'new_version': newVer,
        });
      }

      return _jsonResponse(200, <String, Object?>{
        'results': results,
        'server_time_ms': 1700000000000,
      });
    }

    if (options.path == '/v1/sync/pull') {
      if (failPullOnce) {
        failPullOnce = false;
        return _jsonResponse(503, <String, Object?>{
          'error': <String, Object?>{
            'code': 'SERVER_UNAVAILABLE',
            'message': 'Temporary outage',
            'message_ta': 'தற்காலிக சர்வர் கோளாறு',
            'retryable': true,
          },
        });
      }
      final cursor = (options.queryParameters['cursor'] as num).toInt();
      final authHeader = options.headers['Authorization'] as String?;
      final token = authHeader?.replaceFirst('Bearer ', '');
      final memberOnlyId = roleByToken[token];

      final matched = changeLog
          .where((c) => (c['server_seq']! as int) > cursor)
          .where((c) {
            if (memberOnlyId == null) return true;
            final owner = c['owner_member_id'] as String?;
            return owner == null || owner == memberOnlyId;
          })
          .map(
            (c) => <String, Object?>{
              'server_seq': c['server_seq'],
              'entity': c['entity'],
              'entity_id': c['entity_id'],
              'version': c['version'],
              'data': c['data'],
              'deleted': c['deleted'],
            },
          )
          .toList(growable: false);

      final tailSeq = changeLog.isEmpty
          ? cursor
          : (changeLog.last['server_seq']! as int);
      return _jsonResponse(200, <String, Object?>{
        'changes': matched,
        'next_cursor': tailSeq,
        'has_more': false,
        'server_time_ms': 1700000000000,
      });
    }

    if (options.path == '/v1/sync/ack') {
      final body = options.data! as Map<String, dynamic>;
      final acks = (body['acks'] as List<dynamic>).cast<Map<String, dynamic>>();
      for (final a in acks) {
        ackedReceipts.add(a['entity_id'] as String);
      }
      return _jsonResponse(200, <String, Object?>{
        'acked': acks.length,
        'server_time_ms': 1700000000000,
      });
    }

    return _jsonResponse(404, <String, Object?>{});
  }

  static ResponseBody _jsonResponse(int code, Map<String, Object?> body) =>
      ResponseBody.fromString(
        jsonEncode(body),
        code,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>['application/json'],
        },
      );
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  test('exponential backoff spans 2s to 5m with +/-20% jitter', () {
    final minRand = Random(0);
    final delays = List<Duration>.generate(
      30,
      (_) => SyncWorker.calculateBackoff(1, random: minRand),
    );
    expect(
      delays.every(
        (d) => d.inMilliseconds >= 1600 && d.inMilliseconds <= 2400,
      ),
      isTrue,
    );

    final second = List<Duration>.generate(
      20,
      (_) => SyncWorker.calculateBackoff(2, random: minRand),
    );
    expect(
      second.every(
        (d) => d.inMilliseconds >= 3200 && d.inMilliseconds <= 4800,
      ),
      isTrue,
    );

    final capped = List<Duration>.generate(
      20,
      (_) => SyncWorker.calculateBackoff(20, random: minRand),
    );
    expect(
      capped.every(
        (d) => d.inMilliseconds >= 240000 && d.inMilliseconds <= 360000,
      ),
      isTrue,
    );
  });

  test(
    'offline queue -> reconnect sync across 2 devices, replay idempotency, '
    'mid-sync interruption, and metrics',
    () async {
      final server = _FakeSyncServerAdapter(
        roleByToken: <String, String>{'tok_meena': 'mem_meena'},
      );
      final db1 = KuralviDatabase.forTesting(NativeDatabase.memory());
      final db2 = KuralviDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async {
        await db1.close();
        await db2.close();
      });

      var isOnline = false;
      final onlineController = StreamController<bool>.broadcast();
      addTearDown(onlineController.close);

      late final SyncWorker worker1;
      late final SyncWorker worker2;
      worker1 = SyncWorker(
        db: db1,
        api: DioSyncApiClient(
          baseUrl: 'https://sync.test',
          accessTokenProvider: () => 'tok_meena',
          httpClientAdapter: server,
        ),
        deviceId: 'dev_meena',
        isOnlineCheck: () async => isOnline,
        onlineStream: onlineController.stream,
      );
      worker2 = SyncWorker(
        db: db2,
        api: DioSyncApiClient(
          baseUrl: 'https://sync.test',
          accessTokenProvider: () => 'tok_kavitha',
          httpClientAdapter: server,
        ),
        deviceId: 'dev_kavitha',
        isOnlineCheck: () async => isOnline,
      );
      addTearDown(() async {
        await worker1.dispose();
        await worker2.dispose();
      });

      final writer1 = OpWriter(
        db: db1,
        deviceId: 'dev_meena',
        onOpCommitted: worker1.onOpCommitted,
      );
      final writer2 = OpWriter(
        db: db2,
        deviceId: 'dev_kavitha',
        onOpCommitted: worker2.onOpCommitted,
      );

      await worker1.start();

      // Airplane mode: writes stay savedLocally and are never dropped
      final orderId = await writer2.createOrder(
        profileId: 'mem_kavitha',
        groupId: 'grp_mullai',
        productName: 'Tote Bags',
        productNameTa: 'துணிப் பைகள்',
        quantity: 100,
        orderValuePaise: 1000000,
        deadline: '2026-12-20',
        status: 'confirmed',
        intakeChannel: 'voice',
      );
      await writer1.appendProgressEntry(
        profileId: 'mem_meena',
        groupId: 'grp_mullai',
        orderId: orderId,
        memberId: 'mem_meena',
        workDate: '2026-12-03',
        units: 10,
        channel: 'voice',
        reportedByProfileId: 'mem_meena',
      );
      await writer2.appendProgressEntry(
        profileId: 'mem_kavitha',
        groupId: 'grp_mullai',
        orderId: orderId,
        memberId: 'mem_revathi',
        workDate: '2026-12-03',
        units: 12,
        channel: 'voice',
        reportedByProfileId: 'mem_kavitha',
      );

      final offlineSummary = await worker1.refreshState();
      expect(offlineSummary.savedLocallyCount, 1);
      expect(offlineSummary.worstState, SyncState.savedLocally);

      // Drain any background offline opCommitted cycle before reconnecting
      await worker1.syncNow();
      await worker2.syncNow();

      // Reconnect + simulate app killed/503 mid-sync
      // (after push succeeds, before pull completes)
      isOnline = true;
      server.failPullOnce = true;
      final interrupted = await worker2.syncNow();
      expect(interrupted.deferredRetry, isTrue);
      expect(interrupted.nextRetryDelay, isNotNull);

      // Next sync recovers cleanly and replays idempotently if needed
      final recovered = await worker2.syncNow();
      expect(recovered.error, isNull);

      onlineController.add(true);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await worker1.syncNow();

      // Replay raw push for Meena's already-synced op_id -> 0 server dups
      final meenaOp = (await db1.getAllOps()).single;
      final replayResp = await DioSyncApiClient(
        baseUrl: 'https://sync.test',
        accessTokenProvider: () => 'tok_meena',
        httpClientAdapter: server,
      ).push(
        SyncPushRequest(
          deviceId: 'dev_meena',
          ops: <SyncPushOp>[
            SyncPushOp(
              opId: meenaOp.opId,
              entity: meenaOp.entity,
              entityId: meenaOp.entityId,
              baseVersion: meenaOp.baseVersion,
              opType: meenaOp.opType,
              payload: await db1.enrichOpPayload(meenaOp),
              createdAt: meenaOp.createdAt,
            ),
          ],
        ),
      );
      expect(replayResp.results.single.status, SyncOpApplyStatus.duplicate);
      expect(server.progressEntryCount, 2);

      // Role-scoped pull: Meena sees shared Order + only Meena's progress
      expect(await db1.getOrderById(orderId), isNotNull);
      final meenaSeenProgress = await db1.getProgressEntriesForOrder(orderId);
      expect(meenaSeenProgress.map((p) => p.memberId).toList(), <String>[
        'mem_meena',
      ]);

      // Metrics persisted to local_metrics
      final depthMetrics = await db1.getLocalMetricsByName('sync.queue_depth');
      final lastOkMetrics =
          await db1.getLocalMetricsByName('sync.last_success_at');
      expect(depthMetrics, isNotEmpty);
      expect(depthMetrics.last.valueMilli, 0);
      expect(lastOkMetrics, isNotEmpty);
    },
  );

  test(
    'poison op after 5 non-stale rejections moves to rejected without drop',
    () async {
      final server = _FakeSyncServerAdapter()
        ..forceRejectEntities.add('announcement');
      final db = KuralviDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final worker = SyncWorker(
        db: db,
        api: DioSyncApiClient(
          baseUrl: 'https://sync.test',
          httpClientAdapter: server,
        ),
        deviceId: 'dev_poison',
        isOnlineCheck: () async => true,
      );
      addTearDown(worker.dispose);

      final writer = OpWriter(db: db, deviceId: 'dev_poison');
      await writer.createAnnouncement(
        profileId: 'mem_meena',
        groupId: 'grp_mullai',
        textTa: 'சோதனை',
        textEn: 'Poison test',
      );

      for (var attempt = 1; attempt <= 4; attempt += 1) {
        final report = await worker.syncNow();
        expect(report.rejectedOps, 1);
        expect(await db.getRejectedOps(), isEmpty);
      }

      // 5th non-stale rejection moves the op to rejected list (never dropped)
      final fifth = await worker.syncNow();
      expect(fifth.rejectedOps, 1);
      final rejected = await db.getRejectedOps();
      expect(rejected, hasLength(1));
      expect(rejected.single.attempts, 5);
      expect(rejected.single.lastError, 'FORBIDDEN');

      final pendingAfter = await db.getPendingOps();
      expect(pendingAfter, isEmpty);
    },
  );

  test(
    'STALE_VERSION push conflict, pull deferral, L14 choice, delivered ack',
    () async {
      final server = _FakeSyncServerAdapter();
      final db1 = KuralviDatabase.forTesting(NativeDatabase.memory());
      final db2 = KuralviDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async {
        await db1.close();
        await db2.close();
      });

      final conflicts = InMemoryConflictHandler();
      addTearDown(conflicts.dispose);

      final worker1 = SyncWorker(
        db: db1,
        api: DioSyncApiClient(
          baseUrl: 'https://sync.test',
          httpClientAdapter: server,
        ),
        deviceId: 'dev_1',
        isOnlineCheck: () async => true,
      );
      final worker2 = SyncWorker(
        db: db2,
        api: DioSyncApiClient(
          baseUrl: 'https://sync.test',
          httpClientAdapter: server,
        ),
        deviceId: 'dev_2',
        conflictHandler: conflicts,
        isOnlineCheck: () async => true,
      );
      addTearDown(() async {
        await worker1.dispose();
        await worker2.dispose();
      });

      final writer1 = OpWriter(db: db1, deviceId: 'dev_1');
      final writer2 = OpWriter(db: db2, deviceId: 'dev_2');

      // Device 1 creates order v1 & syncs to Device 2
      final orderId = await writer1.createOrder(
        profileId: 'mem_kavitha',
        groupId: 'grp_mullai',
        productName: 'Bags',
        productNameTa: 'பைகள்',
        quantity: 40,
        orderValuePaise: 400000,
        deadline: '2026-12-20',
        status: 'confirmed',
        intakeChannel: 'voice',
      );
      await worker1.syncNow();
      await worker2.syncNow();

      // Server updates order v1 -> v2 (status: allocated, quantity: 35)
      server.entities['order:$orderId'] = <String, Object?>{
        'version': 2,
        'data': <String, Object?>{
          'id': orderId,
          'group_id': 'grp_mullai',
          'product_name': 'Bags',
          'product_name_ta': 'பைகள்',
          'quantity': 35,
          'order_value_paise': 400000,
          'deadline': '2026-12-20',
          'status': 'allocated',
          'intake_channel': 'voice',
          'version': 2,
        },
      };
      server.changeLog.add(<String, Object?>{
        'server_seq': server.nextSeq++,
        'entity': 'order',
        'entity_id': orderId,
        'owner_member_id': null,
        'version': 2,
        'data': server.entities['order:$orderId']!['data'],
        'deleted': false,
      });

      // Device 2 offline edit at stale base_version=1 -> STALE_VERSION
      await writer2.updateOrderStatus(
        profileId: 'mem_kavitha',
        groupId: 'grp_mullai',
        orderId: orderId,
        newStatus: 'inProgress',
      );
      final pushConflict = await worker2.syncNow();
      expect(pushConflict.staleOps, 1);
      expect(conflicts.pendingConflicts, hasLength(1));
      final conflict = conflicts.pendingConflicts.single;
      expect(conflict.promptEn, contains('Your phone:'));
      expect(conflict.promptEn, contains('Server:'));

      // keepLocal re-queues with baseVersion=2 & syncs v3
      await worker2.resolveConflict(
        entity: 'order',
        entityId: orderId,
        resolution: ConflictResolution.keepLocal,
      );
      final resolved = await worker2.syncNow();
      expect(resolved.appliedOps, 1);
      expect(conflicts.pendingConflicts, isEmpty);
      expect(server.entities['order:$orderId']!['version'], 3);

      // Pull deferral when queued local op touches same entity + acceptServer
      server.forceRejectEntities.add('order');
      await db2.applyPulledEntity(
        entity: 'order',
        entityId: orderId,
        version: 3,
        data: <String, Object?>{
          'id': orderId,
          'group_id': 'grp_mullai',
          'product_name': 'Bags',
          'product_name_ta': 'பைகள்',
          'quantity': 40,
          'order_value_paise': 400000,
          'deadline': '2026-12-20',
          'status': 'inProgress',
          'intake_channel': 'voice',
          'version': 3,
        },
        deleted: false,
      );
      await writer2.updateOrderStatus(
        profileId: 'mem_kavitha',
        groupId: 'grp_mullai',
        orderId: orderId,
        newStatus: 'completed',
      );
      server.changeLog.add(<String, Object?>{
        'server_seq': server.nextSeq++,
        'entity': 'order',
        'entity_id': orderId,
        'owner_member_id': null,
        'version': 4,
        'data': <String, Object?>{
          'id': orderId,
          'group_id': 'grp_mullai',
          'product_name': 'Bags',
          'product_name_ta': 'பைகள்',
          'quantity': 38,
          'order_value_paise': 400000,
          'deadline': '2026-12-20',
          'status': 'allocated',
          'intake_channel': 'voice',
          'version': 4,
        },
        'deleted': false,
      });
      await worker2.syncNow();
      // Local order stayed untouched by v4 pull & surfaced as pullDeferred!
      expect((await db2.getOrderById(orderId))?.quantity, 40);
      expect(conflicts.pendingConflicts, hasLength(1));
      expect(
        conflicts.pendingConflicts.single.source,
        SyncConflictSource.pullDeferred,
      );
      await worker2.resolveConflict(
        entity: 'order',
        entityId: orderId,
        resolution: ConflictResolution.acceptServer,
      );
      expect((await db2.getOrderById(orderId))?.quantity, 38);
      server.forceRejectEntities.remove('order');

      server.changeLog.add(<String, Object?>{
        'server_seq': server.nextSeq++,
        'entity': 'announcement_receipt',
        'entity_id': 'rcpt_1',
        'owner_member_id': null,
        'version': 1,
        'data': <String, Object?>{
          'id': 'rcpt_1',
          'group_id': 'grp_mullai',
          'announcement_id': 'ann_1',
          'member_id': 'mem_kavitha',
          'delivered_at': null,
        },
        'deleted': false,
      });

      // Delivered ack flips synced -> delivered
      await worker2.syncNow();
      expect(server.ackedReceipts, contains('rcpt_1'));
      final finalSummary = await worker2.refreshState();
      expect(finalSummary.worstState, SyncState.delivered);
    },
  );
}
