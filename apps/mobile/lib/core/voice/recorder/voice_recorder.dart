import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:record/record.dart';

enum CaptureStopReason { userStopped, silenceTimeout, maxDurationReached }

final class VoiceCaptureResult {
  const VoiceCaptureResult({
    required this.pcm16Mono16k,
    required this.durationMs,
    required this.stopReason,
    this.persistedAudioFile,
  });

  final Uint8List pcm16Mono16k;
  final int durationMs;
  final CaptureStopReason stopReason;

  /// Null by default per DPDP data minimisation (`docs/16` §3, `ADR-12`).
  final File? persistedAudioFile;
}

abstract interface class PcmAudioSource {
  Future<bool> hasPermission();

  Future<Stream<Uint8List>> startStream({
    required int sampleRate,
    required int channels,
  });

  Future<void> stop();

  Future<void> dispose();
}

final class RecordPcmAudioSource implements PcmAudioSource {
  RecordPcmAudioSource({AudioRecorder? recorder})
    : _recorder = recorder ?? AudioRecorder();

  final AudioRecorder _recorder;

  @override
  Future<bool> hasPermission() => _recorder.hasPermission();

  @override
  Future<Stream<Uint8List>> startStream({
    required int sampleRate,
    required int channels,
  }) => _recorder.startStream(
    RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: sampleRate,
      numChannels: channels,
    ),
  );

  @override
  Future<void> stop() => _recorder.stop();

  @override
  Future<void> dispose() => _recorder.dispose();
}

/// Captures 16 kHz mono PCM audio exclusively on explicit visible tap
/// (`docs/06` §2.1, `docs/16` §3). Never stores raw audio unless opt-in.
final class VoiceRecorder {
  VoiceRecorder({
    PcmAudioSource? source,
    DateTime Function()? nowProvider,
    this.sampleRateHz = 16000,
    this.channels = 1,
    this.silenceTimeout = const Duration(milliseconds: 1200),
    this.maxDuration = const Duration(seconds: 15),
    this.noiseGateRms = 180.0,
    this.armWallClockTimers = false,
  }) : _source = source ?? RecordPcmAudioSource(),
       _nowProvider = nowProvider ?? DateTime.now;

  final PcmAudioSource _source;
  final DateTime Function() _nowProvider;
  final int sampleRateHz;
  final int channels;
  final Duration silenceTimeout;
  final Duration maxDuration;
  final double noiseGateRms;
  final bool armWallClockTimers;

  final StreamController<double> _levelController =
      StreamController<double>.broadcast();

  StreamSubscription<Uint8List>? _audioSub;
  Timer? _silenceTimer;
  Timer? _maxDurationTimer;
  BytesBuilder? _buffer;
  Completer<VoiceCaptureResult>? _stopCompleter;

  bool _isCapturing = false;
  bool _hasExplicitTapGrant = false;
  double _currentLevel = 0;
  DateTime? _startedAt;
  DateTime? _lastSpeechAt;
  bool _persistOptIn = false;
  Directory? _optInDir;

  bool get isCapturing => _isCapturing;
  double get currentLevel => _currentLevel;
  Stream<double> get levelStream => _levelController.stream;

  /// Guardrail against hidden/unprompted background listening.
  Future<void> startInternalWithoutTap() async {
    if (!_hasExplicitTapGrant) {
      throw StateError(
        'Hidden capture forbidden: microphone capture requires a visible tap.',
      );
    }
  }

  /// Starts 16 kHz mono capture only after explicit visible user tap.
  Future<void> startFromUserTap({
    bool persistAudio = false,
    Directory? optInOutputDir,
  }) async {
    if (_isCapturing) return;
    final permitted = await _source.hasPermission();
    if (!permitted) {
      throw StateError('Microphone permission not granted.');
    }

    _hasExplicitTapGrant = true;
    await startInternalWithoutTap();
    _hasExplicitTapGrant = false;

    _persistOptIn = persistAudio;
    _optInDir = optInOutputDir;
    _buffer = BytesBuilder(copy: false);
    _startedAt = _nowProvider();
    _lastSpeechAt = _startedAt;
    _currentLevel = 0;
    _isCapturing = true;
    _stopCompleter = Completer<VoiceCaptureResult>();

    final stream = await _source.startStream(
      sampleRate: sampleRateHz,
      channels: channels,
    );
    _audioSub = stream.listen(_onPcmChunk);

    if (armWallClockTimers) {
      _silenceTimer = Timer(silenceTimeout, () {
        unawaited(_finishCapture(CaptureStopReason.silenceTimeout));
      });
      _maxDurationTimer = Timer(maxDuration, () {
        unawaited(_finishCapture(CaptureStopReason.maxDurationReached));
      });
    }
  }

