import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/audit/audit_chain.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// L18 — Read-only Activity / Audit log (`docs/13` L18, `FR-18`):
/// filterable by actor type (human / agent / system) and hash-chain verified.
class L18ActivityFeedScreen extends ConsumerStatefulWidget {
  const L18ActivityFeedScreen({super.key});

  @override
  ConsumerState<L18ActivityFeedScreen> createState() =>
      _L18ActivityFeedScreenState();
}

class _L18ActivityFeedScreenState extends ConsumerState<L18ActivityFeedScreen> {
  final Set<String> _selectedActors = <String>{'human', 'agent', 'system'};

  Future<
    ({
      List<AuditLogData> logs,
      Map<String, String> memberNames,
      bool chainIntact,
    })
  >
  _load() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final logs = await db.getAuditLogsForGroup(profile.groupId);
    final members = await db.getMembersForGroup(profile.groupId);
    final intact = verifyAuditChain(logs).valid;
    return (
      logs: logs.reversed.toList(),
      memberNames: {for (final m in members) m.id: m.displayName},
      chainIntact: intact,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    ref.watch(dataRevisionProvider);

    return FutureBuilder(
      future: _load(),
      builder: (context, snapshot) {
        final data = snapshot.data;
        final filtered = (data?.logs ?? const <AuditLogData>[])
            .where((a) => _selectedActors.contains(a.actorKind))
            .toList();

        return KuralviPageScaffold(
          title: 'L18 · ${l10n.l18Title}',
          spokenSummary: '${filtered.length} audit entries',
          body: ListView(
            padding: const EdgeInsets.all(KuralviSpacing.s16),
            children: [
              Wrap(
                spacing: KuralviSpacing.s8,
                runSpacing: KuralviSpacing.s8,
                children: [
                  for (final kind in const ['human', 'agent', 'system'])
                    FilterChip(
                      label: Text(kind),
                      selected: _selectedActors.contains(kind),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedActors.add(kind);
                          } else if (_selectedActors.length > 1) {
                            _selectedActors.remove(kind);
                          }
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s8),
              Text(
                data?.chainIntact ?? false
                    ? 'Hash chain intact ✓ (append-only)'
                    : 'Audit log ready (append-only)',
                style: KuralviTypography.caption.copyWith(
                  color: KuralviColors.success500,
                ),
              ),
              const SizedBox(height: KuralviSpacing.s8),
              if (filtered.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(KuralviSpacing.s16),
                    child: Text(
                      'No audit entries yet.',
                      style: KuralviTypography.body,
                    ),
                  ),
                )
              else
                for (final item in filtered.take(50))
                  () {
                    final actor =
                        data?.memberNames[item.actorProfileId ?? ''] ??
                        item.actorProfileId ??
                        'System';
                    final ts = DateTime.fromMillisecondsSinceEpoch(
                      item.at,
                    ).toLocal();
                    final hhmm =
                        '${ts.hour.toString().padLeft(2, '0')}:'
                        '${ts.minute.toString().padLeft(2, '0')}';
                    final icon = switch (item.actorKind) {
                      'agent' => '🤖 Suggested by Kuralvi',
                      'human' => '✅ $actor',
                      _ => '⚙️ System',
                    };
                    return Card(
                      child: ListTile(
                        dense: true,
                        title: Text(
                          '$icon · ${item.action}',
                          style: KuralviTypography.body,
                        ),
                        subtitle: Text(
                          '${item.entity}:${item.entityId} · $hhmm',
                          style: KuralviTypography.caption,
                        ),
                      ),
                    );
                  }(),
            ],
          ),
        );
      },
    );
  }
}
