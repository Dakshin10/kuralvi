import 'package:dio/dio.dart';

/// Structured bilingual API error (`docs/05` §2).
final class ApiError implements Exception {
  const ApiError({
    required this.code,
    required this.message,
    required this.messageTa,
    this.details = const <String, Object?>{},
    this.retryable = false,
    this.requestId,
    this.statusCode,
  });

  factory ApiError.fromDioException(DioException exception) {
    final statusCode = exception.response?.statusCode;
    final data = exception.response?.data;
    if (data is Map<String, dynamic>) {
      final err = data['error'];
      if (err is Map<String, dynamic>) {
        final rawDetails = err['details'];
        return ApiError(
          code: (err['code'] as String?) ?? 'API_ERROR',
          message: (err['message'] as String?) ?? 'Request failed',
          messageTa:
              (err['message_ta'] as String?) ??
              'கோரிக்கையை நிறைவேற்ற முடியவில்லை. மீண்டும் முயற்சிக்கவும்.',
          details: rawDetails is Map<String, dynamic>
              ? Map<String, Object?>.unmodifiable(rawDetails)
              : const <String, Object?>{},
          retryable:
              (err['retryable'] as bool?) ??
              (statusCode != null && statusCode >= 500),
          requestId: err['request_id'] as String?,
          statusCode: statusCode,
        );
      }
    }

    final isTransientNetwork =
        exception.type == DioExceptionType.connectionTimeout ||
        exception.type == DioExceptionType.sendTimeout ||
        exception.type == DioExceptionType.receiveTimeout ||
        exception.type == DioExceptionType.connectionError ||
        (statusCode != null && statusCode >= 500);

    return ApiError(
      code: isTransientNetwork ? 'NETWORK_ERROR' : 'HTTP_${statusCode ?? 0}',
      message: exception.message ?? 'Network request failed',
      messageTa: 'இணைய இணைப்பு இல்லை அல்லது சர்வர் பதிலளிக்கவில்லை.',
      retryable: isTransientNetwork,
      statusCode: statusCode,
    );
  }

  final String code;
  final String message;
  final String messageTa;
  final Map<String, Object?> details;
  final bool retryable;
  final String? requestId;
  final int? statusCode;

  @override
  String toString() =>
      'ApiError(code: $code, status: $statusCode, retryable: $retryable, '
      'message: $message)';
}
