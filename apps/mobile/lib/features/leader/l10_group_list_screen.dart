import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/auth/offline_join_bundle.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// L10 — Group Members list (`docs/13` L10, empty QR state when no members).
class L10GroupListScreen extends ConsumerStatefulWidget {
  const L10GroupListScreen({super.key});

  @override
  ConsumerState<L10GroupListScreen> createState() => _L10GroupListScreenState();
}

class _L10GroupListScreenState extends ConsumerState<L10GroupListScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<
    ({
      List<MemberData> workers,
      Map<String, int> assignedByMember,
      Map<String, int> doneByMember,
      Map<String, String> lastReportLabel,
      Set<String> pendingMemberIds,
    })
  >
  _load() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final now = ref.read(nowProvider)().toUtc();
    final members = await db.getMembersForGroup(profile.groupId);
    final workers = members
        .where((m) => m.id != profile.id && m.role != Role.operator.name)
        .toList();

    final orders = await db.getOrdersForGroup(profile.groupId);
    final assigned = <String, int>{};
    final done = <String, int>{};
    final latestReportAt = <String, int>{};

    for (final o in orders) {
      if (o.status != OrderStatus.allocated.name &&
          o.status != OrderStatus.inProgress.name) {
        continue;
      }
      final allocs = await db.getAllocationLinesForOrder(o.id);
      if (allocs.isNotEmpty) {
        final maxVer = allocs.map((a) => a.allocationVersion).reduce(math.max);
        for (final a in allocs) {
          if (a.allocationVersion == maxVer) {
            assigned[a.memberId] = (assigned[a.memberId] ?? 0) + a.units;
          }
        }
      }
      final entries = await db.getProgressEntriesForOrder(o.id);
      for (final p in entries) {
        done[p.memberId] = (done[p.memberId] ?? 0) + p.units;
        final prev = latestReportAt[p.memberId] ?? 0;
        if (p.createdAt > prev) {
          latestReportAt[p.memberId] = p.createdAt;
        }
      }
    }

    final pendingOps = await db.getPendingOps();
    final pendingMembers = {for (final op in pendingOps) op.profileId};

    final labels = <String, String>{};
    final todayMs = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).millisecondsSinceEpoch;
    for (final m in workers) {
      final ts = latestReportAt[m.id];
      if (ts == null) {
        labels[m.id] = 'never';
      } else {
        final diffDays = math.max(0, (todayMs - ts) ~/ 86400000);
        labels[m.id] = diffDays == 0 ? 'today' : '$diffDays days ago';
      }
    }

    return (
      workers: workers,
      assignedByMember: assigned,
      doneByMember: done,
      lastReportLabel: labels,
      pendingMemberIds: pendingMembers,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    final isOperator = profile.role == Role.operator;
    ref.watch(dataRevisionProvider);

    return FutureBuilder(
      future: _load(),
      builder: (context, snapshot) {
        final data = snapshot.data;
        final query = _searchCtrl.text.trim().toLowerCase();
        final filtered = (data?.workers ?? const <MemberData>[]).where((m) {
          if (query.isEmpty) return true;
          return m.displayName.toLowerCase().contains(query) ||
              m.displayNameTa.toLowerCase().contains(query) ||
              m.skillsJson.toLowerCase().contains(query);
        }).toList();

        final qrBundle = OfflineJoinBundleParser.encodeDemoQrBundle(
          now: ref.read(nowProvider)(),
          groupId: profile.groupId,
          groupName: profile.groupName,
        );

        return KuralviPageScaffold(
          title: l10n.l10Title,
          spokenSummary: '${filtered.length} members',
          isTabRoot: true,
          extraActions: [
            IconButton(
              tooltip: l10n.l13Title,
              onPressed: () => context.push('/l/group/assist'),
              icon: const Icon(
                Icons.edit_note_rounded,
                color: KuralviColors.onPrimary,
              ),
            ),
          ],
          body: ListView(
            padding: kuralviScreenPadding(context),
            children: [
              TextField(
                controller: _searchCtrl,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded),
                  labelText: 'Search member or skill',
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: KuralviSpacing.s12),
              if (data != null && data.workers.isEmpty) ...[
                EmptyState(
                  icon: Icons.group_add_outlined,
                  title: 'No members yet — Add your first member',
                  hint: 'Share the offline invite QR below or add directly.',
                  actionLabel: '+ Add member',
                  actionIcon: Icons.person_add_alt_1_rounded,
                  onAction: () => context.push('/s03'),
                ),
                const SizedBox(height: KuralviSpacing.s12),
                SectionCard(
                  title: 'Offline Invite QR',
                  child: SelectableText(
                    'Offline Invite QR: $qrBundle',
                    style: KuralviTypography.caption,
                  ),
                ),
              ] else
                for (final m in filtered)
                  () {
                    final assigned = data!.assignedByMember[m.id] ?? 0;
                    final done = data.doneByMember[m.id] ?? 0;
                    final sync = data.pendingMemberIds.contains(m.id)
                        ? SyncVisualState.savedLocally
                        : SyncVisualState.synced;
                    var skills = const <String>[];
                    try {
                      skills = (jsonDecode(m.skillsJson) as List<dynamic>)
                          .map((e) => '$e')
                          .toList();
                    } on FormatException catch (_) {}

                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: KuralviSpacing.s12,
                      ),
                      child: SectionCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: KuralviSpacing.s16,
                          vertical: KuralviSpacing.s8,
                        ),
                        child: MemberProgressRow(
                          name: m.displayName,
                          done: done,
                          assigned: assigned,
                          subtitle: skills.isNotEmpty
                              ? '${skills.join(", ")} · Last report: ${data.lastReportLabel[m.id]}'
                              : 'Last report: ${data.lastReportLabel[m.id]}',
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SyncStateIcon(state: sync, showLabel: false),
                              if (!isOperator) ...[
                                const SizedBox(width: KuralviSpacing.s4),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: KuralviColors.textSecondary,
                                ),
                              ],
                            ],
                          ),
                          onTap: isOperator
                              ? () => context.push('/l/group/assist')
                              : () => context.push('/l/group/${m.id}'),
                        ),
                      ),
                    );
                  }(),
              if (!isOperator && data != null && data.workers.isNotEmpty) ...[
                const SizedBox(height: KuralviSpacing.s8),
                PrimaryButton(
                  onPressed: () => context.push('/s03'),
                  icon: Icons.person_add_alt_1_rounded,
                  label: '+ Add member',
                ),
                const SizedBox(height: KuralviSpacing.s12),
                SecondaryButton(
                  onPressed: () => context.push('/l/group/assist'),
                  icon: Icons.edit_note_rounded,
                  label: l10n.l13Title,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
