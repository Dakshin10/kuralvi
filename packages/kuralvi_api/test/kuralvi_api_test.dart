import 'dart:convert';
import 'dart:typed_data';

import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:test/test.dart';

final class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);
}

ResponseBody _jsonResponse(int statusCode, Map<String, Object?> body) =>
    ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    );

void main() {
  test(
    'DioSyncApiClient injects headers and round-trips push/pull/ack',
    () async {
      RequestOptions? capturedPush;
      final adapter = _FakeAdapter((options) async {
        if (options.path == '/v1/sync/push') {
          capturedPush = options;
          return _jsonResponse(200, <String, Object?>{
            'results': <Object?>[
              <String, Object?>{
                'op_id': 'op_1',
                'status': 'applied',
                'server_seq': 7,
                'new_version': 1,
              },
            ],
            'server_time_ms': 1700000001000,
          });
        }
        if (options.path == '/v1/sync/pull') {
          return _jsonResponse(200, <String, Object?>{
            'changes': <Object?>[
              <String, Object?>{
                'server_seq': 8,
                'entity': 'order',
                'entity_id': 'ord_1',
                'version': 2,
                'data': <String, Object?>{'id': 'ord_1', 'quantity': 35},
                'deleted': false,
              },
            ],
            'next_cursor': 8,
            'has_more': false,
            'server_time_ms': 1700000002000,
          });
        }
        return _jsonResponse(200, <String, Object?>{
          'acked': 1,
          'server_time_ms': 1700000003000,
        });
      });

      final client = DioSyncApiClient(
        baseUrl: 'https://api.kuralvi.test',
        accessTokenProvider: () => 'jwt_demo_token',
        httpClientAdapter: adapter,
      );

      final pushResp = await client.push(
        const SyncPushRequest(
          deviceId: 'dev_1',
          ops: <SyncPushOp>[
            SyncPushOp(
              opId: 'op_1',
              entity: 'progress_entry',
              entityId: 'prg_1',
              baseVersion: 0,
              opType: 'create',
              payload: <String, Object?>{'units': 5},
              createdAt: 1700000000000,
            ),
          ],
        ),
      );
      expect(capturedPush?.headers['Authorization'], 'Bearer jwt_demo_token');
      expect(capturedPush?.headers['X-App-Version'], '0.1.0');
      expect(capturedPush?.headers['X-Request-Id'], isA<String>());
      expect(pushResp.results.single.status, SyncOpApplyStatus.applied);
      expect(pushResp.results.single.serverSeq, 7);

      final pullResp = await client.pull(cursor: 0);
      expect(pullResp.changes.single.entity, 'order');
      expect(pullResp.nextCursor, 8);

      final ackResp = await client.ack(
        const SyncAckRequest(
          deviceId: 'dev_1',
          cursor: 8,
          acks: <SyncAckItem>[
            SyncAckItem(entity: 'announcement_receipt', entityId: 'rcpt_1'),
          ],
        ),
      );
      expect(ackResp.acked, 1);
    },
  );

  test('DioSyncApiClient maps bilingual server error to ApiError', () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(429, <String, Object?>{
        'error': <String, Object?>{
          'code': 'RATE_LIMITED',
          'message': 'Too many requests',
          'message_ta': 'அதிக முயற்சிகள்.',
          'details': <String, Object?>{'retry_after': 30},
          'retryable': true,
          'request_id': 'req_99',
        },
      }),
    );

    final client = DioSyncApiClient(
      baseUrl: 'https://api.kuralvi.test',
      httpClientAdapter: adapter,
    );

    await expectLater(
      client.pull(cursor: 0),
      throwsA(
        isA<ApiError>()
            .having((e) => e.code, 'code', 'RATE_LIMITED')
            .having((e) => e.messageTa, 'messageTa', 'அதிக முயற்சிகள்.')
            .having((e) => e.retryable, 'retryable', isTrue)
            .having((e) => e.statusCode, 'statusCode', 429),
      ),
    );
  });

  test(
    'DioLedgerPayoutClient verify, release & QUORUM_NOT_MET mapping',
    () async {
      String? releaseIdemHeader;
      final adapter = _FakeAdapter((options) async {
        if (options.path == '/v1/ledgers/led_1/verify') {
          return _jsonResponse(200, <String, Object?>{
            'ledger_id': 'led_1',
            'order_id': 'ord_1',
            'verified': true,
            'status': 'published',
            'rule_version': 1,
            'pool_paise': 3500000,
            'total_gross_paise': 3500000,
            'total_net_paise': 3500000,
            'residual_to_fund_paise': 0,
            'device_result_hash': 'abc',
            'server_result_hash': 'abc',
          });
        }
        if (options.path == '/v1/ledgers/led_1/release') {
          releaseIdemHeader = options.headers['Idempotency-Key'] as String?;
          return _jsonResponse(200, <String, Object?>{
            'batch_id': 'pb_1',
            'ledger_id': 'led_1',
            'status': 'done',
            'provider': 'SIMULATED_UPI',
            'idempotency_key': 'led_1:1',
            'txns': <Object?>[
              <String, Object?>{
                'id': 'pt_1',
                'member_id': 'mem_meena',
                'amount_paise': 840000,
                'status': 'done',
                'provider_ref': 'SIM_UPI_1234',
                'attempts': 1,
                'last_error': null,
              },
            ],
            'disclaimer': 'Simulated — no real money moved.',
          });
        }
        return _jsonResponse(409, <String, Object?>{
          'error': <String, Object?>{
            'code': 'QUORUM_NOT_MET',
            'message': 'Quorum not met',
            'message_ta': 'ஒப்புதல் போதாது',
            'details': <String, Object?>{
              'missing': <String>['second_approver'],
            },
            'retryable': false,
            'request_id': 'req_q1',
          },
        });
      });

      final client = DioLedgerPayoutClient(
        baseUrl: 'https://api.kuralvi.test',
        accessTokenProvider: () => 'jwt_ldr',
        httpClientAdapter: adapter,
      );
      final verified = await client.verifyLedger('led_1', idempotencyKey: 'k1');
      expect(verified.verified, isTrue);

      final batch = await client.releasePayout('led_1', idempotencyKey: 'k2');
      expect(releaseIdemHeader, 'k2');
      expect(batch.provider, 'SIMULATED_UPI');
      expect(batch.txns.single.providerRef, 'SIM_UPI_1234');

      await expectLater(
        () => client.releasePayout('led_2', idempotencyKey: 'k3'),
        throwsA(
          isA<ApiError>().having((e) => e.code, 'code', 'QUORUM_NOT_MET'),
        ),
      );
    },
  );

  test(
    'DioLedgerPayoutClient verify, release & QUORUM_NOT_MET mapping',
    () async {
      String? releaseIdemHeader;
      final adapter = _FakeAdapter((options) async {
        if (options.path == '/v1/ledgers/led_1/verify') {
          return _jsonResponse(200, <String, Object?>{
            'ledger_id': 'led_1',
            'order_id': 'ord_1',
            'verified': true,
            'status': 'published',
            'rule_version': 1,
            'pool_paise': 3500000,
            'total_gross_paise': 3500000,
            'total_net_paise': 3500000,
            'residual_to_fund_paise': 0,
            'device_result_hash': 'abc',
            'server_result_hash': 'abc',
          });
        }
        if (options.path == '/v1/ledgers/led_1/release') {
          releaseIdemHeader = options.headers['Idempotency-Key'] as String?;
          return _jsonResponse(200, <String, Object?>{
            'batch_id': 'pb_1',
            'ledger_id': 'led_1',
            'status': 'done',
            'provider': 'SIMULATED_UPI',
            'idempotency_key': 'led_1:1',
            'txns': <Object?>[
              <String, Object?>{
                'id': 'pt_1',
                'member_id': 'mem_meena',
                'amount_paise': 840000,
                'status': 'done',
                'provider_ref': 'SIM_UPI_1234',
                'attempts': 1,
                'last_error': null,
              },
            ],
            'disclaimer': 'Simulated — no real money moved.',
          });
        }
        return _jsonResponse(409, <String, Object?>{
          'error': <String, Object?>{
            'code': 'QUORUM_NOT_MET',
            'message': 'Quorum not met',
            'message_ta': 'ஒப்புதல் போதாது',
            'details': <String, Object?>{
              'missing': <String>['second_approver'],
            },
            'retryable': false,
            'request_id': 'req_q1',
          },
        });
      });

      final client = DioLedgerPayoutClient(
        baseUrl: 'https://api.kuralvi.test',
        accessTokenProvider: () => 'jwt_ldr',
        httpClientAdapter: adapter,
      );
      final verified = await client.verifyLedger('led_1', idempotencyKey: 'k1');
      expect(verified.verified, isTrue);

      final batch = await client.releasePayout('led_1', idempotencyKey: 'k2');
      expect(releaseIdemHeader, 'k2');
      expect(batch.provider, 'SIMULATED_UPI');
      expect(batch.txns.single.providerRef, 'SIM_UPI_1234');

      await expectLater(
        () => client.releasePayout('led_2', idempotencyKey: 'k3'),
        throwsA(
          isA<ApiError>().having((e) => e.code, 'code', 'QUORUM_NOT_MET'),
        ),
      );
    },
  );
}
