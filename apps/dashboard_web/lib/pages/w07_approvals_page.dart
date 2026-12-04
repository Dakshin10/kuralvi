import 'dart:async';

import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_dashboard_web/app/state.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// W07 — Group Quorum & Simulated UPI Payout Batch Release (`docs/14` W07).
class W07ApprovalsPage extends ConsumerStatefulWidget {
  const W07ApprovalsPage({super.key});

  @override
  ConsumerState<W07ApprovalsPage> createState() => _W07ApprovalsPageState();
}

class _W07ApprovalsPageState extends ConsumerState<W07ApprovalsPage> {
  bool _releasing = false;
  String? _releaseError;
  PayoutBatchDto? _releasedBatch;
  int _reloadTick = 0;

  Future<void> _release(String ledgerId) async {
    if (_releasing || !ref.read(webOnlineProvider)) return;
    setState(() {
      _releasing = true;
      _releaseError = null;
    });
    try {
      final batch = await ref
          .read(ledgerGatewayProvider)
          .releasePayout(
            ledgerId,
            idempotencyKey:
                'web_rel_${ledgerId}_${DateTime.now().millisecondsSinceEpoch}',
          );
      if (!mounted) return;
      setState(() {
        _releasedBatch = batch;
        _reloadTick += 1;
      });
    } on ApiError catch (err) {
      if (!mounted) return;
      setState(() => _releaseError = '${err.code}: ${err.message}');
    } finally {
      if (mounted) setState(() => _releasing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTa = ref.watch(webLocaleProvider).languageCode == 'ta';
    final isOnline = ref.watch(webOnlineProvider);
    final isLeader = ref.watch(webAuthSessionProvider)?.role == 'leader';

    return FutureBuilder<DashboardLedgersDto>(
      key: ValueKey<int>(_reloadTick),
      future: ref.read(dashboardGatewayProvider).getLedgers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text('Error loading approvals: ${snapshot.error}'),
          );
        }
        final dto = snapshot.data!;
        final item = dto.items.firstOrNull;
        final batch = _releasedBatch ?? item?.payoutBatch;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(KuralviSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isTa
                    ? 'W07 · குழு ஒப்புதல் & பட்டுவாடா'
                    : 'W07 · Quorum & Payout',
                style: KuralviTypography.headline,
              ),
              const SizedBox(height: KuralviSpacing.s8),
              Container(
                key: const Key('w07_simulated_disclaimer'),
                padding: const EdgeInsets.all(KuralviSpacing.s12),
                decoration: BoxDecoration(
                  color: KuralviColors.info100,
                  borderRadius: BorderRadius.circular(
                    KuralviSpacing.radiusChip,
                  ),
                ),
                child: Text(
                  dto.disclaimer,
                  style: KuralviTypography.body.copyWith(
                    color: KuralviColors.info500,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: KuralviSpacing.s16),
              if (item == null)
                const Text('No ledger awaiting approval.')
              else ...[
                QuorumChecklist(
                  items: <QuorumItem>[
                    QuorumItem(
                      label: 'Server verification',
                      actor: item.verified ? 'Hash matched' : 'Needs verify',
                      completed: item.verified,
                    ),
                    QuorumItem(
                      label: 'Leader approval',
                      actor: 'Group Leader',
                      completed: item.quorum.leaderApproved,
                    ),
                    QuorumItem(
                      label: 'Second approver (≠ leader)',
                      actor: 'Second Approver',
                      completed: item.quorum.secondApproverApproved,
                    ),
                    QuorumItem(
                      label:
                          'Member acknowledgements '
                          '(${item.quorum.effectiveAcks}/${item.quorum.requiredAcks})',
                      actor:
                          '${item.quorum.membersWithLines} members with lines',
                      completed:
                          item.quorum.effectiveAcks >= item.quorum.requiredAcks,
                    ),
                    QuorumItem(
                      label: 'Dispute window closed & 0 open disputes',
                      actor: '${item.quorum.openDisputes} open disputes',
                      completed:
                          item.quorum.disputeWindowClosed &&
                          item.quorum.openDisputes == 0,
                    ),
                  ],
                  primaryLabel: _releasing
                      ? 'Releasing...'
                      : 'Release Payout (Simulated UPI)',
                  disabledReason: !isOnline
                      ? 'Payout release is online-only.'
                      : !isLeader
                      ? 'Only group leader can trigger payout release.'
                      : item.quorum.missing.isEmpty
                      ? null
                      : 'Waiting for: ${item.quorum.missing.join(', ')}',
                  onPrimaryPressed:
                      isOnline && isLeader && item.quorum.allowed && !_releasing
                      ? () => unawaited(_release(item.ledgerId))
                      : null,
                ),
                if (_releaseError != null) ...[
                  const SizedBox(height: KuralviSpacing.s8),
                  Text(
                    _releaseError!,
                    style: KuralviTypography.caption.copyWith(
                      color: KuralviColors.danger500,
                    ),
                  ),
                ],
                const SizedBox(height: KuralviSpacing.s24),
                const Text(
                  'Payout Batch Transactions (Simulated UPI)',
                  style: KuralviTypography.title,
                ),
                const SizedBox(height: KuralviSpacing.s12),
                if (batch == null)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(KuralviSpacing.s16),
                      child: Text('No payout batch released yet.'),
                    ),
                  )
                else
                  SizedBox(
                    height: 300,
                    child: Card(
                      child: DataTable2(
                        headingRowColor: const WidgetStatePropertyAll<Color>(
                          KuralviColors.primary100,
                        ),
                        columns: const [
                          DataColumn2(label: Text('Member')),
                          DataColumn2(label: Text('Amount'), numeric: true),
                          DataColumn2(label: Text('Status')),
                          DataColumn2(label: Text('Simulated Ref')),
                          DataColumn2(label: Text('Attempts'), numeric: true),
                        ],
                        rows: List<DataRow>.generate(batch.txns.length, (i) {
                          final t = batch.txns[i];
                          return DataRow(
                            color: WidgetStatePropertyAll<Color>(
                              i.isEven
                                  ? KuralviColors.surface
                                  : KuralviColors.primary50,
                            ),
                            cells: [
                              DataCell(Text(t.memberId)),
                              DataCell(Text(formatPaiseInr(t.amountPaise))),
                              DataCell(
                                StatusChip(
                                  kind: t.status == 'done'
                                      ? StatusChipKind.paidSimulated
                                      : StatusChipKind.waiting,
                                ),
                              ),
                              DataCell(Text(t.providerRef ?? '—')),
                              DataCell(Text('${t.attempts}')),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}
