import 'dart:async';

import 'package:dio/dio.dart';

typedef AccessTokenProvider = FutureOr<String?> Function();

/// Attaches `Authorization`, `X-App-Version`, and `X-Request-Id` headers.
final class KuralviRequestInterceptor extends Interceptor {
  KuralviRequestInterceptor({
    AccessTokenProvider? accessTokenProvider,
    this.appVersion = '0.1.0',
  }) : _accessTokenProvider = accessTokenProvider;

  final AccessTokenProvider? _accessTokenProvider;
  final String appVersion;
  int _counter = 0;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    _counter += 1;
    options.headers.putIfAbsent('X-App-Version', () => appVersion);
    options.headers.putIfAbsent(
      'X-Request-Id',
      () => 'req_${DateTime.now().toUtc().millisecondsSinceEpoch}_$_counter',
    );
    if (_accessTokenProvider != null &&
        !options.headers.containsKey('Authorization')) {
      final token = await _accessTokenProvider();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }
}
