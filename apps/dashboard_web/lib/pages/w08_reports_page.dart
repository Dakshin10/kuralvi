import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_dashboard_web/app/state.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// W08 — Group & Order Reports Summary (`docs/14` W08).
class W08ReportsPage extends ConsumerWidget {
  const W08ReportsPage({super.key});

  String _orderCsvRow(DashboardOrderSummaryDto o) =>
      '${o.id},${o.productName},${o.quantity},${o.completedUnits},'
      '${o.orderValuePaise ~/ 100},${o.deadline},${o.status}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<List<DashboardOrderSummaryDto>>(
      future: ref.read(dashboardGatewayProvider).getOrders(),
      builder: (context, snapshot) {
        final orders = snapshot.data ?? const <DashboardOrderSummaryDto>[];
        final csvLines = <String>[
          'order_id,product,quantity,completed,value_inr,deadline,status',
          ...orders.map(_orderCsvRow),
        ].join('\n');

        return SingleChildScrollView(
          padding: const EdgeInsets.all(KuralviSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'W08 · Monthly Summary & Export',
                      style: KuralviTypography.headline,
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: csvLines));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('CSV report copied to clipboard.'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded),
                    label: const Text('Copy CSV'),
                  ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(KuralviSpacing.s16),
                  child: SelectableText(
                    csvLines,
                    style: KuralviTypography.caption,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
