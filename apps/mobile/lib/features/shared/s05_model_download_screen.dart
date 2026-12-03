import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/models/model_registry.dart';
import 'package:kuralvi_mobile/core/voice/tts/tts_engine.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// S05 onboarding model pack download & Tamil voice verification screen
/// (`docs/12` S05, `docs/06` §6).
class S05ModelDownloadScreen extends StatefulWidget {
  const S05ModelDownloadScreen({this.ttsEngine, super.key});

  final TtsEngine? ttsEngine;

  @override
  State<S05ModelDownloadScreen> createState() => _S05ModelDownloadScreenState();
}

class _S05ModelDownloadScreenState extends State<S05ModelDownloadScreen> {
  late final TtsEngine _tts = widget.ttsEngine ?? DeviceTtsEngine();
  bool _wifiOnly = true;
  TtsAvailability? _ttsAvailability;
  DeviceTier _tier = DeviceTier.t2;

  @override
  void initState() {
    super.initState();
    unawaited(_loadDiagnostics());
  }

  Future<void> _loadDiagnostics() async {
    final avail = await _tts.checkTamilAvailability();
    if (!mounted) return;
    setState(() {
      _ttsAvailability = avail;
      _tier = DeviceTier.t2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final avail = _ttsAvailability;
    return KuralviPageScaffold(
      title: 'S05 · Model download',
      body: ListView(
        padding: const EdgeInsets.all(KuralviSpacing.s20),
        children: [
          Text(
            'Detected tier: ${_tier.name.toUpperCase()}',
            style: KuralviTypography.title,
          ),
          const SizedBox(height: KuralviSpacing.s12),
          SwitchListTile(
            title: const Text('Wi-Fi only model download'),
            value: _wifiOnly,
            onChanged: (v) => setState(() => _wifiOnly = v),
          ),
          if (avail != null && !avail.hasTamilVoice) ...[
            const SizedBox(height: KuralviSpacing.s12),
            Container(
              padding: const EdgeInsets.all(KuralviSpacing.s12),
              decoration: BoxDecoration(
                color: KuralviColors.warning100,
                borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
              ),
              child: Text(
                '${avail.warningMessageTa}\n${avail.warningMessageEn}',
                style: KuralviTypography.body,
              ),
            ),
          ],
          const SizedBox(height: KuralviSpacing.s16),
          const Text(
            'Café operator USB/SD side-load supported with SHA-256 verification.',
            style: KuralviTypography.caption,
          ),
        ],
      ),
    );
  }
}
