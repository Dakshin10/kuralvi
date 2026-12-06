import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// M11 — My Records (read-only savings and loan records).
class M11RecordsScreen extends ConsumerWidget {
  const M11RecordsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    return KuralviPageScaffold(
      title: l10n.m11Title,
      spokenSummary: 'No savings or loan records yet.',
      body: ListView(
        padding: kuralviScreenPadding(context),
        children: const [
          EmptyState(
            icon: Icons.savings_outlined,
            title: 'No records yet',
            hint: 'Your savings and loan records will appear here.',
          ),
        ],
      ),
    );
  }
}
