import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/app/bootstrap.dart';
import 'package:kuralvi_mobile/app/demo_config.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/core/voice/recorder/voice_recorder.dart';
import 'package:kuralvi_mobile/core/voice/stt/stt_engine.dart';
import 'package:kuralvi_mobile/core/voice/tts/tts_engine.dart';
import 'package:kuralvi_mobile/features/leader/l02_voice_intake_screen.dart';
import 'package:kuralvi_mobile/features/leader/l03_understood_order_screen.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

final class _RecordingTtsDriver implements TtsDriver {
  final List<String> spoken = <String>[];

  @override
  Future<List<Map<String, String>>> getVoices() async => const [
    {'name': 'ta-in-x-tam-local', 'locale': 'ta-IN'},
  ];

  @override
  Future<bool> isLanguageAvailable(String locale) async => true;

  @override
  Future<void> setLanguage(String locale) async {}

  @override
  Future<void> setSpeechRate(double rate) async {}

  @override
  Future<void> speak(String text) async {
    spoken.add(text);
  }

  @override
  Future<void> stop() async {}
}

final class _FakePcmSource implements PcmAudioSource {
  final StreamController<Uint8List> controller =
      StreamController<Uint8List>.broadcast();

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<Stream<Uint8List>> startStream({
    required int sampleRate,
    required int channels,
  }) async => controller.stream;

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {
    await controller.close();
  }
}

final class _FakeSttEngine implements SttEngine {
  _FakeSttEngine({required this.transcript});

  final String transcript;
  int calls = 0;

  @override
  String get name => 'fake_local_stt';

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<SttResult> transcribe(
    Uint8List pcm16Mono16k, {
    String locale = 'ta-IN',
  }) async {
    calls += 1;
    return SttResult(
      transcript: transcript,
      confidence: 0.92,
      engineName: name,
    );
  }

  @override
  Future<void> unload() async {}
}

