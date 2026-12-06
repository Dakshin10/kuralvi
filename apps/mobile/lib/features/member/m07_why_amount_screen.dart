import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart' as dom;
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/repositories/role_scoped_repository.dart';
import 'package:kuralvi_mobile/features/member/member_comfort.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// M07 — Why This Amount? (`docs/12` M07, `FR-08`).
class M07WhyAmountScreen extends ConsumerStatefulWidget {
  const M07WhyAmountScreen({required this.lineId, super.key});

  final String? lineId;

  @override
  ConsumerState<M07WhyAmountScreen> createState() => _M07WhyAmountScreenState();
}

class _M07WhyAmountScreenState extends ConsumerState<M07WhyAmountScreen> {
  String? _simpleText;
  bool _isAiExplanation = false;
  bool _usedOfflineFallback = false;
  bool _loadingExplain = false;

  Future<List<LedgerLineData>> _load() async {
    if (widget.lineId == null) return const <LedgerLineData>[];
    final db = ref.read(appDbProvider);
    final line = await db.getLedgerLineById(widget.lineId!);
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

  Future<void> _explainInSimpleWords(
    LedgerLineData? mainLine, {
    required bool isTa,
  }) async {
    if (mainLine == null || _loadingExplain) return;
    final raw = isTa ? mainLine.explanationTa : mainLine.explanationEn;
    final gateway = ref.read(aiGatewayProvider);
    final isOnline = ref.read(onlineConnectivityProvider);
    final consented = ref.read(appSettingsProvider).cloudAiConsented;
    final budgetExhausted = ref.read(cloudAiBudgetExhaustedProvider);

    if (gateway == null || !isOnline || !consented || budgetExhausted) {
      setState(() {
        _simpleText = raw;
        _isAiExplanation = false;
        _usedOfflineFallback = true;
      });
      unawaited(speakUiSummary(ref, raw));
      return;
    }

    setState(() => _loadingExplain = true);
    try {
      final res = await gateway.explain(
        text: raw,
        language: isTa ? 'ta' : 'en',
      );
      if (!mounted) return;
      setState(() {
        _simpleText = res.text;
        _isAiExplanation = res.aiExplanation && !res.fallback;
        _usedOfflineFallback = res.fallback;
      });
      unawaited(speakUiSummary(ref, res.text));
    } on ApiError catch (err) {
      if (err.statusCode == 429 || err.statusCode == 503) {
        ref.read(cloudAiBudgetExhaustedProvider.notifier).state = true;
      }
      if (!mounted) return;
      setState(() {
        _simpleText = raw;
        _isAiExplanation = false;
        _usedOfflineFallback = true;
      });
      unawaited(speakUiSummary(ref, raw));
    } on Object {
      if (!mounted) return;
      setState(() {
        _simpleText = raw;
        _isAiExplanation = false;
        _usedOfflineFallback = true;
      });
      unawaited(speakUiSummary(ref, raw));
    } finally {
      if (mounted) setState(() => _loadingExplain = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final isTa = ref.watch(localeProvider).languageCode == 'ta';

    return FutureBuilder<List<LedgerLineData>>(
      future: _load(),
      builder: (context, snapshot) {
        final lines = snapshot.data ?? const <LedgerLineData>[];
        final netPaise = lines.fold<int>(0, (s, l) => s + l.amountPaise);
        final mainLine = lines.where((l) => l.kind == 'earning').firstOrNull;

        return KuralviPageScaffold(
          title: l10n.whyQuestion,
          spokenSummary: mainLine == null
              ? l10n.whyQuestion
              : (isTa ? mainLine.explanationTa : mainLine.explanationEn),
          body: SingleChildScrollView(
            padding: kuralviScreenPadding(context),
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
                          '${_kindLabel(ln.kind, isTa: isTa)} · '
                          '₹${ln.amountPaise ~/ 100}',
                          style: KuralviTypography.title,
                        ),
                        subtitle: Text(
                          isTa ? ln.explanationTa : ln.explanationEn,
                          style: memberBody16,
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
                  OutlinedButton(
                    key: const Key('m07_hear_simple_btn'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                    ),
                    onPressed: _loadingExplain
                        ? null
                        : () => unawaited(
                            _explainInSimpleWords(mainLine, isTa: isTa),
                          ),
                    child: memberButtonChild(
                      icon: Icons.record_voice_over_outlined,
                      label: _loadingExplain
                          ? 'Loading...'
                          : 'Hear in simple words',
                    ),
                  ),
                  if (_simpleText case final text?) ...[
                    const SizedBox(height: KuralviSpacing.s8),
                    Card(
                      key: const Key('m07_explanation_result_card'),
                      child: Padding(
                        padding: const EdgeInsets.all(KuralviSpacing.s12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: KuralviSpacing.s8,
                              runSpacing: KuralviSpacing.s4,
                              children: [
                                if (_isAiExplanation)
                                  const StatusPill(
                                    key: Key('m07_ai_explanation_badge'),
                                    fontSize: 14,
                                    variant: StatusPillVariant.done,
                                    label: 'AI explanation',
                                  ),
                                if (_usedOfflineFallback)
                                  StatusPill(
                                    key: const Key('m07_local_fallback_badge'),
                                    fontSize: 14,
                                    variant: StatusPillVariant.pending,
                                    label: isTa
                                        ? 'சாதன விளக்கம்'
                                        : 'On-device explanation',
                                  ),
                              ],
                            ),
                            const SizedBox(height: KuralviSpacing.s8),
                            Text(text, style: KuralviTypography.body),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: KuralviSpacing.s8),
                  if (widget.lineId != null)
                    FilledButton.tonalIcon(
                      key: const Key('m07_wrong_btn'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(double.infinity, 56),
                      ),
                      onPressed: () =>
                          context.push('/m/earnings/${widget.lineId}/dispute'),
                      icon: const Icon(Icons.help_outline_rounded),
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

  static String _kindLabel(String kind, {required bool isTa}) {
    if (isTa) {
      return switch (kind) {
        'earning' => 'வருமானம்',
        'deduction' => 'கழிவு',
        _ => kind,
      };
    }
    if (kind.isEmpty) return kind;
    return '${kind[0].toUpperCase()}${kind.substring(1)}';
  }
}
