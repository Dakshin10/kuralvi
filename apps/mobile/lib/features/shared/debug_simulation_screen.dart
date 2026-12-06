import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kuralvi_mobile/app/demo_config.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// Debug-only simulation menu (`docs/20` step 4, Phase 6 #6) supporting
/// time travel, "make Jaya behind", and "reset demo".
class DebugSimulationScreen extends StatefulWidget {
  const DebugSimulationScreen({
    this.onTimeTravelDays,
    this.onMakeJayaBehind,
    this.onResetDemo,
    super.key,
  });

  final Future<String> Function(int days)? onTimeTravelDays;
  final Future<String> Function()? onMakeJayaBehind;
  final Future<String> Function()? onResetDemo;

  @override
  State<DebugSimulationScreen> createState() => _DebugSimulationScreenState();
}

class _DebugSimulationScreenState extends State<DebugSimulationScreen> {
  int _offsetDays = 0;
  String _statusMessage = 'Ready (Debug/Demo flavour)';
  bool _busy = false;

  Future<void> _runAction(Future<String> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await action();
      if (!mounted) return;
      setState(() => _statusMessage = result);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    assert(
      kDemoMode || kDebugMode,
      'DebugSimulationScreen must only run in demo or debug builds.',
    );
    return Scaffold(
      appBar: const KuralviHeader(
        title: 'Demo Simulation Menu',
        showBack: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        children: [
          Wrap(
            spacing: KuralviSpacing.s8,
            runSpacing: KuralviSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const SandboxBadge(),
              StatusChip(
                kind: StatusChipKind.onTrack,
                labelOverride: 'Offset +$_offsetDays d',
              ),
            ],
          ),
          const SizedBox(height: KuralviSpacing.s8),
          Text(_statusMessage, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: KuralviSpacing.s16),
          FilledButton.icon(
            onPressed: _busy
                ? null
                : () => _runAction(() async {
                    _offsetDays += 1;
                    if (widget.onTimeTravelDays != null) {
                      return widget.onTimeTravelDays!(1);
                    }
                    return 'Time travelled +1 day (total +$_offsetDays d)';
                  }),
            icon: const Icon(Icons.fast_forward),
            label: const Text('Time travel +1 day'),
          ),
          const SizedBox(height: KuralviSpacing.s12),
          FilledButton.icon(
            onPressed: _busy
                ? null
                : () => _runAction(() async {
                    _offsetDays += 3;
                    if (widget.onTimeTravelDays != null) {
                      return widget.onTimeTravelDays!(3);
                    }
                    return 'Time travelled +3 days (total +$_offsetDays d)';
                  }),
            icon: const Icon(Icons.skip_next),
            label: const Text('Time travel +3 days'),
          ),
          const SizedBox(height: KuralviSpacing.s12),
          OutlinedButton.icon(
            onPressed: _busy
                ? null
                : () => _runAction(() async {
                    if (widget.onMakeJayaBehind != null) {
                      return widget.onMakeJayaBehind!();
                    }
                    return 'Jaya marked behind; alert & proposal queued';
                  }),
            icon: const Icon(Icons.warning_amber_rounded),
            label: const Text('Make Jaya behind'),
          ),
          const SizedBox(height: KuralviSpacing.s12),
          OutlinedButton.icon(
            onPressed: _busy
                ? null
                : () => _runAction(() async {
                    _offsetDays = 0;
                    if (widget.onResetDemo != null) {
                      return widget.onResetDemo!();
                    }
                    return 'Reset demo scenario to Mullai SHG Day 8';
                  }),
            icon: const Icon(Icons.restart_alt),
            label: const Text('Reset demo (Phase 4A scenario)'),
          ),
        ],
      ),
    );
  }
}
