import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:kuralvi_api/src/ai_dto.dart';
import 'package:kuralvi_api/src/api_error.dart';
import 'package:kuralvi_api/src/interceptors.dart';

/// Gateway for consented cloud AI endpoints (`docs/05` §3, §4.3, §4.5).
abstract interface class AiGateway {
  Future<AiExtractResultDto> extract({
    required String utterance,
    String langHint = 'ta',
    List<String> expectedIntents = const <String>[],
    Map<String, Object?> context = const <String, Object?>{},
  });

  Future<AiExplainResultDto> explain({
    required String text,
    String language = 'ta',
  });

  Future<SpeechSttResultDto> transcribeAudio({
    required Uint8List audioBytes,
    String filename = 'utt.wav',
  });

  Future<AiChatResultDto> chat({required String message, String? sessionId});

  Future<AiAnnouncementDraftDto> draftAnnouncement({required String topic});
}

final class DioAiClient implements AiGateway {
  DioAiClient({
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
  Future<AiExtractResultDto> extract({
    required String utterance,
    String langHint = 'ta',
    List<String> expectedIntents = const <String>[],
    Map<String, Object?> context = const <String, Object?>{},
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/v1/ai/extract',
        data: <String, Object?>{
          'utterance': utterance,
          'lang_hint': langHint,
          'expected_intents': expectedIntents,
          'context': context,
        },
      );
      return AiExtractResultDto.fromJson(res.data!);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  @override
  Future<AiExplainResultDto> explain({
    required String text,
    String language = 'ta',
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/v1/ai/explain',
        data: <String, Object?>{'text': text, 'language': language},
      );
      return AiExplainResultDto.fromJson(res.data!);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  @override
  Future<SpeechSttResultDto> transcribeAudio({
    required Uint8List audioBytes,
    String filename = 'utt.wav',
  }) async {
    try {
      final form = FormData.fromMap(<String, Object?>{
        'audio': MultipartFile.fromBytes(audioBytes, filename: filename),
      });
      final res = await _dio.post<Map<String, dynamic>>(
        '/v1/speech/stt',
        data: form,
        options: Options(contentType: 'multipart/form-data'),
      );
      return SpeechSttResultDto.fromJson(res.data!);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  @override
  Future<AiChatResultDto> chat({
    required String message,
    String? sessionId,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/v1/ai/chat',
        data: <String, Object?>{
          'message': message,
          if (sessionId != null) 'session_id': sessionId,
        },
      );
      return AiChatResultDto.fromJson(res.data!);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  @override
  Future<AiAnnouncementDraftDto> draftAnnouncement({
    required String topic,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/v1/ai/draft-announcement',
        data: <String, Object?>{'topic': topic},
      );
      return AiAnnouncementDraftDto.fromJson(res.data!);
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }
}
