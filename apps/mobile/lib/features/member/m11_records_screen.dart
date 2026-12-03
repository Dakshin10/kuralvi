import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// M11 — My Records (LokOS savings & loan roadmap placeholder, read-only,
/// `docs/12` M11).
class M11RecordsScreen extends ConsumerWidget {
  const M11RecordsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    return KuralviPageScaffold(
      title: 'M11 · ${l10n.m11Title}',
      spokenSummary: l10n.m11RoadmapCopy,
      body: ListView(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        children: [
          RoadmapBanner(
            title: l10n.roadmapBanner,
            subtitle: l10n.m11RoadmapCopy,
          ),
          const SizedBox(height: KuralviSpacing.s16),
          const Card(
            child: ListTile(
              leading: Icon(Icons.savings_outlined),
              title: Text('SHG Savings (LokOS)'),
              subtitle: Text('Simulated placeholder — syncs in future release'),
              trailing: Text('—'),
            ),
          ),
          const SizedBox(height: KuralviSpacing.s8),
          const Card(
            child: ListTile(
              leading: Icon(Icons.account_balance_outlined),
              title: Text('SHG Loan Balance (LokOS)'),
              subtitle: Text('Simulated placeholder — syncs in future release'),
              trailing: Text('—'),
            ),
          ),
        ],
      ),
    );
  }
}
