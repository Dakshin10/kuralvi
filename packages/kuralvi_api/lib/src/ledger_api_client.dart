import 'package:dio/dio.dart';
import 'package:kuralvi_api/src/api_error.dart';
import 'package:kuralvi_api/src/interceptors.dart';
import 'package:kuralvi_api/src/ledger_dto.dart';

/// Gateway for server-authoritative ledger verification and SIMULATED_UPI.
abstract interface class LedgerPayoutGateway {
  Future<OrderLedgerDto> getOrderLedger(String orderId);

  Future<LedgerVerifyDto> verifyLedger(
    String ledgerId, {
    required String idempotencyKey,
  });

  Future<PayoutBatchDto> releasePayout(
    String ledgerId, {
    required String idempotencyKey,
  });

  Future<PayoutBatchDto> getPayoutBatch(String batchId);
}

final class DioLedgerPayoutClient implements LedgerPayoutGateway {
  DioLedgerPayoutClient({
    required String baseUrl,
    AccessTokenProvider? accessTokenProvider,
    String appVersion = '0.1.0',
    HttpClientAdapter? httpClientAdapter,
    Dio? dio,
  }) : _dio =
           dio ??
           _buildDio(
             baseUrl: baseUrl,
             accessTokenProvider: accessTokenProvider,
             appVersion: appVersion,
             httpClientAdapter: httpClientAdapter,
           );

  final Dio _dio;

  static Dio _buildDio({
    required String baseUrl,
    required String appVersion,
    AccessTokenProvider? accessTokenProvider,
    HttpClientAdapter? httpClientAdapter,
  }) {
    final client = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 20),
        contentType: 'application/json',
      ),
    );
    if (httpClientAdapter != null) {
      client.httpClientAdapter = httpClientAdapter;
    }
    client.interceptors.add(
      KuralviRequestInterceptor(
        accessTokenProvider: accessTokenProvider,
        appVersion: appVersion,
      ),
    );
    return client;
  }

  @override
  Future<OrderLedgerDto> getOrderLedger(String orderId) async {
    try {
      final resp = await _dio.get<Map<String, dynamic>>(
        '/v1/orders/$orderId/ledger',
      );
      return OrderLedgerDto.fromJson(resp.data!);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  @override
  Future<LedgerVerifyDto> verifyLedger(
    String ledgerId, {
    required String idempotencyKey,
  }) async {
    try {
      final resp = await _dio.post<Map<String, dynamic>>(
        '/v1/ledgers/$ledgerId/verify',
        options: Options(
          headers: <String, dynamic>{'Idempotency-Key': idempotencyKey},
        ),
      );
      return LedgerVerifyDto.fromJson(resp.data!);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  @override
  Future<PayoutBatchDto> releasePayout(
    String ledgerId, {
    required String idempotencyKey,
  }) async {
    try {
      final resp = await _dio.post<Map<String, dynamic>>(
        '/v1/ledgers/$ledgerId/release',
        options: Options(
          headers: <String, dynamic>{'Idempotency-Key': idempotencyKey},
        ),
      );
      return PayoutBatchDto.fromJson(resp.data!);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  @override
  Future<PayoutBatchDto> getPayoutBatch(String batchId) async {
    try {
      final resp = await _dio.get<Map<String, dynamic>>(
        '/v1/payout-batches/$batchId',
      );
      return PayoutBatchDto.fromJson(resp.data!);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }
}
