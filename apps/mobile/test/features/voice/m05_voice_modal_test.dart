import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/core/voice/recorder/voice_recorder.dart';
import 'package:kuralvi_mobile/core/voice/stt/stt_engine.dart';
import 'package:kuralvi_mobile/core/voice/tts/tts_engine.dart';
import 'package:kuralvi_mobile/features/shared/m05_voice_capture_modal.dart';
import 'package:kuralvi_mobile/features/shared/s05_model_download_screen.dart';
import 'package:kuralvi_mobile/features/shared/s06_mic_test_screen.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

Widget _wrapApp(Widget child, {ProviderContainer? container}) {
  final app = MaterialApp(
    key: ValueKey<Type>(child.runtimeType),
    theme: KuralviTheme.light(),
    locale: const Locale('ta'),
    supportedLocales: KuralviLocalizations.supportedLocales,
    localizationsDelegates: const [
      KuralviLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: child,
  );
  if (container != null) {
    return UncontrolledProviderScope(container: container, child: app);
  }
  return ProviderScope(child: app);
}

final class _EmptyTtsDriver implements TtsDriver {
  final List<String> spokenTexts = <String>[];

  @override
  Future<List<Map<String, String>>> getVoices() async =>
      const <Map<String, String>>[];

  @override
  Future<bool> isLanguageAvailable(String locale) async => false;

  @override
  Future<void> setLanguage(String locale) async {}

  @override
  Future<void> setSpeechRate(double rate) async {}

  @override
  Future<void> speak(String text) async {
    spokenTexts.add(text);
  }

  @override
  Future<void> stop() async {}
}

final class _FakeAudioSource implements PcmAudioSource {
  final StreamController<Uint8List> _controller =
      StreamController<Uint8List>.broadcast();

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<Stream<Uint8List>> startStream({
    required int sampleRate,
    required int channels,
  }) async => _controller.stream;

  void pushSpeechFrame() {
    const samples = 320;
    final frame = ByteData(samples * 2);
    for (var i = 0; i < samples; i += 1) {
      final v = (3000 * math.sin(2 * math.pi * 400 * i / 16000)).round();
      frame.setInt16(i * 2, v, Endian.little);
    }
    _controller.add(frame.buffer.asUint8List());
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() => _controller.close();
}

final class _StubSttEngine implements SttEngine {
  _StubSttEngine({required this.result, this.available = true});

  final SttResult result;
  final bool available;

  @override
  String get name => result.engineName;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<SttResult> transcribe(
    Uint8List pcm16Mono16k, {
    String locale = 'ta-IN',
  }) async => result;

  @override
  Future<void> unload() async {}
}

void main() {
  testWidgets(
    'M05 modal renders dim overlay, level meter, partial transcript, '
    'big Stop button, and type-instead fallback',
    (tester) async {
      var stopCalled = false;
      var typeInsteadCalled = false;

      await tester.pumpWidget(
        _wrapApp(
          M05VoiceCaptureModal(
            intentHint: 'report_progress',
            isListening: true,
            audioLevel: 0.72,
            partialTranscript: 'இன்று 30 பைகள்...',
            onStopPressed: () => stopCalled = true,
            onTypeInsteadPressed: () => typeInsteadCalled = true,
          ),
        ),
      );
      await tester.pump();

      expect(find.textContaining('M05'), findsOneWidget);
      expect(find.text('இன்று 30 பைகள்...'), findsOneWidget);
      expect(find.byKey(M05VoiceCaptureModal.levelMeterKey), findsOneWidget);
      expect(find.byKey(M05VoiceCaptureModal.stopButtonKey), findsOneWidget);
      expect(
        find.byKey(M05VoiceCaptureModal.typeInsteadButtonKey),
        findsOneWidget,
      );

      await tester.tap(find.byKey(M05VoiceCaptureModal.stopButtonKey));
      await tester.pump();
      expect(stopCalled, isTrue);

      await tester.tap(find.byKey(M05VoiceCaptureModal.typeInsteadButtonKey));
      await tester.pump();
      expect(typeInsteadCalled, isTrue);
    },
  );

  testWidgets(
    'M05 screen keypad fallback parses create_order to ConfirmCard and '
    'publishes spoken read-back',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final ttsDriver = _EmptyTtsDriver();

      await tester.pumpWidget(
        _wrapApp(
          M05VoiceCaptureScreen(
            ttsEngine: DeviceTtsEngine(driver: ttsDriver),
          ),
          container: container,
        ),
      );
      await tester.pump();

      await tester.tap(find.byKey(M05VoiceCaptureModal.typeInsteadButtonKey));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField),
        '500 பை ஆர்டர், 20 நாள், பைக்கு 100 ரூபாய்',
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(find.byType(ConfirmCard), findsOneWidget);
      expect(find.text('500'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
      expect(find.text('100'), findsOneWidget);
      expect(container.read(lastSpokenTextProvider), contains('500 பைகள்'));
      expect(ttsDriver.spokenTexts, isNotEmpty);
    },
  );

  testWidgets(
    'M05 screen keypad fallback parses report_progress to ConfirmCard and '
    'publishes spoken read-back',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final ttsDriver = _EmptyTtsDriver();

      await tester.pumpWidget(
        _wrapApp(
          M05VoiceCaptureScreen(
            intentHint: 'report_progress',
            ttsEngine: DeviceTtsEngine(driver: ttsDriver),
          ),
          container: container,
        ),
      );
      await tester.pump();

      await tester.tap(find.byKey(M05VoiceCaptureModal.typeInsteadButtonKey));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField),
        'இன்று 30 பைகள் முடித்தேன்',
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(find.byType(ConfirmCard), findsOneWidget);
      expect(find.text('30'), findsOneWidget);
      expect(container.read(lastSpokenTextProvider), contains('30 பைகள்'));
      expect(ttsDriver.spokenTexts, isNotEmpty);
    },
  );

  testWidgets(
    'M05 screen captures audio on tap, routes through SttRouter & NluRouter '
    'to ConfirmCard',
    (tester) async {
      final source = _FakeAudioSource();
      final recorder = VoiceRecorder(source: source);
      final playedAssets = <String>[];
      final ttsDriver = _EmptyTtsDriver();
      final tts = DeviceTtsEngine(
        driver: ttsDriver,
        onPlayAsset: (asset) async => playedAssets.add(asset),
      );
      final router = SttRouter(
        primaryLocal: _StubSttEngine(
          result: const SttResult(
            transcript: 'இன்று 30 பைகள் முடித்தேன்',
            confidence: 0.91,
            engineName: 'local_indic_conformer',
          ),
        ),
        platformFallback: PlatformSttEngine(),
      );

      await tester.pumpWidget(
        _wrapApp(
          M05VoiceCaptureScreen(
            intentHint: 'report_progress',
            recorder: recorder,
            sttRouter: router,
            ttsEngine: tts,
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byKey(M05VoiceCaptureModal.stopButtonKey));
      await tester.pump();
      await tester.pump();
      expect(recorder.isCapturing, isTrue);
      expect(find.textContaining('நிறுத்து'), findsOneWidget);

      source.pushSpeechFrame();
      await tester.pump();

      await tester.tap(find.byKey(M05VoiceCaptureModal.stopButtonKey));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
      await tester.pumpAndSettle();
      expect(recorder.isCapturing, isFalse);
      expect(find.byType(ConfirmCard), findsOneWidget);
      expect(find.text('30'), findsOneWidget);
      expect(playedAssets, contains(kEarconAssets[VoiceEarcon.start]));
      expect(playedAssets, contains(kEarconAssets[VoiceEarcon.stop]));

      await recorder.dispose();
    },
  );

  testWidgets(
    'S05 & S06 detect missing Tamil offline voice pack and platform STT state',
    (tester) async {
      final tts = DeviceTtsEngine(driver: _EmptyTtsDriver());
      final unavailableStt = _StubSttEngine(
        result: const SttResult(
          transcript: '',
          confidence: 0,
          engineName: 'platform_android_ta',
        ),
        available: false,
      );

      await tester.pumpWidget(
        _wrapApp(S05ModelDownloadScreen(ttsEngine: tts)),
      );
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.textContaining('Offline Tamil voice pack'), findsOneWidget);

      await tester.pumpWidget(
        _wrapApp(
          S06MicTestScreen(
            ttsEngine: tts,
            platformStt: unavailableStt,
          ),
        ),
      );
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.textContaining('வணக்கம்'), findsAtLeastNWidgets(1));
      expect(find.textContaining('Keypad ready'), findsOneWidget);
      expect(find.textContaining('Offline Tamil voice pack'), findsOneWidget);
    },
  );
}
