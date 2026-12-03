import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

enum VoiceEarcon { start, stop, saved, error }

const Map<VoiceEarcon, String> kEarconAssets = <VoiceEarcon, String>{
  VoiceEarcon.start: 'assets/audio/earcon_start.wav',
  VoiceEarcon.stop: 'assets/audio/earcon_stop.wav',
  VoiceEarcon.saved: 'assets/audio/earcon_saved.wav',
  VoiceEarcon.error: 'assets/audio/earcon_error.wav',
};

const Map<String, String> kFixedPhraseAudioAssets = <String, String>{
  'say_again_ta': 'assets/audio/phrase_say_again_ta.wav',
  'saved_ta': 'assets/audio/phrase_saved_ta.wav',
};

final class TtsAvailability {
  const TtsAvailability({
    required this.hasTamilVoice,
    required this.availableVoices,
    this.warningMessageTa,
    this.warningMessageEn,
  });

  final bool hasTamilVoice;
  final List<String> availableVoices;
  final String? warningMessageTa;
  final String? warningMessageEn;
}

abstract interface class TtsDriver {
  Future<List<Map<String, String>>> getVoices();

  Future<bool> isLanguageAvailable(String locale);

  Future<void> setLanguage(String locale);

  Future<void> setSpeechRate(double rate);

  Future<void> speak(String text);

  Future<void> stop();
}

final class FlutterTtsDriver implements TtsDriver {
  FlutterTtsDriver({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;

  @override
  Future<List<Map<String, String>>> getVoices() async {
    try {
      final raw = await _tts.getVoices;
      if (raw is! List) return const <Map<String, String>>[];
      return raw
          .whereType<Map<Object?, Object?>>()
          .map(
            (m) => <String, String>{
              for (final entry in m.entries)
                '${entry.key}': '${entry.value ?? ''}',
            },
          )
          .toList(growable: false);
    } on MissingPluginException {
      return const <Map<String, String>>[];
    } on PlatformException {
      return const <Map<String, String>>[];
    }
  }

  @override
  Future<bool> isLanguageAvailable(String locale) async {
    try {
      final res = await _tts.isLanguageAvailable(locale);
      return res == true || res == 1;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> setLanguage(String locale) async {
    try {
      await _tts.setLanguage(locale);
    } on MissingPluginException {
      // No-op when running headless without platform plugin channel.
    } on PlatformException {
      // No-op when platform TTS is unavailable.
    }
  }

  @override
  Future<void> setSpeechRate(double rate) async {
    try {
      await _tts.setSpeechRate(rate);
    } on MissingPluginException {
      // No-op on headless test host.
    } on PlatformException {
      // No-op when platform TTS is unavailable.
    }
  }

  @override
  Future<void> speak(String text) async {
    try {
      await _tts.speak(text);
    } on MissingPluginException {
      // No-op on headless test host.
    } on PlatformException {
      // No-op when platform TTS is unavailable.
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } on MissingPluginException {
      // No-op on headless test host.
    } on PlatformException {
      // No-op when platform TTS is unavailable.
    }
  }
}

/// Strategy interface for reading confirmations and alerts aloud (`docs/03` §11).
abstract interface class TtsEngine {
  Future<TtsAvailability> checkTamilAvailability();

  Future<void> speak(
    String text, {
    String locale = 'ta-IN',
    double speechRate = 0.45,
  });

  Future<void> playEarcon(VoiceEarcon earcon);

  Future<void> stop();
}

typedef AssetAudioHook = Future<void> Function(String assetPath);

/// On-device TTS powered by Android/system voices (`flutter_tts`) + bundled
/// WAV earcons (`docs/06` §2.3, `docs/15` §6).
final class DeviceTtsEngine implements TtsEngine {
  DeviceTtsEngine({
    TtsDriver? driver,
    AssetAudioHook? onPlayAsset,
  }) : _driver = driver ?? FlutterTtsDriver(),
       _onPlayAsset = onPlayAsset;

  final TtsDriver _driver;
  final AssetAudioHook? _onPlayAsset;

  @override
  Future<TtsAvailability> checkTamilAvailability() async {
    final voices = await _driver.getVoices();
    final tamilVoices = voices
        .where(
          (v) => (v['locale'] ?? '').toLowerCase().startsWith('ta'),
        )
        .map((v) => v['name'] ?? v['locale'] ?? 'ta-IN')
        .toList(growable: false);

    final langOk = await _driver.isLanguageAvailable('ta-IN');
    final hasTamil = tamilVoices.isNotEmpty || langOk;

    if (!hasTamil) {
      return const TtsAvailability(
        hasTamilVoice: false,
        availableVoices: <String>[],
        warningMessageTa:
            'ஆஃப்லைன் தமிழ் குரல் தொகுப்பு (ta-IN) இந்தக் கைபேசியில் இல்லை. '
            'அமைப்புகளில் பதிவிறக்கவும் அல்லது காட்சிப் பலகையைப் பார்க்கவும்.',
        warningMessageEn:
            'Offline Tamil voice pack (ta-IN) is missing on this phone. '
            'Download Google Speech Tamil voice in device settings.',
      );
    }

    return TtsAvailability(
      hasTamilVoice: true,
      availableVoices: tamilVoices,
    );
  }

  @override
  Future<void> speak(
    String text, {
    String locale = 'ta-IN',
    double speechRate = 0.45,
  }) async {
    await _driver.setLanguage(locale);
    await _driver.setSpeechRate(speechRate);
    await _driver.speak(text);
  }

  @override
  Future<void> playEarcon(VoiceEarcon earcon) async {
    final assetPath = kEarconAssets[earcon];
    if (assetPath != null && _onPlayAsset != null) {
      await _onPlayAsset(assetPath);
    }
  }

  Future<void> playFixedPhrase(String key) async {
    final assetPath = kFixedPhraseAudioAssets[key];
    if (assetPath != null && _onPlayAsset != null) {
      await _onPlayAsset(assetPath);
    }
  }

  @override
  Future<void> stop() => _driver.stop();
}
