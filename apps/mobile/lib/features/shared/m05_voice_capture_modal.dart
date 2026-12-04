import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/core/voice/nlu/grammar.dart';
import 'package:kuralvi_mobile/core/voice/nlu/nlu_router.dart';
import 'package:kuralvi_mobile/core/voice/recorder/voice_recorder.dart';
import 'package:kuralvi_mobile/core/voice/stt/stt_engine.dart';
import 'package:kuralvi_mobile/core/voice/tts/tts_engine.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// Pure presentation widget for M05 Voice Capture fullscreen dim modal
/// (`docs/12` M05, `docs/15` §6).
class M05VoiceCaptureModal extends StatelessWidget {
  const M05VoiceCaptureModal({
    required this.intentHint,
    required this.isListening,
    required this.audioLevel,
    required this.partialTranscript,
    required this.onStopPressed,
    required this.onTypeInsteadPressed,
    this.onStartPressed,
    this.errorText,
    this.showOfflineVoiceChip = false,
    super.key,
  });

  static const Key levelMeterKey = Key('m05_level_meter');
  static const Key stopButtonKey = Key('m05_stop_button');
  static const Key typeInsteadButtonKey = Key('m05_type_instead_button');

  final String intentHint;
  final bool isListening;
  final double audioLevel;
  final String partialTranscript;
  final VoidCallback onStopPressed;
  final VoidCallback onTypeInsteadPressed;
  final VoidCallback? onStartPressed;
  final String? errorText;
  final bool showOfflineVoiceChip;

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final isTamil = Localizations.localeOf(context).languageCode == 'ta';
    final example = intentHint == 'create_order'
        ? (isTamil
              ? 'எ.கா: "500 பை ஆர்டர், 20 நாள், பைக்கு 100 ரூபாய்"'
              : 'Try: "500 bags, 20 days, 100 rupees per bag"')
        : (isTamil
              ? 'எ.கா: "இன்று 30 பைகள் முடித்தேன்"'
              : 'Try: "Finished 30 bags today"');

    return ColoredBox(
      color: KuralviColors.overlay,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(KuralviSpacing.s24),
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: KuralviSpacing.s8,
                  runSpacing: KuralviSpacing.s4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Text(
                      'M05 · ${l10n.micListening}',
                      style: KuralviTypography.caption.copyWith(
                        color: KuralviColors.surface,
                      ),
                    ),
                    if (showOfflineVoiceChip)
                      Chip(
                        key: const Key('offline_voice_still_works_chip'),
                        avatar: const Icon(Icons.wifi_off_rounded, size: 16),
                        label: Text(l10n.offlineVoiceChip),
                      ),
                  ],
                ),
              ),
              const Spacer(),
              MicButton(
                state: errorText != null
                    ? MicButtonState.error
                    : (isListening
                          ? MicButtonState.listening
                          : MicButtonState.idle),
                audioLevel: audioLevel,
                onPressed: isListening ? onStopPressed : onStartPressed,
              ),
              const SizedBox(height: KuralviSpacing.s20),
              _LevelMeterBars(key: levelMeterKey, level: audioLevel),
              const SizedBox(height: KuralviSpacing.s16),
              Text(
                example,
                textAlign: TextAlign.center,
                style: KuralviTypography.body.copyWith(
                  color: KuralviColors.surface,
                ),
              ),
              if (partialTranscript.isNotEmpty) ...[
                const SizedBox(height: KuralviSpacing.s16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(KuralviSpacing.s16),
                  decoration: BoxDecoration(
                    color: KuralviColors.surface,
                    borderRadius: BorderRadius.circular(
                      KuralviSpacing.radiusCard,
                    ),
                  ),
                  child: Text(partialTranscript, style: KuralviTypography.body),
                ),
              ],
              if (errorText != null) ...[
                const SizedBox(height: KuralviSpacing.s12),
                Text(
                  errorText!,
                  textAlign: TextAlign.center,
                  style: KuralviTypography.body.copyWith(
                    color: KuralviColors.warning500,
                  ),
                ),
              ],
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: KuralviSpacing.minTouchMember,
                child: FilledButton.icon(
                  key: stopButtonKey,
                  onPressed: isListening ? onStopPressed : onStartPressed,
                  icon: Icon(
                    isListening ? Icons.stop_rounded : Icons.mic_rounded,
                  ),
                  label: Text(
                    isListening
                        ? (isTamil ? 'நிறுத்து (Stop)' : 'Stop listening')
                        : l10n.micTapToSpeak,
                  ),
                ),
              ),
              const SizedBox(height: KuralviSpacing.s12),
              SizedBox(
                width: double.infinity,
                height: KuralviSpacing.minTouchMember,
                child: OutlinedButton.icon(
                  key: typeInsteadButtonKey,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: KuralviColors.surface,
                    side: const BorderSide(color: KuralviColors.surface),
                  ),
                  onPressed: onTypeInsteadPressed,
                  icon: const Icon(Icons.keyboard_alt_outlined),
                  label: Text(
                    isTamil
                        ? 'சிக்கலா? தட்டச்சு செய்யவும்'
                        : 'Having trouble? Type instead',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelMeterBars extends StatelessWidget {
  const _LevelMeterBars({required this.level, super.key});

  final double level;

  @override
  Widget build(BuildContext context) {
    final clamped = level.clamp(0.05, 1.0);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 7; i += 1) ...[
          Container(
            width: 8,
            height: 14 + (clamped * 34 * (1 - ((i - 3).abs() * 0.16))),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: KuralviColors.primary200,
              borderRadius: BorderRadius.circular(KuralviSpacing.radiusChip),
            ),
          ),
        ],
      ],
    );
  }
}

