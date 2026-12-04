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

  test(
    'DioAiClient round-trips extract, explain, stt, chat, draft & errors',
    () async {
      String? lastContentType;
      final adapter = _FakeAdapter((options) async {
        lastContentType = options.contentType;
        if (options.path == '/v1/ai/extract') {
          return _jsonResponse(200, <String, Object?>{
            'intent': 'report_progress',
            'confidence': 0.91,
            'slots': <String, Object?>{'units': 12},
            'missing': <String>[],
            'provider': 'groq',
            'latency_ms': 142,
          });
        }
        if (options.path == '/v1/ai/explain') {
          return _jsonResponse(200, <String, Object?>{
            'text': '120 bags at ₹70 = ₹8400.',
            'ai_explanation': true,
            'fallback': false,
            'provider': 'groq',
            'latency_ms': 85,
          });
        }
        if (options.path == '/v1/speech/stt') {
          return _jsonResponse(200, <String, Object?>{
            'transcript': 'பத்து பை முடிச்சேன்',
            'confidence': 0.88,
            'provider': 'groq',
            'latency_ms': 210,
          });
        }
        if (options.path == '/v1/ai/chat') {
          return _jsonResponse(200, <String, Object?>{
            'answer_ta': '53 பைகள் முடிந்துள்ளது.',
            'answer_en': '53 bags finished.',
            'citations': <String>['ord_1'],
            'suggest_plan': null,
            'proposal_id': null,
            'provider': 'lyzr',
            'latency_ms': 320,
          });
        }
        if (options.path == '/v1/ai/draft-announcement') {
          return _jsonResponse(200, <String, Object?>{
            'text_ta': 'நாளை காலை 9 மணிக்கு கூட்டம்.',
            'text_en': 'Meeting tomorrow at 9 AM.',
            'provider': 'groq',
            'latency_ms': 95,
          });
        }
        return _jsonResponse(403, <String, Object?>{
          'error': <String, Object?>{
            'code': 'CLOUD_AI_CONSENT_REQUIRED',
            'message': 'Cloud AI consent required',
            'message_ta': 'கிளவுட் AI அனுமதி தேவை',
            'details': <String, Object?>{},
            'retryable': false,
            'request_id': 'req_ai_err',
          },
        });
      });

      final client = DioAiClient(
        baseUrl: 'https://api.kuralvi.test',
        accessTokenProvider: () => 'jwt_ai',
        httpClientAdapter: adapter,
      );

      final ext = await client.extract(utterance: '12 பை முடிச்சேன்');
      expect(ext.intent, 'report_progress');
      expect(ext.slots['units'], 12);
      expect(ext.provider, 'groq');

      final exp = await client.explain(text: '120 * 70 = 8400');
      expect(exp.aiExplanation, isTrue);
      expect(exp.fallback, isFalse);

      final stt = await client.transcribeAudio(
        audioBytes: Uint8List.fromList(<int>[82, 73, 70, 70]),
      );
      expect(lastContentType, contains('multipart/form-data'));
      expect(stt.transcript, 'பத்து பை முடிச்சேன்');

      final chat = await client.chat(message: 'Status?', sessionId: 'sess_1');
      expect(chat.provider, 'lyzr');
      expect(chat.citations, <String>['ord_1']);

      final draft = await client.draftAnnouncement(topic: 'Meeting 9 AM');
      expect(draft.textEn, 'Meeting tomorrow at 9 AM.');

      final blockedAdapter = _FakeAdapter(
        (_) async => _jsonResponse(429, <String, Object?>{
          'error': <String, Object?>{
            'code': 'AI_BUDGET_EXHAUSTED',
            'message': 'Daily limit reached',
            'message_ta': 'தினசரி வரம்பு முடிந்தது',
            'details': <String, Object?>{},
            'retryable': true,
            'request_id': 'req_429',
          },
        }),
      );
      final blockedClient = DioAiClient(
        baseUrl: 'https://api.kuralvi.test',
        httpClientAdapter: blockedAdapter,
      );
      await expectLater(
        () => blockedClient.chat(message: 'hi'),
        throwsA(
          isA<ApiError>().having((e) => e.code, 'code', 'AI_BUDGET_EXHAUSTED'),
        ),
      );
    },
  );

  test(
    'DioDashboardClient round-trips auth, summary, orders & ledgers',
    () async {
      final adapter = _FakeAdapter((options) async {
        if (options.path == '/v1/auth/otp/request') {
          return _jsonResponse(200, <String, Object?>{
            'status': 'sent',
            'phone_e164': '+919000001000',
            'mode': 'Simulated',
            'disclaimer': 'Simulated OTP',
            'demo_otp': '123456',
            'expires_in_seconds': 300,
          });
        }
        if (options.path == '/v1/auth/otp/verify') {
          return _jsonResponse(200, <String, Object?>{
            'access_token': 'jwt_web',
            'refresh_token': 'ref_web',
            'profile_id': 'mem_kavitha',
            'group_id': 'grp_mullai',
            'role': 'leader',
            'device_id': 'web_1',
            'mode': 'Simulated',
          });
        }
        if (options.path == '/v1/dashboard/summary') {
          return _jsonResponse(200, <String, Object?>{
            'group': <String, Object?>{
              'id': 'grp_mullai',
              'name': 'Mullai SHG',
              'village': 'Vellalur',
              'district': 'Coimbatore',
              'language': 'ta',
              'cloud_ai_consented': true,
            },
            'kpis': <String, Object?>{
              'active_orders_count': 1,
              'group_progress_pct': 68,
              'total_earnings_month_paise': 3500000,
              'pending_payments_paise': 0,
            },
            'production_progress': <Object?>[],
            'recent_activity': <Object?>[],
            'agent_inbox': <Object?>[],
            'last_synced_at_ms': 1700000000000,
            'server_time_ms': 1700000005000,
          });
        }
        return _jsonResponse(200, <String, Object?>{
          'items': <Object?>[],
          'disclaimer': 'Simulated — no real money moved.',
        });
      });

      final client = DioDashboardClient(
        baseUrl: 'https://api.kuralvi.test',
        accessTokenProvider: () => 'jwt_web',
        httpClientAdapter: adapter,
      );
      final otp = await client.requestOtp('+919000001000');
      expect(otp.demoOtp, '123456');
      final tok = await client.verifyOtp(
        phoneE164: '+919000001000',
        otp: '123456',
        deviceId: 'web_1',
      );
      expect(tok.role, 'leader');
      final sum = await client.getSummary();
      expect(sum.kpis.groupProgressPct, 68);
      expect(sum.group.cloudAiConsented, isTrue);
      final ledgers = await client.getLedgers();
      expect(ledgers.disclaimer, contains('Simulated'));
    },
  );
}
