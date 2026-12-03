import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart' as dom;
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/repositories/role_scoped_repository.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// M07 — Why This Amount? (`docs/12` M07, `FR-08`).
class M07WhyAmountScreen extends ConsumerWidget {
  const M07WhyAmountScreen({required this.lineId, super.key});

  final String? lineId;

  Future<List<LedgerLineData>> _load(WidgetRef ref) async {
    if (lineId == null) return const <LedgerLineData>[];
    final db = ref.read(appDbProvider);
    final line = await db.getLedgerLineById(lineId!);
    if (line == null) return const <LedgerLineData>[];

    final profile = ref.read(activeProfileProvider);
    final res = await ref
        .read(roleScopedRepoProvider)
        .getLedgerLines(
          ActiveViewer(
            profileId: profile.id,
            groupId: profile.groupId,
            role: profile.role,
          ),
          line.ledgerId,
        );
    return switch (res) {
      dom.Ok(:final value) => value,
      dom.Err() => const <LedgerLineData>[],
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    final isTa = ref.watch(localeProvider).languageCode == 'ta';

    return FutureBuilder<List<LedgerLineData>>(
      future: _load(ref),
      builder: (context, snapshot) {
        final lines = snapshot.data ?? const <LedgerLineData>[];
        final netPaise = lines.fold<int>(0, (s, l) => s + l.amountPaise);
        final mainLine = lines.where((l) => l.kind == 'earning').firstOrNull;

        return KuralviPageScaffold(
          title: 'M07 · ${l10n.whyQuestion}',
          spokenSummary: mainLine == null
              ? l10n.whyQuestion
              : (isTa ? mainLine.explanationTa : mainLine.explanationEn),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(KuralviSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (lines.isEmpty)
                  const Text('Ledger line not available.')
                else ...[
                  for (final ln in lines)
                    Card(
                      child: ListTile(
                        title: Text(
                          '${ln.kind.toUpperCase()} · '
                          '₹${ln.amountPaise ~/ 100}',
                          style: KuralviTypography.title,
                        ),
                        subtitle: Text(
                          isTa ? ln.explanationTa : ln.explanationEn,
                          style: KuralviTypography.body,
                        ),
                        trailing: ReadAloudButton(
                          onPressed: () => unawaited(
                            speakUiSummary(
                              ref,
                              isTa ? ln.explanationTa : ln.explanationEn,
                            ),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: KuralviSpacing.s12),
                  Card(
                    color: KuralviColors.primary50,
                    child: ListTile(
                      title: Text(
                        'Net Payout: ₹${netPaise ~/ 100}',
                        style: KuralviTypography.moneyLg,
                      ),
                      trailing: ReadAloudButton(
                        onPressed: () => unawaited(
                          speakUiSummary(
                            ref,
                            speakNumbers(netPaise, locale: isTa ? 'ta' : 'en'),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: KuralviSpacing.s12),
                  OutlinedButton.icon(
                    onPressed: () => unawaited(
                      speakUiSummary(
                        ref,
                        mainLine == null
                            ? ''
                            : (isTa
                                  ? mainLine.explanationTa
                                  : mainLine.explanationEn),
                      ),
                    ),
                    icon: const Icon(Icons.record_voice_over_outlined),
                    label: const Text('Hear in simple words (AI in Phase 9)'),
                  ),
                  const SizedBox(height: KuralviSpacing.s8),
                  if (lineId != null)
                    FilledButton.tonalIcon(
                      key: const Key('m07_wrong_btn'),
                      onPressed: () =>
                          context.go('/m/earnings/$lineId/dispute'),
                      icon: const Icon(Icons.report_problem_outlined),
                      label: const Text('This is wrong'),
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
