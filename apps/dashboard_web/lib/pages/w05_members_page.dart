import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_dashboard_web/app/state.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// W05 — Members & Group List / Detail (`docs/14` W05; zero raw phone numbers).
class W05MembersPage extends ConsumerWidget {
  const W05MembersPage({this.selectedMemberId, super.key});

  final String? selectedMemberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTa = ref.watch(webLocaleProvider).languageCode == 'ta';

    return FutureBuilder<List<DashboardMemberItemDto>>(
      future: ref.read(dashboardGatewayProvider).getMembers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text('Error loading members: ${snapshot.error}'),
          );
        }
        final members = snapshot.data ?? const <DashboardMemberItemDto>[];
        final selected = selectedMemberId == null
            ? null
            : members.where((m) => m.id == selectedMemberId).firstOrNull;

        return Padding(
          padding: const EdgeInsets.all(KuralviSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isTa ? 'W05 · உறுப்பினர்கள்' : 'W05 · Members & Group',
                style: KuralviTypography.headline,
              ),
              if (selected != null) ...[
                const SizedBox(height: KuralviSpacing.s12),
                Card(
                  color: KuralviColors.primary50,
                  child: ListTile(
                    title: Text(
                      isTa ? selected.displayNameTa : selected.displayName,
                      style: KuralviTypography.title,
                    ),
                    subtitle: Text(
                      'Role: ${selected.role} · Daily rate: '
                      '${selected.dailyRateUnits}/day · Earned: '
                      '${formatPaiseInr(selected.totalEarnedPaise)}',
                    ),
                    trailing: TextButton(
                      onPressed: () => context.go('/members'),
                      child: const Text('All members'),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: KuralviSpacing.s16),
              Expanded(
                child: Card(
                  child: DataTable2(
                    headingRowColor: const WidgetStatePropertyAll<Color>(
                      KuralviColors.primary100,
                    ),
                    columns: const [
                      DataColumn2(label: Text('Member')),
                      DataColumn2(label: Text('Role')),
                      DataColumn2(label: Text('Daily Rate'), numeric: true),
                      DataColumn2(
                        label: Text('Assigned / Done'),
                        numeric: true,
                      ),
                      DataColumn2(label: Text('Total Earned'), numeric: true),
                      DataColumn2(label: Text('Cloud AI Consent')),
                    ],
                    rows: List<DataRow>.generate(members.length, (i) {
                      final m = members[i];
                      return DataRow(
                        color: WidgetStatePropertyAll<Color>(
                          i.isEven
                              ? KuralviColors.surface
                              : KuralviColors.primary50,
                        ),
                        onSelectChanged: (_) => context.go('/members/${m.id}'),
                        cells: [
                          DataCell(
                            Text(isTa ? m.displayNameTa : m.displayName),
                          ),
                          DataCell(Text(m.role)),
                          DataCell(Text('${m.dailyRateUnits}/d')),
                          DataCell(
                            Text('${m.completedUnits}/${m.assignedUnits}'),
                          ),
                          DataCell(Text(formatPaiseInr(m.totalEarnedPaise))),
                          DataCell(
                            Chip(
                              label: Text(
                                m.cloudAiConsented ? 'Consented' : 'Off',
                              ),
                            ),
                          ),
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
