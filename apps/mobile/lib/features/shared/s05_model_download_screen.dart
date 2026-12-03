import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/models/model_registry.dart';
import 'package:kuralvi_mobile/core/voice/tts/tts_engine.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// S05 onboarding model pack download & Tamil voice verification screen
/// (`docs/12` S05, `docs/06` §6).
class S05ModelDownloadScreen extends ConsumerStatefulWidget {
  const S05ModelDownloadScreen({this.ttsEngine, super.key});

  final TtsEngine? ttsEngine;

  @override
  ConsumerState<S05ModelDownloadScreen> createState() =>
      _S05ModelDownloadScreenState();
}

class _S05ModelDownloadScreenState
    extends ConsumerState<S05ModelDownloadScreen> {
  late final TtsEngine _tts = widget.ttsEngine ?? ref.read(ttsEngineProvider);
  TtsAvailability? _ttsAvailability;
  DeviceTier _tier = DeviceTier.t2;
  double _progress = 0;
  bool _downloading = false;
  bool _packReady = false;
  String? _statusMessage;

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

  Future<void> _simulateDownload({required bool sideLoad}) async {
    setState(() {
      _downloading = true;
      _progress = 0.25;
      _statusMessage = sideLoad
          ? 'JanAI Café USB/SD side-load SHA-256 verifying...'
          : 'Downloading IndicConformer-ta int8 (180 MB)...';
    });
    await Future<void>.delayed(const Duration(milliseconds: 80));
    if (!mounted) return;
    setState(() => _progress = 1.0);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (!mounted) return;
    setState(() {
      _downloading = false;
      _packReady = true;
      _statusMessage = 'Standard voice pack ready ✓';
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final avail = _ttsAvailability;
    final wifiOnly = ref.watch(appSettingsProvider).wifiOnlyDownloads;

    return KuralviPageScaffold(
      title: 'S05 · ${l10n.s05Title}',
      spokenSummary: '${l10n.s05Title}. ${_tier.name.toUpperCase()}',
      body: ListView(
        padding: const EdgeInsets.all(KuralviSpacing.s20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(KuralviSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Detected tier: ${_tier.name.toUpperCase()} '
                    '(4 GB — Standard voice pack, 180 MB)',
                    style: KuralviTypography.title,
                  ),
                  const SizedBox(height: KuralviSpacing.s12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.s05WifiOnly),
                    value: wifiOnly,
                    onChanged: (v) {
                      ref.read(appSettingsProvider.notifier).state = ref
                          .read(appSettingsProvider)
                          .copyWith(wifiOnlyDownloads: v);
                    },
                  ),
                  if (_downloading || _progress > 0) ...[
                    const SizedBox(height: KuralviSpacing.s8),
                    LinearProgressIndicator(value: _progress, minHeight: 10),
                  ],
                  if (_statusMessage != null) ...[
                    const SizedBox(height: KuralviSpacing.s8),
                    Text(_statusMessage!, style: KuralviTypography.caption),
                  ],
                ],
              ),
            ),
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
          FilledButton.icon(
            onPressed: _downloading
                ? null
                : () => _simulateDownload(sideLoad: false),
            icon: const Icon(Icons.download_rounded),
            label: Text(l10n.s05DownloadPack),
          ),
          const SizedBox(height: KuralviSpacing.s12),
          OutlinedButton.icon(
            onPressed: _downloading
                ? null
                : () => _simulateDownload(sideLoad: true),
            icon: const Icon(Icons.sd_storage_rounded),
            label: Text(l10n.s05SideLoadPack),
          ),
          const SizedBox(height: KuralviSpacing.s12),
          FilledButton(
            onPressed: _packReady ? () => context.go('/s06') : null,
            child: Text(l10n.s01Continue),
          ),
          const SizedBox(height: KuralviSpacing.s8),
          TextButton(
            onPressed: () {
              ref.read(appSettingsProvider.notifier).state = ref
                  .read(appSettingsProvider)
                  .copyWith(voiceSkippedForNow: true);
              context.go('/s06');
            },
            child: Text(l10n.s05SkipVoice),
          ),
        ],
      ),
    );
  }
}