  Future<VoiceCaptureResult> stopByUser() =>
      _finishCapture(CaptureStopReason.userStopped);

  Future<VoiceCaptureResult> waitForStop() {
    final completer = _stopCompleter;
    if (completer == null) {
      throw StateError('No active voice capture session.');
    }
    return completer.future;
  }

  void _onPcmChunk(Uint8List chunk) {
    if (!_isCapturing || chunk.isEmpty) return;

    final now = _nowProvider();
    final started = _startedAt ?? now;
    if (now.difference(started) >= maxDuration) {
      _buffer?.add(chunk);
      unawaited(_finishCapture(CaptureStopReason.maxDurationReached));
      return;
    }

    final analysis = _analyzePcmFrame(chunk);
    _currentLevel = analysis.normalizedLevel;
    if (!_levelController.isClosed) {
      _levelController.add(_currentLevel);
    }

    // Energy + WebRTC-style ZCR speech check above noise gate.
    final isSpeech =
        analysis.rms >= noiseGateRms &&
        analysis.zcr >= 0.01 &&
        analysis.zcr <= 0.45;
    if (isSpeech) {
      _lastSpeechAt = now;
      _buffer?.add(chunk);
      if (armWallClockTimers) {
        _silenceTimer?.cancel();
        _silenceTimer = Timer(silenceTimeout, () {
          unawaited(_finishCapture(CaptureStopReason.silenceTimeout));
        });
      }
      return;
    }

    // Silence frame below noise gate: append quiet tail cleanly & check 1.2 s.
    _buffer?.add(Uint8List(chunk.length));
    final lastSpeech = _lastSpeechAt ?? started;
    if (now.difference(lastSpeech) >= silenceTimeout) {
      unawaited(_finishCapture(CaptureStopReason.silenceTimeout));
    }
  }

  Future<VoiceCaptureResult> _finishCapture(CaptureStopReason reason) async {
    final existingCompleter = _stopCompleter;
    if (!_isCapturing && existingCompleter != null) {
      return existingCompleter.future;
    }

    _isCapturing = false;
    _silenceTimer?.cancel();
    _maxDurationTimer?.cancel();
    await _audioSub?.cancel();
    _audioSub = null;
    await _source.stop();

    final pcm = _buffer?.takeBytes() ?? Uint8List(0);
    _buffer = null;
    final elapsedMs =
        _startedAt == null
            ? 0
            : max(0, _nowProvider().difference(_startedAt!).inMilliseconds);

    File? persistedFile;
    if (_persistOptIn && _optInDir != null) {
      if (!_optInDir!.existsSync()) {
        _optInDir!.createSync(recursive: true);
      }
      final ts = _nowProvider().toUtc().millisecondsSinceEpoch;
      persistedFile = File('${_optInDir!.path}/kuralvi_optin_$ts.pcm')
        ..writeAsBytesSync(pcm, flush: true);
    }

    final result = VoiceCaptureResult(
      pcm16Mono16k: pcm,
      durationMs: elapsedMs,
      stopReason: reason,
      persistedAudioFile: persistedFile,
    );
    if (existingCompleter != null && !existingCompleter.isCompleted) {
      existingCompleter.complete(result);
    }
    return result;
  }

  static ({double rms, double zcr, double normalizedLevel}) _analyzePcmFrame(
    Uint8List bytes,
  ) {
    final sampleCount = bytes.length ~/ 2;
    if (sampleCount == 0) {
      return (rms: 0, zcr: 0, normalizedLevel: 0);
    }
    final view = ByteData.sublistView(bytes);
    var sumSquares = 0.0;
    var zeroCrossings = 0;
    var prevSign = 0;

    for (var i = 0; i < sampleCount; i += 1) {
      final sample = view.getInt16(i * 2, Endian.little);
      sumSquares += sample * sample;
      final sign = sample >= 0 ? 1 : -1;
      if (i > 0 && sign != prevSign) {
        zeroCrossings += 1;
      }
      prevSign = sign;
    }

    final rms = sqrt(sumSquares / sampleCount);
    final zcr = zeroCrossings / sampleCount;
    final normalized = (rms / 8000.0).clamp(0.0, 1.0);
    return (rms: rms, zcr: zcr, normalizedLevel: normalized);
  }

  Future<void> dispose() async {
    if (_isCapturing) {
      await stopByUser();
    }
    await _source.dispose();
    await _levelController.close();
  }
}
