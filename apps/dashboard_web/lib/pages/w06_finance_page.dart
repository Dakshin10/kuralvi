import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_dashboard_web/app/state.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// W06 — Finance & Ledger Waterfall + Verification (`docs/14` W06).
class W06FinancePage extends ConsumerStatefulWidget {
  const W06FinancePage({this.ledgerId, super.key});

  final String? ledgerId;

  @override
  ConsumerState<W06FinancePage> createState() => _W06FinancePageState();
}

class _W06FinancePageState extends ConsumerState<W06FinancePage> {
  String? _statusMsg;
  bool _verifying = false;
  int _reloadTick = 0;

  Future<void> _verify(String ledgerId) async {
    if (_verifying) return;
    setState(() {
      _verifying = true;
      _statusMsg = null;
    });
    try {
      final res = await ref
          .read(ledgerGatewayProvider)
          .verifyLedger(
            ledgerId,
            idempotencyKey:
                'web_verify_${ledgerId}_'
                '${DateTime.now().millisecondsSinceEpoch}',
          );
      if (!mounted) return;
      setState(() {
        _statusMsg = res.verified
            ? 'Ledger verified ✓ (hash ${res.serverResultHash})'
            : 'Ledger mismatch detected!';
        _reloadTick += 1;
      });
    } on ApiError catch (err) {
      if (!mounted) return;
      setState(() => _statusMsg = err.message);
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTa = ref.watch(webLocaleProvider).languageCode == 'ta';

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
            child: Text('Error loading ledgers: ${snapshot.error}'),
          );
        }
        final dto = snapshot.data!;
        final item = widget.ledgerId == null
            ? dto.items.firstOrNull
            : dto.items
                      .where((e) => e.ledgerId == widget.ledgerId)
                      .firstOrNull ??
                  dto.items.firstOrNull;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(KuralviSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isTa
                    ? 'W06 · நிதி & பட்டுவாடா கணக்கு'
                    : 'W06 · Finance & Ledger',
                style: KuralviTypography.headline,
              ),
              const SizedBox(height: KuralviSpacing.s8),
              Text(dto.disclaimer, style: KuralviTypography.caption),
              const SizedBox(height: KuralviSpacing.s16),
              if (item == null)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(KuralviSpacing.s24),
                    child: Text('No computed ledgers yet.'),
                  ),
                )
              else ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(KuralviSpacing.s16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item.productName} · Ledger ${item.ledgerId}',
                                style: KuralviTypography.title,
                              ),
                              const SizedBox(height: KuralviSpacing.s4),
                              Text(
                                'Device hash: ${item.deviceResultHash}\n'
                                'Server hash: '
                                '${item.serverResultHash ?? 'pending'}',
                                style: KuralviTypography.caption,
                              ),
                            ],
                          ),
                        ),
                        Chip(
                          key: const Key('w06_verification_badge'),
                          backgroundColor: item.verified
                              ? KuralviColors.success100
                              : KuralviColors.warning100,
                          label: Text(
                            item.verified
                                ? 'Verified ✓'
                                : 'Unverified / Mismatch',
                            style: KuralviTypography.caption.copyWith(
                              color: item.verified
                                  ? KuralviColors.success500
                                  : KuralviColors.warning500,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: KuralviSpacing.s12),
                        FilledButton(
                          key: const Key('w06_verify_btn'),
                          onPressed: _verifying
                              ? null
                              : () => unawaited(_verify(item.ledgerId)),
                          child: Text(_verifying ? 'Verifying...' : 'Verify'),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_statusMsg != null) ...[
                  const SizedBox(height: KuralviSpacing.s8),
                  Text(_statusMsg!, style: KuralviTypography.caption),
                ],
                const SizedBox(height: KuralviSpacing.s16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(KuralviSpacing.s16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pool Waterfall Breakdown',
                          style: KuralviTypography.title,
                        ),
                        const SizedBox(height: KuralviSpacing.s12),
                        _WaterfallRow(
                          label: 'Buyer Order Value',
                          paise: item.waterfall.orderValuePaise,
                          maxPaise: item.waterfall.orderValuePaise,
                          barColor: KuralviColors.primary500,
                        ),
                        _WaterfallRow(
                          label: '− Materials',
                          paise: item.waterfall.materialsPaise,
                          maxPaise: item.waterfall.orderValuePaise,
                          barColor: KuralviColors.accent500,
                        ),
                        _WaterfallRow(
                          label: '− Other Expenses',
                          paise: item.waterfall.otherExpensesPaise,
                          maxPaise: item.waterfall.orderValuePaise,
                          barColor: KuralviColors.warning500,
                        ),
                        _WaterfallRow(
                          label: '− Group Fund',
                          paise: item.waterfall.groupFundPaise,
                          maxPaise: item.waterfall.orderValuePaise,
                          barColor: KuralviColors.info500,
                        ),
                        _WaterfallRow(
                          label: '− Leader Stipend',
                          paise: item.waterfall.leaderStipendPaise,
                          maxPaise: item.waterfall.orderValuePaise,
                          barColor: KuralviColors.primary300,
                        ),
                        const Divider(),
                        _WaterfallRow(
                          label: '= Member Payout Pool',
                          paise: item.waterfall.poolPaise,
                          maxPaise: item.waterfall.orderValuePaise,
                          barColor: KuralviColors.success500,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s16),
                Card(
                  child: ListTile(
                    title: const Text('Buyer Payment & Net Settlement'),
                    subtitle: Text(
                      'Total Gross: ${formatPaiseInr(item.totalGrossPaise)} · '
                      'Total Net: ${formatPaiseInr(item.totalNetPaise)} · '
                      'Residual to Fund: '
                      '${formatPaiseInr(item.residualToFundPaise)}',
                    ),
                    trailing: StatusChip(
                      kind: item.payoutBatch?.status == 'done'
                          ? StatusChipKind.paidSimulated
                          : StatusChipKind.waiting,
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

class _WaterfallRow extends StatelessWidget {
  const _WaterfallRow({
    required this.label,
    required this.paise,
    required this.maxPaise,
    required this.barColor,
  });

  final String label;
  final int paise;
  final int maxPaise;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    final ratio = maxPaise <= 0 ? 0.0 : (paise / maxPaise).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: KuralviSpacing.s8),
      child: Row(
        children: [
          SizedBox(width: 190, child: Text(label)),
          Expanded(
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 12,
              color: barColor,
              backgroundColor: KuralviColors.primary50,
            ),
          ),
          const SizedBox(width: KuralviSpacing.s12),
          SizedBox(
            width: 100,
            child: Text(
              formatPaiseInr(paise),
              textAlign: TextAlign.right,
              style: KuralviTypography.body,
            ),
          ),
        ],
      ),
    );
  }
}
