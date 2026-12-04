import 'dart:typed_data';

import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_mobile/core/voice/nlu/grammar.dart';
import 'package:kuralvi_mobile/core/voice/nlu/nlu_router.dart';
import 'package:kuralvi_mobile/core/voice/stt/stt_engine.dart';

const Map<String, VoiceIntent> _wireToVoiceIntent = <String, VoiceIntent>{
  'create_order': VoiceIntent.createOrder,
  'report_progress': VoiceIntent.reportProgress,
  'ask_earnings': VoiceIntent.askEarnings,
  'ask_status': VoiceIntent.askStatus,
  'confirm': VoiceIntent.confirm,
  'deny': VoiceIntent.deny,
  'edit': VoiceIntent.edit,
  'dispute': VoiceIntent.dispute,
  'unknown': VoiceIntent.unknown,
};

/// Wraps raw 16 kHz mono 16-bit PCM bytes in a standard 44-byte RIFF/WAVE container.
Uint8List wrapPcm16Mono16kAsWav(Uint8List pcmBytes) {
  const sampleRate = 16000;
  const channels = 1;
  const bitsPerSample = 16;
  const byteRate = sampleRate * channels * bitsPerSample ~/ 8;
  const blockAlign = channels * bitsPerSample ~/ 8;

  final dataLen = pcmBytes.length;
  final out = Uint8List(44 + dataLen);
  final view = ByteData.view(out.buffer);

  out
    ..setRange(0, 4, <int>[0x52, 0x49, 0x46, 0x46]) // RIFF
    ..setRange(8, 12, <int>[0x57, 0x41, 0x56, 0x45]) // WAVE
    ..setRange(12, 16, <int>[0x66, 0x6D, 0x74, 0x20]) // fmt
    ..setRange(36, 40, <int>[0x64, 0x61, 0x74, 0x61]) // data
    ..setRange(44, 44 + dataLen, pcmBytes);
  view
    ..setUint32(4, 36 + dataLen, Endian.little)
    ..setUint32(16, 16, Endian.little) // PCM chunk size
    ..setUint16(20, 1, Endian.little) // Linear PCM
    ..setUint16(22, channels, Endian.little)
    ..setUint32(24, sampleRate, Endian.little)
    ..setUint32(28, byteRate, Endian.little)
    ..setUint16(32, blockAlign, Endian.little)
    ..setUint16(34, bitsPerSample, Endian.little)
    ..setUint32(40, dataLen, Endian.little);
  return out;
}

bool _isBudgetOrUnavailableError(ApiError err) =>
    err.statusCode == 429 ||
    err.statusCode == 503 ||
    err.code == 'AI_BUDGET_EXHAUSTED' ||
    err.code == 'CLOUD_UNAVAILABLE';

/// Adapts [AiGateway.extract] into [CloudNluHook] for [NluRouter].
final class AiGatewayNluHook implements CloudNluHook {
  AiGatewayNluHook({
    required AiGateway gateway,
    this.langHint = 'ta',
    this.onBudgetOrCloudUnavailable,
  }) : _gateway = gateway;

  final AiGateway _gateway;
  final String langHint;
  final void Function()? onBudgetOrCloudUnavailable;

  @override
  String get engineName => 'cloud_groq_llm';

  @override
  Future<NluResult?> extract({
    required String transcript,
    String? expectedIntentHint,
  }) async {
    try {
      final dto = await _gateway.extract(
        utterance: transcript,
        langHint: langHint,
        expectedIntents: expectedIntentHint == null
            ? const <String>[]
            : <String>[expectedIntentHint],
      );
      return NluResult(
        intent: _wireToVoiceIntent[dto.intent] ?? VoiceIntent.unknown,
        confidence: dto.confidence,
        slots: dto.slots,
        missingSlots: dto.missing,
      );
    } on ApiError catch (err) {
      if (_isBudgetOrUnavailableError(err)) {
        onBudgetOrCloudUnavailable?.call();
      }
      return null;
    } on Object {
      return null;
    }
  }
}

/// Builds a [CloudSttEngine] backed by `/v1/speech/stt` via [AiGateway].
CloudSttEngine buildCloudSttEngine({
  required AiGateway gateway,
  void Function()? onBudgetOrCloudUnavailable,
}) {
  return CloudSttEngine(
    proxyCall: (pcm16Mono16k, locale) async {
      try {
        final wavBytes = wrapPcm16Mono16kAsWav(pcm16Mono16k);
        final res = await gateway.transcribeAudio(audioBytes: wavBytes);
        return SttResult(
          transcript: res.transcript,
          confidence: res.confidence,
          engineName: 'cloud_groq_whisper',
        );
      } on ApiError catch (err) {
        if (_isBudgetOrUnavailableError(err)) {
          onBudgetOrCloudUnavailable?.call();
        }
        return SttResult(
          transcript: '',
          confidence: 0,
          engineName: 'cloud_groq_whisper',
          errorMessage: err.message,
        );
      } on Object catch (err) {
        return SttResult(
          transcript: '',
          confidence: 0,
          engineName: 'cloud_groq_whisper',
          errorMessage: '$err',
        );
      }
    },
  );
}
