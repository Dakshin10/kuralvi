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

final class _M06Snapshot {
  const _M06Snapshot({
    required this.statusLabel,
    required this.earnedPaise,
    required this.ratePaise,
    required this.unitsAccepted,
    required this.expectedOnAllocPaise,
    required this.ledger,
    required this.earningLine,
    required this.payoutTxns,
    required this.orderName,
    required this.explanationTa,
    required this.explanationEn,
  });

  final String statusLabel;
  final int earnedPaise;
  final int ratePaise;
  final int unitsAccepted;
  final int expectedOnAllocPaise;
  final LedgerData? ledger;
  final LedgerLineData? earningLine;
  final List<PayoutTxnData> payoutTxns;
  final String orderName;
  final String explanationTa;
  final String explanationEn;
}

/// M06 — Member My Earnings (`docs/12` M06, `FR-07`, `FR-08`).
class M06MyEarningsScreen extends ConsumerStatefulWidget {
  const M06MyEarningsScreen({super.key});

  @override
  ConsumerState<M06MyEarningsScreen> createState() =>
      _M06MyEarningsScreenState();
}

class _M06MyEarningsScreenState extends ConsumerState<M06MyEarningsScreen> {
  bool _spokenOnOpen = false;
  bool _receiptSpoken = false;

  Future<_M06Snapshot> _load() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final repo = ref.read(roleScopedRepoProvider);
    final isTa = ref.read(localeProvider).languageCode == 'ta';
    final viewer = ActiveViewer(
      profileId: profile.id,
      groupId: profile.groupId,
      role: profile.role,
    );

    final orders = await db.getOrdersForGroup(profile.groupId);
    final activeOrder = orders.firstOrNull;
    final ledgers = await db.getLedgersForGroup(profile.groupId);
    final ledger = ledgers.firstOrNull;

    final txnsRes = await repo.getPayoutTxnsForMember(viewer);
    final txns = switch (txnsRes) {
      dom.Ok(:final value) => value,
      dom.Err() => const <PayoutTxnData>[],
    };

    if (ledger != null) {
      final linesRes = await repo.getLedgerLines(viewer, ledger.id);
      final lines = switch (linesRes) {
        dom.Ok(:final value) => value,
        dom.Err() => const <LedgerLineData>[],
      };
      final earningLine = lines.where((l) => l.kind == 'earning').firstOrNull;
      final netPaise = lines.fold<int>(0, (s, l) => s + l.amountPaise);
      final statusLabel = switch (ledger.status) {
        'published' => 'Published',
        'approved' => 'Approved',
        'paid' => 'Paid — Simulated UPI',
        _ => 'Estimated',
      };
      final ord = orders.where((o) => o.id == ledger.orderId).firstOrNull;
      final orderName = ord == null
          ? 'Order'
          : (isTa ? ord.productNameTa : ord.productName);
      return _M06Snapshot(
        statusLabel: statusLabel,
        earnedPaise: netPaise,
        ratePaise: earningLine?.ratePaise ?? ord?.ratePaisePerUnit ?? 7000,
        unitsAccepted: earningLine?.units ?? 0,
        expectedOnAllocPaise: netPaise,
        ledger: ledger,
        earningLine: earningLine,
        payoutTxns: txns,
        orderName: orderName,
        explanationTa: earningLine?.explanationTa ?? '',
        explanationEn: earningLine?.explanationEn ?? '',
      );
    }

    if (activeOrder == null) {
      return const _M06Snapshot(
        statusLabel: 'Estimated',
        earnedPaise: 0,
        ratePaise: 0,
        unitsAccepted: 0,
        expectedOnAllocPaise: 0,
        ledger: null,
        earningLine: null,
        payoutTxns: <PayoutTxnData>[],
        orderName: 'No active order',
        explanationTa: '',
        explanationEn: '',
      );
    }

