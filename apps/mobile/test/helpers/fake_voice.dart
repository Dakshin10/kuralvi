import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_mobile/core/voice/recorder/voice_recorder.dart';
import 'package:kuralvi_mobile/core/voice/stt/stt_engine.dart';

/// Microphone source that never emits audio; the recorder stops on timeout.
final class FakePcmSource implements PcmAudioSource {
  final StreamController<Uint8List> _controller =
      StreamController<Uint8List>.broadcast();

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<Stream<Uint8List>> startStream({
    required int sampleRate,
    required int channels,
  }) async => _controller.stream;

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {
    await _controller.close();
  }
}

/// STT engine that always returns [transcript].
final class FakeSttEngine implements SttEngine {
  FakeSttEngine(this.transcript);

  final String transcript;

  @override
  String get name => 'fake_local_stt';

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<SttResult> transcribe(
    Uint8List pcm16Mono16k, {
    String locale = 'ta-IN',
  }) async => SttResult(
    transcript: transcript,
    confidence: 0.95,
    engineName: 'fake_local_stt',
  );

  @override
  Future<void> unload() async {}
}

VoiceRecorder fakeVoiceRecorder() => VoiceRecorder(
  source: FakePcmSource(),
  silenceTimeout: const Duration(milliseconds: 50),
  armWallClockTimers: true,
);

/// Taps [mic], lets the fake recorder stop on its silence timeout, then
/// settles the UI.
Future<void> tapMicAndSettle(WidgetTester tester, Finder mic) async {
  await tester.tap(mic);
  await tester.pump(const Duration(milliseconds: 100));
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
}