void main() {
  group('L02VoiceIntakeScreen full-screen green voice order intake', () {
    testWidgets(
      'renders top bar, 160px white-on-green VoiceOrb, Tamil example + TTS, '
      'TranscriptBubble, status line, and no bottom nav/FAB',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final ttsDriver = _RecordingTtsDriver();

        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('l02_ui_scope'),
            overrides: [
              activeProfileProvider.overrideWith(
                (ref) => const ActiveProfile(
                  id: 'mem_kavitha',
                  name: 'Kavitha R',
                  role: Role.leader,
                ),
              ),
              localeProvider.overrideWith((ref) => const Locale('en')),
              ttsEngineProvider.overrideWithValue(
                DeviceTtsEngine(driver: ttsDriver),
              ),
            ],
            child: const KuralviMobileApp(
              key: ValueKey('l02_ui_app'),
              initialLocation: '/l/intake',
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(L02VoiceIntakeScreen), findsOneWidget);
        expect(find.text('SHG Assistant'), findsOneWidget);
        expect(find.byKey(const Key('l02_close_btn')), findsOneWidget);
        expect(find.byType(BottomAppBar), findsNothing);

        final orbWidget = tester.widget<VoiceOrb>(
          find.byKey(const Key('l02_voice_orb')),
        );
        expect(orbWidget.size, 160);
        expect(orbWidget.onDarkSurface, isTrue);

        expect(find.text('Tap and speak your order'), findsOneWidget);
        expect(
          find.textContaining('நமக்கு 500 பை ஆர்டர் வந்திருக்கு'),
          findsOneWidget,
        );
        expect(find.byType(TranscriptBubble), findsOneWidget);
        expect(find.text('Type instead'), findsOneWidget);
        expect(find.text('On-device (offline)'), findsOneWidget);
        expect(find.byKey(const Key('l02_use_sample_btn')), findsNothing);

        // Example speaker button plays the Tamil example via TTS
        await tester.tap(find.byKey(const Key('l02_example_speak_btn')));
        await tester.pump();
        expect(
          ttsDriver.spoken.last,
          L02VoiceIntakeScreen.sampleTamilUtterance,
        );
      },
    );

    testWidgets(
      'shows Cloud (Groq) when online & cloud consented; tapping orb listens '
      'with WaveformBar, auto-stops after 2s silence, and navigates to L03',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final source = _FakePcmSource();
        final stt = _FakeSttEngine(
          transcript: L02VoiceIntakeScreen.sampleTamilUtterance,
        );

        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('l02_stt_scope'),
            overrides: [
              activeProfileProvider.overrideWith(
                (ref) => const ActiveProfile(
                  id: 'mem_kavitha',
                  name: 'Kavitha R',
                  role: Role.leader,
                ),
              ),
              localeProvider.overrideWith((ref) => const Locale('ta')),
              onlineConnectivityProvider.overrideWith((ref) => true),
              cloudAiAvailableProvider.overrideWith((ref) => true),
              appSettingsProvider.overrideWith(
                (ref) => const AppSettingsState(cloudAiConsented: true),
              ),
              localSttEngineProvider.overrideWithValue(stt),
              voiceRecorderFactoryProvider.overrideWithValue(
                () => VoiceRecorder(
                  source: source,
                  silenceTimeout: const Duration(seconds: 2),
                  armWallClockTimers: true,
                ),
              ),
            ],
            child: const KuralviMobileApp(
              key: ValueKey('l02_stt_app'),
              initialLocation: '/l/intake',
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Cloud (Groq)'), findsOneWidget);

        // Tap orb -> listening state shows pulsing orb, WaveformBar, Tamil
        // listening caption, and hides idle example chip
        await tester.tap(find.byKey(const Key('l02_voice_orb')));
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.byKey(const Key('l02_waveform_bar')), findsOneWidget);
        expect(find.text('கேட்கிறேன்…'), findsOneWidget);
        expect(find.byKey(const Key('l02_example_chip')), findsNothing);

        // Advance past 2s silence timeout -> STT runs -> L03 ConfirmCard opens
        await tester.pump(const Duration(seconds: 2));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump();
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pumpAndSettle();

        expect(stt.calls, 1);
        expect(find.byType(L03UnderstoodOrderScreen), findsOneWidget);
        expect(find.text('500'), findsOneWidget);
        expect(find.text('20 days'), findsOneWidget);
        expect(find.textContaining('₹70 / unit'), findsOneWidget);
      },
    );

    testWidgets(
      'keeps transcript and shows amber hint when quantity cannot be parsed',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final source = _FakePcmSource();
        final stt = _FakeSttEngine(transcript: 'bags needed urgently soon');

        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('l02_fail_scope'),
            overrides: [
              activeProfileProvider.overrideWith(
                (ref) => const ActiveProfile(
                  id: 'mem_kavitha',
                  name: 'Kavitha R',
                  role: Role.leader,
                ),
              ),
              localeProvider.overrideWith((ref) => const Locale('en')),
              localSttEngineProvider.overrideWithValue(stt),
              voiceRecorderFactoryProvider.overrideWithValue(
                () => VoiceRecorder(
                  source: source,
                  silenceTimeout: const Duration(seconds: 2),
                  armWallClockTimers: true,
                ),
              ),
            ],
            child: const KuralviMobileApp(
              key: ValueKey('l02_fail_app'),
              initialLocation: '/l/intake',
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tap orb to listen, then tap again to stop
        await tester.tap(find.byKey(const Key('l02_voice_orb')));
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tap(find.byKey(const Key('l02_voice_orb')));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump();
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pumpAndSettle();

        expect(find.byType(L02VoiceIntakeScreen), findsOneWidget);
        expect(find.byType(L03UnderstoodOrderScreen), findsNothing);
        expect(
          find.text("I couldn't catch the quantity. Please say it again."),
          findsOneWidget,
        );
        expect(
          find.textContaining('bags needed urgently soon'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'kDemoMode reveals Use sample button, navigates to L03, and renders '
      'cleanly at 200% text scale',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('l02_demo_scope'),
            overrides: [
              activeProfileProvider.overrideWith(
                (ref) => const ActiveProfile(
                  id: 'mem_kavitha',
                  name: 'Kavitha R',
                  role: Role.leader,
                ),
              ),
              localeProvider.overrideWith((ref) => const Locale('en')),
              demoModeProvider.overrideWith((ref) => true),
            ],
            child: const MediaQuery(
              data: MediaQueryData(
                size: Size(360, 800),
                textScaler: TextScaler.linear(2),
              ),
              child: KuralviMobileApp(
                key: ValueKey('l02_demo_app'),
                initialLocation: '/l/intake',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.scrollUntilVisible(
          find.byKey(const Key('l02_use_sample_btn')),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.byKey(const Key('l02_use_sample_btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('l02_use_sample_btn')));
        await tester.pumpAndSettle();

        expect(find.byType(L03UnderstoodOrderScreen), findsOneWidget);
      },
    );
  });
}
