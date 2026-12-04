import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_dashboard_web/app/state.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// W10 — Activity / Append-Only Audit Log (`docs/14` W10, `FR-18`).
class W10AuditPage extends ConsumerStatefulWidget {
  const W10AuditPage({super.key});

  @override
  ConsumerState<W10AuditPage> createState() => _W10AuditPageState();
}

class _W10AuditPageState extends ConsumerState<W10AuditPage> {
  String _actorFilter = 'all';

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<DashboardActivityItemDto>>(
      future: ref.read(dashboardGatewayProvider).getAuditLog(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error loading audit: ${snapshot.error}'));
        }
        final all = snapshot.data ?? const <DashboardActivityItemDto>[];
        final items = _actorFilter == 'all'
            ? all
            : all.where((e) => e.actorKind == _actorFilter).toList();

        return Padding(
          padding: const EdgeInsets.all(KuralviSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'W10 · Activity (Audit Log)',
                      style: KuralviTypography.headline,
                    ),
                  ),
                  DropdownButton<String>(
                    value: _actorFilter,
                    items: const <DropdownMenuItem<String>>[
                      DropdownMenuItem(value: 'all', child: Text('All actors')),
                      DropdownMenuItem(value: 'human', child: Text('Human')),
                      DropdownMenuItem(value: 'agent', child: Text('Agent')),
                      DropdownMenuItem(value: 'system', child: Text('System')),
                    ],
                    onChanged: (v) => setState(() => _actorFilter = v ?? 'all'),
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
                      DataColumn2(label: Text('Time')),
                      DataColumn2(label: Text('Actor')),
                      DataColumn2(label: Text('Action')),
                      DataColumn2(label: Text('Entity')),
                    ],
                    rows: List<DataRow>.generate(items.length, (i) {
                      final a = items[i];
                      return DataRow(
                        color: WidgetStatePropertyAll<Color>(
                          i.isEven
                              ? KuralviColors.surface
                              : KuralviColors.primary50,
                        ),
                        cells: [
                          DataCell(Text(formatTimeHms(a.at))),
                          DataCell(Text('${a.actorName} (${a.actorKind})')),
                          DataCell(Text(a.action)),
                          DataCell(Text('${a.entity} · ${a.entityId}')),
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
