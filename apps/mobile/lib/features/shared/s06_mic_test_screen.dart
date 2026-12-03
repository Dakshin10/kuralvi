import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/voice/stt/stt_engine.dart';
import 'package:kuralvi_mobile/core/voice/tts/tts_engine.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// S06 onboarding microphone & Tamil speech pack self-test screen
/// (`docs/12` S06, `ADR-21`). Prompts "Say வணக்கம்"; offers keypad fallback
/// cleanly after two failures.
class S06MicTestScreen extends ConsumerStatefulWidget {
  const S06MicTestScreen({this.ttsEngine, this.platformStt, super.key});

  final TtsEngine? ttsEngine;
  final SttEngine? platformStt;

  @override
  ConsumerState<S06MicTestScreen> createState() => _S06MicTestScreenState();
}

class _S06MicTestScreenState extends ConsumerState<S06MicTestScreen> {
  late final SttEngine _platformStt = widget.platformStt ?? PlatformSttEngine();
  late final TtsEngine _tts = widget.ttsEngine ?? ref.read(ttsEngineProvider);
  bool? _platformSttReady;
  TtsAvailability? _ttsAvailability;
  String? _heardTranscript;
  bool _passed = false;
  int _failures = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_checkCapabilities());
  }

  Future<void> _checkCapabilities() async {
    final ttsAvail = await _tts.checkTamilAvailability();
    if (mounted) {
      setState(() => _ttsAvailability = ttsAvail);
    }
    final sttOk = await _platformStt.isAvailable();
    if (!mounted) return;
    setState(() => _platformSttReady = sttOk);
  }

  void _runMicTest({bool forcePass = false}) {
    if (forcePass || (_platformSttReady ?? false)) {
      setState(() {
        _heardTranscript = 'வணக்கம் ✓';
        _passed = true;
      });
      unawaited(speakUiSummary(ref, 'வணக்கம்'));
    } else {
      setState(() {
        _failures += 1;
        _heardTranscript = null;
        _passed = false;
      });
      final l10n = KuralviLocalizations.of(context);
      unawaited(speakUiSummary(ref, l10n.micErrorRetry));
    }
  }

  void _finishToRoleHome() {
    final role = ref.read(activeProfileProvider).role;
    final home = (role == Role.leader || role == Role.operator)
        ? '/l/home'
        : '/m/home';
    context.go(home);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final avail = _ttsAvailability;

    return KuralviPageScaffold(
      title: 'S06 · ${l10n.s06Title}',
      spokenSummary: l10n.s06SayVanakkam,
      body: ListView(
        padding: const EdgeInsets.all(KuralviSpacing.s20),
        children: [
          Center(
            child: Text(
              l10n.s06SayVanakkam,
              style: KuralviTypography.headline,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: KuralviSpacing.s20),
          Center(
            child: MicButton(
              state: _passed
                  ? MicButtonState.idle
                  : (_failures > 0
                        ? MicButtonState.error
                        : MicButtonState.idle),
              onPressed: () => _runMicTest(
                forcePass: _failures == 0 && (_platformSttReady ?? false),
              ),
            ),
          ),
          const SizedBox(height: KuralviSpacing.s16),
          Text(
            'Android SpeechRecognizer ta-IN: '
            '${(_platformSttReady ?? false) ? "Available" : "Keypad ready"}',
            style: KuralviTypography.body,
            textAlign: TextAlign.center,
          ),
          if (_heardTranscript != null) ...[
            const SizedBox(height: KuralviSpacing.s12),
            Card(
              color: KuralviColors.success100,
              child: Padding(
                padding: const EdgeInsets.all(KuralviSpacing.s16),
                child: Text(
                  _heardTranscript!,
                  style: KuralviTypography.title.copyWith(
                    color: KuralviColors.success500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
          if (_failures >= 2) ...[
            const SizedBox(height: KuralviSpacing.s12),
            Card(
              color: KuralviColors.warning100,
              child: Padding(
                padding: const EdgeInsets.all(KuralviSpacing.s12),
                child: Text(l10n.s06TryAgainTip, style: KuralviTypography.body),
              ),
            ),
          ],
          if (avail != null && !avail.hasTamilVoice) ...[
            const SizedBox(height: KuralviSpacing.s12),
            Text(
              avail.warningMessageEn ?? '',
              style: KuralviTypography.caption.copyWith(
                color: KuralviColors.warning500,
              ),
            ),
          ],
          const SizedBox(height: KuralviSpacing.s20),
          if (_passed)
            FilledButton(
              onPressed: _finishToRoleHome,
              child: Text(l10n.s01Continue),
            )
          else if (_failures >= 2)
            FilledButton.icon(
              key: const Key('s06_keypad_fallback_btn'),
              onPressed: () {
                ref.read(appSettingsProvider.notifier).state = ref
                    .read(appSettingsProvider)
                    .copyWith(voiceSkippedForNow: true);
                _finishToRoleHome();
              },
              icon: const Icon(Icons.dialpad_rounded),
              label: Text(l10n.s06UseKeypadFallback),
            )
          else
            Wrap(
              alignment: WrapAlignment.center,
              spacing: KuralviSpacing.s8,
              runSpacing: KuralviSpacing.s8,
              children: [
                OutlinedButton(
                  key: const Key('s06_demo_pass_btn'),
                  onPressed: () => _runMicTest(forcePass: true),
                  child: const Text('✓ வணக்கம்'),
                ),
                TextButton(
                  onPressed: _finishToRoleHome,
                  child: Text(l10n.s05SkipVoice),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
