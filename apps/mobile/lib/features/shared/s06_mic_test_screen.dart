import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/voice/stt/stt_engine.dart';
import 'package:kuralvi_mobile/core/voice/tts/tts_engine.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// S06 onboarding microphone & Tamil speech pack self-test screen
/// (`docs/12` S06, `ADR-21`).
class S06MicTestScreen extends StatefulWidget {
  const S06MicTestScreen({
    this.ttsEngine,
    this.platformStt,
    super.key,
  });

  final TtsEngine? ttsEngine;
  final SttEngine? platformStt;

  @override
  State<S06MicTestScreen> createState() => _S06MicTestScreenState();
}

class _S06MicTestScreenState extends State<S06MicTestScreen> {
  late final SttEngine _platformStt = widget.platformStt ?? PlatformSttEngine();
  late final TtsEngine _tts = widget.ttsEngine ?? DeviceTtsEngine();
  bool? _platformSttReady;
  TtsAvailability? _ttsAvailability;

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

  @override
  Widget build(BuildContext context) {
    final avail = _ttsAvailability;
    return KuralviPageScaffold(
      title: 'S06 · Mic test',
      body: Padding(
        padding: const EdgeInsets.all(KuralviSpacing.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Say "வணக்கம்"', style: KuralviTypography.headline),
            const SizedBox(height: KuralviSpacing.s16),
            Text(
              'Android SpeechRecognizer ta-IN: '
              '${(_platformSttReady ?? false) ? "Available" : "Keypad ready"}',
              style: KuralviTypography.body,
            ),
            if (avail != null && !avail.hasTamilVoice) ...[
              const SizedBox(height: KuralviSpacing.s12),
              Text(
                avail.warningMessageEn ?? '',
                style: KuralviTypography.caption.copyWith(
                  color: KuralviColors.warning500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
