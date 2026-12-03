import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/models/model_registry.dart';
import 'package:kuralvi_mobile/core/voice/nlu/grammar.dart';
import 'package:kuralvi_mobile/core/voice/nlu/nlu_router.dart';
import 'package:kuralvi_mobile/core/voice/recorder/voice_recorder.dart';
import 'package:kuralvi_mobile/core/voice/stt/stt_engine.dart';
import 'package:kuralvi_mobile/core/voice/tts/tts_engine.dart';

Uint8List _pcmFrame({
  required int amplitude,
  required int samples,
  int freq = 400,
}) {
  final data = ByteData(samples * 2);
  for (var i = 0; i < samples; i++) {
    final sample = (amplitude * sin(2 * pi * freq * i / 16000)).round();
    data.setInt16(i * 2, sample, Endian.little);
  }
  return data.buffer.asUint8List();
}

final class _FakeAudioSource implements PcmAudioSource {
  final StreamController<Uint8List> _controller =
      StreamController<Uint8List>.broadcast();
  bool started = false;
  int? sampleRateHz;
  int? numChannels;

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<Stream<Uint8List>> startStream({
    required int sampleRate,
    required int channels,
  }) async {
    started = true;
    sampleRateHz = sampleRate;
    numChannels = channels;
    return _controller.stream;
  }

  void pushFrame(Uint8List bytes) => _controller.add(bytes);

  @override
  Future<void> stop() async {
    started = false;
  }

  @override
  Future<void> dispose() => _controller.close();
}

final class _FakeSttAdapter implements SttEngine {
  _FakeSttAdapter({
    required this.name,
    required this.outcomes,
    this.available = true,
  });

  @override
  final String name;
  final List<SttResult> outcomes;
  final bool available;
  int calls = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<SttResult> transcribe(
    Uint8List pcm16Mono16k, {
    String locale = 'ta-IN',
  }) async {
    calls += 1;
    final idx = min(calls - 1, outcomes.length - 1);
    return outcomes[idx];
  }

  @override
  Future<void> unload() async {}
}

final class _FakeTtsDriver implements TtsDriver {
  _FakeTtsDriver({required this.voices});

  List<Map<String, String>> voices;
  final List<String> spokenTexts = <String>[];
  String? currentLang;

  @override
  Future<List<Map<String, String>>> getVoices() async => voices;

  @override
  Future<bool> isLanguageAvailable(String locale) async =>
      voices.any((v) => v['locale']?.toLowerCase().startsWith('ta') ?? false);

  @override
  Future<void> setLanguage(String locale) async {
    currentLang = locale;
  }

  @override
  Future<void> setSpeechRate(double rate) async {}

  @override
  Future<void> speak(String text) async {
    spokenTexts.add(text);
  }

  @override
  Future<void> stop() async {}
}