    final allocRes = await repo.getAllocationLines(viewer, activeOrder.id);
    final allocUnits = switch (allocRes) {
      dom.Ok(:final value) => value.fold<int>(0, (s, a) => s + a.units),
      dom.Err() => 0,
    };
    final progRes = await repo.getProgressEntries(viewer, activeOrder.id);
    final doneUnits = switch (progRes) {
      dom.Ok(:final value) => value.fold<int>(
        0,
        (s, p) => s + (p.acceptedUnits ?? p.units),
      ),
      dom.Err() => 0,
    };
    final rate = activeOrder.ratePaisePerUnit ?? 7000;
    return _M06Snapshot(
      statusLabel: 'Estimated',
      earnedPaise: doneUnits * rate,
      ratePaise: rate,
      unitsAccepted: doneUnits,
      expectedOnAllocPaise: allocUnits * rate,
      ledger: null,
      earningLine: null,
      payoutTxns: txns,
      orderName: isTa ? activeOrder.productNameTa : activeOrder.productName,
      explanationTa: '',
      explanationEn: '',
    );
  }

  void _maybeAutoSpeak(_M06Snapshot snap) {
    final isTa = ref.read(localeProvider).languageCode == 'ta';
    if (!_spokenOnOpen &&
        snap.ledger?.status == 'published' &&
        snap.explanationTa.isNotEmpty) {
      _spokenOnOpen = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(
          speakUiSummary(ref, isTa ? snap.explanationTa : snap.explanationEn),
        );
      });
    }
    if (!_receiptSpoken &&
        snap.ledger?.status == 'paid' &&
        snap.payoutTxns.isNotEmpty) {
      _receiptSpoken = true;
      final txn = snap.payoutTxns.first;
      final spokenAmount = speakNumbers(
        txn.amountPaise,
        locale: isTa ? 'ta' : 'en',
      );
      final receiptText = isTa
          ? 'பணம் வழங்கப்பட்டது (மாதிரி): $spokenAmount. '
                'குறிப்பு ${txn.providerRef ?? "SIM"}. '
                'உண்மைப் பணம் மாற்றப்படவில்லை.'
          : 'Paid $spokenAmount. Simulated UPI ref ${txn.providerRef ?? "SIM"} '
                '— no real money moved.';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(speakUiSummary(ref, receiptText));
        final profile = ref.read(activeProfileProvider);
        unawaited(
          ref
              .read(opWriterProvider)
              .markPayoutReceiptSpoken(
                profileId: profile.id,
                groupId: profile.groupId,
                txnId: txn.id,
              ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final isTa = ref.watch(localeProvider).languageCode == 'ta';
    ref.watch(dataRevisionProvider);

    return FutureBuilder<_M06Snapshot>(
      future: _load(),
      builder: (context, snapshot) {
        final snap = snapshot.data;
        if (snap != null) {
          _maybeAutoSpeak(snap);
        }

        return KuralviPageScaffold(
          title: 'M06 · ${l10n.m03TileEarnings}',
          isTabRoot: true,
          spokenSummary: snap == null
              ? l10n.m03TileEarnings
              : speakNumbers(snap.earnedPaise, locale: isTa ? 'ta' : 'en'),
          body: snap == null
              ? (snapshot.connectionState == ConnectionState.waiting
                    ? const Center(child: CircularProgressIndicator())
                    : const Center(child: Text('No earnings data available.')))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(KuralviSpacing.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      MoneyCard(
                        title: snap.orderName,
                        amountText: '₹${snap.earnedPaise ~/ 100}',
                        subtitle: snap.statusLabel,
                        status: snap.ledger?.status == 'paid'
                            ? StatusChipKind.paidSimulated
                            : snap.ledger?.status == 'published'
                            ? StatusChipKind.onTrack
                            : StatusChipKind.waiting,
                        showSimulatedBadge: snap.ledger?.status == 'paid',
                        onReadAloud: () => unawaited(
                          speakUiSummary(
                            ref,
                            snap.explanationTa.isNotEmpty
                                ? (isTa
                                      ? snap.explanationTa
                                      : snap.explanationEn)
                                : speakNumbers(
                                    snap.earnedPaise,
                                    locale: isTa ? 'ta' : 'en',
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: KuralviSpacing.s12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(KuralviSpacing.s16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Rate per unit: ₹${snap.ratePaise ~/ 100}',
                                style: KuralviTypography.body,
                              ),
                              Text(
                                'Units accepted: ${snap.unitsAccepted}',
                                style: KuralviTypography.body,
                              ),
                              Text(
                                'Expected (on allocation): '
                                '₹${snap.expectedOnAllocPaise ~/ 100}',
                                style: KuralviTypography.body,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (snap.earningLine != null) ...[
                        const SizedBox(height: KuralviSpacing.s12),
                        Wrap(
                          spacing: KuralviSpacing.s8,
                          runSpacing: KuralviSpacing.s8,
                          children: [
                            OutlinedButton.icon(
                              key: const Key('m06_why_btn'),
                              onPressed: () => context.go(
                                '/m/earnings/${snap.earningLine!.id}',
                              ),
                              icon: const Icon(Icons.help_outline_rounded),
                              label: Text(l10n.whyQuestion),
                            ),
                            if (snap.ledger?.status == 'published') ...[
                              FilledButton.icon(
                                key: const Key('m06_agree_btn'),
                                onPressed: () => context.go(
                                  '/m/earnings/${snap.ledger!.id}/agree',
                                ),
                                icon: const Icon(Icons.thumb_up_alt_outlined),
                                label: const Text('I agree'),
                              ),
                              OutlinedButton.icon(
                                key: const Key('m06_problem_btn'),
                                onPressed: () => context.go(
                                  '/m/earnings/${snap.earningLine!.id}/dispute',
                                ),
                                icon: const Icon(Icons.report_problem_outlined),
                                label: const Text('Problem'),
                              ),
                            ],
                          ],
                        ),
                      ],
                      if (snap.payoutTxns.isNotEmpty) ...[
                        const SizedBox(height: KuralviSpacing.s16),
                        const Text(
                          'Payment History (Simulated UPI)',
                          style: KuralviTypography.title,
                        ),
                        const SizedBox(height: KuralviSpacing.s8),
                        for (final t in snap.payoutTxns)
                          Card(
                            color: KuralviColors.success100,
                            child: ListTile(
                              title: Text(
                                'Paid ₹${t.amountPaise ~/ 100} — '
                                'Simulated UPI (${t.providerRef ?? "SIM"})',
                                style: KuralviTypography.body.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: const Text(
                                'Simulated — no real money moved.',
                                style: KuralviTypography.caption,
                              ),
                              trailing: ReadAloudButton(
                                onPressed: () {
                                  final amt = speakNumbers(
                                    t.amountPaise,
                                    locale: isTa ? 'ta' : 'en',
                                  );
                                  unawaited(
                                    speakUiSummary(
                                      ref,
                                      'Paid $amt. Simulated ref '
                                      '${t.providerRef ?? "SIM"}.',
                                    ),
                                  );
                                },
                              ),
                            ),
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
