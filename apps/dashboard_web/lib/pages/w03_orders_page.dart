import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_dashboard_web/app/state.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// W03 — Orders List (`docs/14` W03).
class W03OrdersPage extends ConsumerStatefulWidget {
  const W03OrdersPage({super.key});

  @override
  ConsumerState<W03OrdersPage> createState() => _W03OrdersPageState();
}

class _W03OrdersPageState extends ConsumerState<W03OrdersPage> {
  String _statusFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final isTa = ref.watch(webLocaleProvider).languageCode == 'ta';

    return FutureBuilder<List<DashboardOrderSummaryDto>>(
      future: ref.read(dashboardGatewayProvider).getOrders(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error loading orders: ${snapshot.error}'));
        }
        final all = snapshot.data ?? const <DashboardOrderSummaryDto>[];
        final filtered = _statusFilter == 'all'
            ? all
            : all.where((o) => o.status == _statusFilter).toList();

        return Padding(
          padding: const EdgeInsets.all(KuralviSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isTa ? 'W03 · ஆர்டர்கள்' : 'W03 · Orders & Production',
                      style: KuralviTypography.headline,
                    ),
                  ),
                  DropdownButton<String>(
                    value: _statusFilter,
                    items: const <DropdownMenuItem<String>>[
                      DropdownMenuItem(
                        value: 'all',
                        child: Text('All statuses'),
                      ),
                      DropdownMenuItem(
                        value: 'inProgress',
                        child: Text('In Progress'),
                      ),
                      DropdownMenuItem(value: 'paid', child: Text('Paid')),
                    ],
                    onChanged: (v) =>
                        setState(() => _statusFilter = v ?? 'all'),
                  ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s16),
              Expanded(
                child: Card(
                  child: DataTable2(
                    headingRowColor: const WidgetStatePropertyAll<Color>(
                      KuralviColors.primary100,
                    ),
                    columns: const [
                      DataColumn2(label: Text('Product')),
                      DataColumn2(label: Text('Buyer')),
                      DataColumn2(label: Text('Progress'), numeric: true),
                      DataColumn2(label: Text('Order Value'), numeric: true),
                      DataColumn2(label: Text('Deadline')),
                      DataColumn2(label: Text('Status')),
                    ],
                    rows: List<DataRow>.generate(filtered.length, (i) {
                      final o = filtered[i];
                      return DataRow(
                        color: WidgetStatePropertyAll<Color>(
                          i.isEven
                              ? KuralviColors.surface
                              : KuralviColors.primary50,
                        ),
                        onSelectChanged: (_) => context.go('/orders/${o.id}'),
                        cells: [
                          DataCell(
                            Text(isTa ? o.productNameTa : o.productName),
                          ),
                          DataCell(Text(o.buyerName)),
                          DataCell(
                            Text(
                              '${o.completedUnits}/${o.quantity} '
                              '(${o.progressPct}%)',
                            ),
                          ),
                          DataCell(Text(formatPaiseInr(o.orderValuePaise))),
                          DataCell(Text(o.deadline)),
                          DataCell(Text(o.status)),
                        ],
                      );
                    }),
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
