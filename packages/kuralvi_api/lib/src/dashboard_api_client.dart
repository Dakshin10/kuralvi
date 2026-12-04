import 'package:dio/dio.dart';
import 'package:kuralvi_api/src/api_error.dart';
import 'package:kuralvi_api/src/dashboard_dto.dart';
import 'package:kuralvi_api/src/interceptors.dart';

/// Gateway for web dashboard auth, polling read models, ledgers,
/// and announcements.
abstract interface class DashboardGateway {
  Future<OtpRequestResultDto> requestOtp(String phoneE164);

  Future<AuthTokensResultDto> verifyOtp({
    required String phoneE164,
    required String otp,
    required String deviceId,
  });

  Future<DashboardSummaryDto> getSummary();

  Future<List<DashboardOrderSummaryDto>> getOrders();

  Future<DashboardOrderDetailDto> getOrderDetail(String orderId);

  Future<List<DashboardMemberItemDto>> getMembers();

  Future<DashboardLedgersDto> getLedgers();

  Future<List<DashboardActivityItemDto>> getAuditLog();

  Future<List<DashboardAnnouncementDto>> getAnnouncements();

  Future<DashboardAnnouncementDto> createAnnouncement({
    required String textTa,
    required String textEn,
    required String idempotencyKey,
  });
}

final class DioDashboardClient implements DashboardGateway {
  DioDashboardClient({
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
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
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
  Future<OtpRequestResultDto> requestOtp(String phoneE164) async {
    try {
      final resp = await _dio.post<Map<String, dynamic>>(
        '/v1/auth/otp/request',
        data: <String, Object?>{'phone_e164': phoneE164},
      );
      return OtpRequestResultDto.fromJson(resp.data!);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  @override
  Future<AuthTokensResultDto> verifyOtp({
    required String phoneE164,
    required String otp,
    required String deviceId,
  }) async {
    try {
      final resp = await _dio.post<Map<String, dynamic>>(
        '/v1/auth/otp/verify',
        data: <String, Object?>{
          'phone_e164': phoneE164,
          'otp': otp,
          'device_id': deviceId,
        },
      );
      return AuthTokensResultDto.fromJson(resp.data!);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  @override
  Future<DashboardSummaryDto> getSummary() async {
    try {
      final resp = await _dio.get<Map<String, dynamic>>(
        '/v1/dashboard/summary',
      );
      return DashboardSummaryDto.fromJson(resp.data!);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  @override
  Future<List<DashboardOrderSummaryDto>> getOrders() async {
    try {
      final resp = await _dio.get<Map<String, dynamic>>('/v1/dashboard/orders');
      final raw = (resp.data!['items'] as List<dynamic>? ?? const <dynamic>[])
          .cast<Map<String, dynamic>>();
      return raw.map(DashboardOrderSummaryDto.fromJson).toList(growable: false);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  @override
  Future<DashboardOrderDetailDto> getOrderDetail(String orderId) async {
    try {
      final resp = await _dio.get<Map<String, dynamic>>(
        '/v1/dashboard/orders/$orderId',
      );
      return DashboardOrderDetailDto.fromJson(resp.data!);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  @override
  Future<List<DashboardMemberItemDto>> getMembers() async {
    try {
      final resp = await _dio.get<Map<String, dynamic>>(
        '/v1/dashboard/members',
      );
      final raw = (resp.data!['items'] as List<dynamic>? ?? const <dynamic>[])
          .cast<Map<String, dynamic>>();
      return raw.map(DashboardMemberItemDto.fromJson).toList(growable: false);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  @override
  Future<DashboardLedgersDto> getLedgers() async {
    try {
      final resp = await _dio.get<Map<String, dynamic>>(
        '/v1/dashboard/ledgers',
      );
      return DashboardLedgersDto.fromJson(resp.data!);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  @override
  Future<List<DashboardActivityItemDto>> getAuditLog() async {
    try {
      final resp = await _dio.get<Map<String, dynamic>>('/v1/dashboard/audit');
      final raw = (resp.data!['items'] as List<dynamic>? ?? const <dynamic>[])
          .cast<Map<String, dynamic>>();
      return raw.map(DashboardActivityItemDto.fromJson).toList(growable: false);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  @override
  Future<List<DashboardAnnouncementDto>> getAnnouncements() async {
    try {
      final resp = await _dio.get<Map<String, dynamic>>(
        '/v1/dashboard/announcements',
      );
      final raw = (resp.data!['items'] as List<dynamic>? ?? const <dynamic>[])
          .cast<Map<String, dynamic>>();
      return raw.map(DashboardAnnouncementDto.fromJson).toList(growable: false);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  @override
  Future<DashboardAnnouncementDto> createAnnouncement({
    required String textTa,
    required String textEn,
    required String idempotencyKey,
  }) async {
    try {
      final resp = await _dio.post<Map<String, dynamic>>(
        '/v1/dashboard/announcements',
        data: <String, Object?>{'text_ta': textTa, 'text_en': textEn},
        options: Options(
          headers: <String, dynamic>{'Idempotency-Key': idempotencyKey},
        ),
      );
      return DashboardAnnouncementDto.fromJson(resp.data!);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }
}
