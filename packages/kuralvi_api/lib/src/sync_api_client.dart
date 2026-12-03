import 'package:dio/dio.dart';
import 'package:kuralvi_api/src/api_error.dart';
import 'package:kuralvi_api/src/interceptors.dart';
import 'package:kuralvi_api/src/sync_dto.dart';

/// Transport contract for sync push, pull, and delivered acks (`docs/05` §4).
abstract interface class SyncApiGateway {
  Future<SyncPushResponse> push(SyncPushRequest request);

  Future<SyncPullResponse> pull({required int cursor, int limit = 200});

  Future<SyncAckResponse> ack(SyncAckRequest request);
}

/// Dio implementation of [SyncApiGateway].
final class DioSyncApiClient implements SyncApiGateway {
  DioSyncApiClient({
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
  Future<SyncPushResponse> push(SyncPushRequest request) async {
    try {
      final resp = await _dio.post<Map<String, dynamic>>(
        '/v1/sync/push',
        data: request.toJson(),
      );
      return SyncPushResponse.fromJson(resp.data!);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  @override
  Future<SyncPullResponse> pull({required int cursor, int limit = 200}) async {
    try {
      final resp = await _dio.get<Map<String, dynamic>>(
        '/v1/sync/pull',
        queryParameters: <String, dynamic>{'cursor': cursor, 'limit': limit},
      );
      return SyncPullResponse.fromJson(resp.data!);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  @override
  Future<SyncAckResponse> ack(SyncAckRequest request) async {
    try {
      final resp = await _dio.post<Map<String, dynamic>>(
        '/v1/sync/ack',
        data: request.toJson(),
      );
      return SyncAckResponse.fromJson(resp.data!);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }
}