/// Interactive voice capture & rules NLU confirmation screen backing `/m/speak`.
class M05VoiceCaptureScreen extends ConsumerStatefulWidget {
  const M05VoiceCaptureScreen({
    this.intentHint = 'general',
    this.sttRouter,
    this.ttsEngine,
    this.recorder,
    this.slmHook,
    this.cloudHook,
    this.cloudAiConsented = false,
    this.isOnline = false,
    super.key,
  });

  final String intentHint;
  final SttRouter? sttRouter;
  final TtsEngine? ttsEngine;
  final VoiceRecorder? recorder;
  final SlmExtractorHook? slmHook;
  final CloudNluHook? cloudHook;
  final bool cloudAiConsented;
  final bool isOnline;

  @override
  ConsumerState<M05VoiceCaptureScreen> createState() =>
      _M05VoiceCaptureScreenState();
}

class _M05VoiceCaptureScreenState extends ConsumerState<M05VoiceCaptureScreen> {
  late final VoiceRecorder _recorder =
      widget.recorder ?? VoiceRecorder(armWallClockTimers: true);
  late final bool _ownsRecorder = widget.recorder == null;
  late final TtsEngine _tts = widget.ttsEngine ?? DeviceTtsEngine();
  late final NluRouter _nlu = NluRouter(
    grammar: const RulesNluGrammar(),
    slmHook: widget.slmHook,
    cloudHook: widget.cloudHook ?? ref.read(cloudNluHookProvider),
  );
  final TextEditingController _typeController = TextEditingController();

  bool _isListening = false;
  bool _showKeypad = false;
  double _level = 0;
  String _transcript = '';
  NluRoutingResult? _routingResult;
  String? _errorText;
  StreamSubscription<double>? _levelSub;

  @override
  void initState() {
    super.initState();
    _levelSub = _recorder.levelStream.listen((lvl) {
      if (mounted) {
        setState(() => _level = lvl);
      }
    });
  }

  @override
  void dispose() {
    unawaited(_levelSub?.cancel());
    if (_ownsRecorder) {
      unawaited(_recorder.dispose());
    }
    _typeController.dispose();
    super.dispose();
  }

  Future<void> _startCapture() async {
    final sw = Stopwatch()..start();
    setState(() {
      _errorText = null;
      _routingResult = null;
      _transcript = '';
    });
    try {
      await _recorder.startFromUserTap();
      await _tts.playEarcon(VoiceEarcon.start);
      if (mounted) {
        setState(() => _isListening = true);
      }
      final capture = await _recorder.waitForStop();
      await _tts.playEarcon(VoiceEarcon.stop);
      if (!mounted) return;
      setState(() => _isListening = false);

      final cloudStt = ref.read(cloudSttEngineProvider);
      final router =
          widget.sttRouter ??
          (cloudStt != null
              ? SttRouter(
                  primaryLocal: PlatformSttEngine(),
                  platformFallback: PlatformSttEngine(),
                  cloudFallback: cloudStt,
                )
              : null);
      if (capture.pcm16Mono16k.isEmpty || router == null) {
        setState(() => _showKeypad = true);
        return;
      }

      final budgetExhausted = ref.read(cloudAiBudgetExhaustedProvider);
      final settingsConsented = ref.read(appSettingsProvider).cloudAiConsented;
      final online = widget.isOnline && !budgetExhausted;
      final consented = widget.cloudAiConsented || settingsConsented;

      final sttOutcome = await router.transcribeWithRetry(
        pcm16Mono16k: capture.pcm16Mono16k,
        cloudAiConsented: consented,
        isOnline: online,
      );
      if (!mounted) return;
      if (sttOutcome.shouldOpenKeypad || !sttOutcome.result.isValid) {
        await _tts.playEarcon(VoiceEarcon.error);
        if (!mounted) return;
        setState(() {
          _transcript = sttOutcome.result.transcript;
          _showKeypad = true;
        });
        return;
      }

      final outcome = await _nlu.route(
        transcript: sttOutcome.result.transcript,
        sttConfidence: sttOutcome.result.confidence,
        sttEngine: sttOutcome.engineUsed,
        cloudAiConsented: consented,
        isOnline: online,
        elapsedMs: sw.elapsedMilliseconds,
        expectedIntentHint: widget.intentHint,
      );
      if (!mounted) return;
      setState(() {
        _transcript = sttOutcome.result.transcript;
        _routingResult = outcome;
        _showKeypad = false;
      });
    } on Object catch (err) {
      if (!mounted) return;
      setState(() {
        _isListening = false;
        _errorText = '$err';
      });
    }
  }