void main() {
  group('VoiceRecorder + VAD invariants', () {
    test(
      'enforces explicit tap start, 16 kHz mono, 1.2s silence stop, 15s cap, '
      'and no persisted raw audio by default',
      () async {
        var now = DateTime.utc(2026, 12, 3, 10);
        final source = _FakeAudioSource();
        final recorder = VoiceRecorder(source: source, nowProvider: () => now);

        await expectLater(recorder.startInternalWithoutTap(), throwsStateError);

        await recorder.startFromUserTap();
        expect(source.started, isTrue);
        expect(source.sampleRateHz, 16000);
        expect(source.numChannels, 1);

        // Push voice frame (above noise gate)
        source.pushFrame(_pcmFrame(amplitude: 5000, samples: 1600));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(recorder.currentLevel, greaterThan(0.05));

        // Advance time with silence below noise gate > 1.2s -> auto-stops
        now = now.add(const Duration(milliseconds: 500));
        source.pushFrame(_pcmFrame(amplitude: 20, samples: 1600));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(recorder.isCapturing, isTrue);

        now = now.add(const Duration(milliseconds: 1300));
        source.pushFrame(_pcmFrame(amplitude: 15, samples: 1600));
        final capture = await recorder.waitForStop();
        expect(capture.stopReason, CaptureStopReason.silenceTimeout);
        expect(capture.persistedAudioFile, isNull);
        expect(capture.pcm16Mono16k, isNotEmpty);

        // Max 15s hard cap check
        now = DateTime.utc(2026, 12, 3, 11);
        await recorder.startFromUserTap();
        now = now.add(const Duration(seconds: 15, milliseconds: 100));
        source.pushFrame(_pcmFrame(amplitude: 5000, samples: 1600));
        final capped = await recorder.waitForStop();
        expect(capped.stopReason, CaptureStopReason.maxDurationReached);

        await recorder.dispose();
      },
    );
  });

  group('SttRouter retry->keypad & consent-off boundary', () {
    test(
      'retries once on low confidence then falls back to ManualKeypad',
      () async {
        final primary = _FakeSttAdapter(
          name: 'local_indic_conformer',
          outcomes: const <SttResult>[
            SttResult(
              transcript: '',
              confidence: 0.25,
              engineName: 'local_indic_conformer',
              errorMessage: 'low_conf',
            ),
            SttResult(
              transcript: 'தெரியலை',
              confidence: 0.40,
              engineName: 'local_indic_conformer',
            ),
          ],
        );
        final platform = _FakeSttAdapter(
          name: 'platform_android_ta',
          available: false,
          outcomes: const <SttResult>[],
        );
        final cloud = _FakeSttAdapter(
          name: 'cloud_groq_whisper',
          outcomes: const <SttResult>[
            SttResult(
              transcript: '500 பை',
              confidence: 0.92,
              engineName: 'cloud_groq_whisper',
            ),
          ],
        );

        final router = SttRouter(
          primaryLocal: primary,
          platformFallback: platform,
          cloudFallback: cloud,
        );

        // Consent OFF -> never touches cloud even on low confidence
        final result = await router.transcribeWithRetry(
          pcm16Mono16k: _pcmFrame(amplitude: 3000, samples: 1600),
          cloudAiConsented: false,
          isOnline: true,
        );
        expect(primary.calls, 2);
        expect(cloud.calls, 0);
        expect(result.shouldOpenKeypad, isTrue);
        expect(result.attempts, 2);
      },
    );
  });

  group('TtsEngine Tamil voice pack detection & assets', () {
    test('detects missing Tamil voice pack cleanly for S05/S06', () async {
      final driver = _FakeTtsDriver(
        voices: <Map<String, String>>[
          <String, String>{'name': 'en-us', 'locale': 'en-US'},
        ],
      );
      final tts = DeviceTtsEngine(driver: driver);
      final status = await tts.checkTamilAvailability();
      expect(status.hasTamilVoice, isFalse);
      expect(status.warningMessageTa, contains('தமிழ் குரல்'));
      expect(
        status.warningMessageEn?.toLowerCase(),
        contains('offline tamil voice'),
      );

      driver.voices = <Map<String, String>>[
        <String, String>{'name': 'ta-in-x-tac', 'locale': 'ta-IN'},
      ];
      final ok = await tts.checkTamilAvailability();
      expect(ok.hasTamilVoice, isTrue);
      expect(ok.warningMessageTa, isNull);

      expect(kEarconAssets[VoiceEarcon.start], endsWith('earcon_start.wav'));
      expect(kEarconAssets[VoiceEarcon.stop], endsWith('earcon_stop.wav'));
      expect(kEarconAssets[VoiceEarcon.saved], endsWith('earcon_saved.wav'));
      expect(kEarconAssets[VoiceEarcon.error], endsWith('earcon_error.wav'));
    });
  });

  group('ModelRegistry tiers, Wi-Fi/SHA256, side-load, idle & T1/T2 mutex', () {
    late KuralviDatabase db;
    late Directory tempDir;

    setUp(() async {
      db = KuralviDatabase.forTesting(NativeDatabase.memory());
      tempDir = await Directory.systemTemp.createTemp('kuralvi_model_reg_');
    });

    tearDown(() async {
      await db.close();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test(
      'detects RAM tiers T1/T2/T3 and enforces STT/SLM mutual exclusion',
      () async {
        expect(ModelRegistry.detectTier(3072), DeviceTier.t1);
        expect(ModelRegistry.detectTier(4096), DeviceTier.t2);
        expect(ModelRegistry.detectTier(6144), DeviceTier.t2);
        expect(ModelRegistry.detectTier(8192), DeviceTier.t3);

        var now = DateTime.utc(2026, 12, 3, 12);
        var sttUnloads = 0;
        var slmUnloads = 0;
        final reg = ModelRegistry(
          db: db,
          modelsRootDir: tempDir,
          totalRamMbProvider: () async => 4096, // T2
          isWifiProvider: () async => true,
          nowProvider: () => now,
        );

        expect(await reg.detectDeviceTier(), DeviceTier.t2);

        // Mutual exclusion: loading SLM unloads STT on T1/T2
        await reg.markLoaded(
          name: 'indicconformer-ta',
          kind: ModelKind.stt,
          onUnload: () async => sttUnloads += 1,
        );
        expect(reg.loadedSttModel, 'indicconformer-ta');

        await reg.markLoaded(
          name: 'gemma-3-1b-it',
          kind: ModelKind.slm,
          onUnload: () async => slmUnloads += 1,
        );
        expect(sttUnloads, 1);
        expect(reg.loadedSttModel, isNull);
        expect(reg.loadedSlmModel, 'gemma-3-1b-it');

        // 60 s idle timer unloads active model
        now = now.add(const Duration(seconds: 61));
        await reg.evictIdleModels();
        expect(slmUnloads, 1);
        expect(reg.loadedSlmModel, isNull);
      },
    );

    test(
      'Wi-Fi-only download, SHA-256 verification, and SD/USB side-load',
      () async {
        final payloadBytes = Uint8List.fromList(
          utf8.encode('fake-onnx-model-v1'),
        );
        final validSha = sha256Hex(payloadBytes);

        var onWifi = false;
        final reg = ModelRegistry(
          db: db,
          modelsRootDir: Directory('${tempDir.path}/store'),
          totalRamMbProvider: () async => 4096,
          isWifiProvider: () async => onWifi,
          chunkFetcher: (uri, offset) async => payloadBytes.sublist(offset),
        );

        final spec = ModelPackSpec(
          name: 'indicconformer-ta-int8',
          kind: ModelKind.stt,
          version: '1.0.0',
          minTier: DeviceTier.t1,
          downloadUrl: Uri.parse('https://models.kuralvi.test/icf-ta.onnx'),
          expectedSha256: validSha,
          expectedSizeBytes: payloadBytes.length,
          relativeFileName: 'icf-ta.onnx',
        );

        // Blocked on cellular when wifiOnly = true
        await expectLater(
          reg.downloadPack(spec),
          throwsA(isA<WifiRequiredException>()),
        );

        // Succeeds when on Wi-Fi and checks sha256
        onWifi = true;
        final path = await reg.downloadPack(spec);
        expect(File(path).readAsBytesSync(), payloadBytes);
        final dbEntry = await db.getModelRegistryEntry(spec.name);
        expect(dbEntry?.status, 'ready');
        expect(dbEntry?.sha256, validSha);

        // Corrupted side-load file rejected via SHA-256 mismatch
        final sdDir = Directory('${tempDir.path}/usb_pack')..createSync();
        File(
          '${sdDir.path}/icf-ta.onnx',
        ).writeAsBytesSync(utf8.encode('corrupted-data'));
        await expectLater(
          reg.sideLoadFromDirectory(spec, sdDir),
          throwsA(isA<ModelChecksumMismatchException>()),
        );

        // Valid side-load file succeeds for JanAI Cafe operator
        File('${sdDir.path}/icf-ta.onnx').writeAsBytesSync(payloadBytes);
        final sidePath = await reg.sideLoadFromDirectory(spec, sdDir);
        expect(File(sidePath).existsSync(), isTrue);
      },
    );
  });

  group('RulesNluGrammar route consistency sanity check', () {
    test(
      'pipeline end-to-end transcript -> rules NluRouter confirms cleanly',
      () async {
        final db = KuralviDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final router = NluRouter(grammar: const RulesNluGrammar(), db: db);
        final out = await router.route(
          transcript: '500 பை ஆர்டர், 20 நாள், பைக்கு 100 ரூபாய்',
          sttConfidence: 0.89,
          sttEngine: 'local_indic_conformer',
          cloudAiConsented: false,
          isOnline: false,
          elapsedMs: 510,
        );
        expect(out.requiresReadBack, isTrue);
        expect(out.result.intent, VoiceIntent.createOrder);
        expect(out.result.slots['quantity'], 500);
      },
    );
  });
}