  Future<void> _stopCapture() async {
    await _recorder.stopByUser();
  }

  Future<void> _parseTypedTranscript(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final outcome = await _nlu.route(
      transcript: trimmed,
      sttConfidence: 1,
      sttEngine: 'manual_keypad',
      cloudAiConsented: false,
      isOnline: false,
      elapsedMs: 10,
      expectedIntentHint: widget.intentHint,
    );
    if (!mounted) return;
    setState(() {
      _transcript = trimmed;
      _routingResult = outcome;
      _showKeypad = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final routing = _routingResult;
    final isTamil = Localizations.localeOf(context).languageCode == 'ta';

    if (routing != null) {
      final fields = routing.result.slots.entries
          .map(
            (e) => ConfirmField(
              label: e.key,
              value: '${e.value}',
              source: routing.sttEngine == 'manual_keypad'
                  ? FieldSource.typed
                  : FieldSource.voice,
              lowConfidence: routing.lowSttConfidence,
            ),
          )
          .toList(growable: false);

      return Scaffold(
        appBar: AppBar(title: const Text('M05')),
        body: Padding(
          padding: const EdgeInsets.all(KuralviSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (routing.result.clarificationQuestionTa != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: KuralviSpacing.s12),
                  child: Text(
                    isTamil
                        ? routing.result.clarificationQuestionTa!
                        : (routing.result.clarificationQuestionEn ?? ''),
                    style: KuralviTypography.body,
                  ),
                ),
              ConfirmCard(
                transcript: _transcript,
                fields: fields.isNotEmpty
                    ? fields
                    : <ConfirmField>[
                        ConfirmField(
                          label: 'intent',
                          value: routing.result.intent.name,
                        ),
                      ],
                onShowAutoTts: () {
                  final summary = _buildReadbackTa(routing.result);
                  ref.read(lastSpokenTextProvider.notifier).state = summary;
                  unawaited(_tts.speak(summary));
                },
                onConfirm: () async {
                  await _tts.playEarcon(VoiceEarcon.saved);
                  if (context.mounted) Navigator.of(context).pop();
                },
                onEdit: () => setState(() => _showKeypad = true),
                onCancel: () => setState(() => _routingResult = null),
              ),
            ],
          ),
        ),
      );
    }

    if (_showKeypad) {
      return Scaffold(
        appBar: AppBar(title: const Text('M05 · Type')),
        body: Padding(
          padding: const EdgeInsets.all(KuralviSpacing.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _typeController,
                decoration: InputDecoration(
                  labelText: isTamil
                      ? 'விவரத்தைத் தட்டச்சு செய்க'
                      : 'Type command',
                ),
              ),
              const SizedBox(height: KuralviSpacing.s16),
              SizedBox(
                width: double.infinity,
                height: KuralviSpacing.minTouchMember,
                child: FilledButton(
                  onPressed: () => _parseTypedTranscript(_typeController.text),
                  child: Text(isTamil ? 'சரிபார்' : 'Parse'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final budgetExhausted = ref.watch(cloudAiBudgetExhaustedProvider);
    final online =
        (widget.isOnline || ref.watch(onlineConnectivityProvider)) &&
        !budgetExhausted;
    final consented =
        widget.cloudAiConsented ||
        ref.watch(appSettingsProvider).cloudAiConsented;

    return Scaffold(
      body: M05VoiceCaptureModal(
        intentHint: widget.intentHint,
        isListening: _isListening,
        audioLevel: _level,
        partialTranscript: _transcript,
        errorText: _errorText,
        showOfflineVoiceChip: !online || !consented || budgetExhausted,
        onStartPressed: _startCapture,
        onStopPressed: _stopCapture,
        onTypeInsteadPressed: () => setState(() => _showKeypad = true),
      ),
    );
  }

  String _buildReadbackTa(NluResult result) {
    if (result.clarificationQuestionTa != null) {
      return result.clarificationQuestionTa!;
    }
    if (result.intent == VoiceIntent.reportProgress) {
      final units = result.slots['units'] as int? ?? 0;
      return '$units பைகள் முடித்ததாகப் பதிவாகிறது. சரியா?';
    }
    if (result.intent == VoiceIntent.createOrder) {
      final quantity = result.slots['quantity'] as int? ?? 0;
      final days = result.slots['deadline_days'] as int? ?? 0;
      final rateRupees =
          result.slots['price_per_unit_rupees'] as int? ??
          result.slots['total_price_rupees'] as int? ??
          0;
      final spokenPrice = speakNumbers(rateRupees * 100);
      return '$quantity பைகள், $days நாட்கள், $spokenPrice. சரியா?';
    }
    return _transcript;
  }
}
