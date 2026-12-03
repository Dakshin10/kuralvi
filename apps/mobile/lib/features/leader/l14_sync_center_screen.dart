import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/sync/conflict_handler.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// L14 — Sync Center (`docs/13` L14, `FR-11`):
/// 4 state counts, waiting ops list, rejected/conflict diffs ("Your phone: X /
/// Server: Y - choose"), Sync now, and members not synced for 2+ days.
class L14SyncCenterScreen extends ConsumerStatefulWidget {
  const L14SyncCenterScreen({super.key});

  @override
  ConsumerState<L14SyncCenterScreen> createState() =>
      _L14SyncCenterScreenState();
}

class _L14SyncCenterScreenState extends ConsumerState<L14SyncCenterScreen> {
  bool _syncing = false;

  Future<
    ({
      int savedLocallyCount,
      int queuedCount,
      int syncedCount,
      int deliveredCount,
      List<OpLogData> waitingOps,
      List<OpLogData> rejectedOps,
      List<(MemberData, int)> staleMembersDays,
    })
  >
  _load() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final now = ref.read(nowProvider)().toUtc();
    final allOps = await db.getAllOps();

    var savedLocally = 0;
    var queued = 0;
    var synced = 0;
    final waiting = <OpLogData>[];
    final rejected = <OpLogData>[];

    for (final op in allOps) {
      switch (op.state) {
        case 'savedLocally':
          savedLocally += 1;
          waiting.add(op);
        case 'queued':
          queued += 1;
          waiting.add(op);
        case 'synced':
          synced += 1;
        case 'rejected':
        case 'conflict':
          rejected.add(op);
      }
    }

    final receipts = await db.getAnnouncementReceiptsForGroup(profile.groupId);
    final deliveredCount = receipts.where((r) => r.deliveredAt != null).length;

    final members = await db.getMembersForGroup(profile.groupId);
    final progress = await db.getProgressEntriesForGroup(profile.groupId);
    final latestByMember = <String, int>{};
    for (final p in progress) {
      final prev = latestByMember[p.memberId] ?? 0;
      if (p.createdAt > prev) latestByMember[p.memberId] = p.createdAt;
    }

    final nowMs = now.millisecondsSinceEpoch;
    final stale = <(MemberData, int)>[];
    for (final m in members) {
      if (m.role == Role.operator.name) continue;
      final lastTs = latestByMember[m.id] ?? m.updatedAt;
      final days = math.max(0, (nowMs - lastTs) ~/ 86400000);
      if (days >= 2) {
        stale.add((m, days));
      }
    }

    return (
      savedLocallyCount: savedLocally,
      queuedCount: queued,
      syncedCount: synced,
      deliveredCount: deliveredCount,
      waitingOps: waiting,
      rejectedOps: rejected,
      staleMembersDays: stale,
    );
  }

  Future<void> _resolveConflict(
    SyncConflict conflict,
    ConflictResolution choice,
  ) async {
    final db = ref.read(appDbProvider);
    final conflicts = ref.read(conflictHandlerProvider);
    if (choice == ConflictResolution.keepLocal && conflict.opId != null) {
      await db.supersedeAndRequeueOp(
        oldOpId: conflict.opId!,
        newOpId: '${conflict.opId!}_requeue',
        newBaseVersion: conflict.serverVersion,
        createdAt: ref.read(nowProvider)().toUtc().millisecondsSinceEpoch,
      );
    } else if (choice == ConflictResolution.acceptServer) {
      await db.markEntityOpsSuperseded(conflict.entity, conflict.entityId);
    }
    await conflicts.clearConflict(conflict.entity, conflict.entityId);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final isTa = ref.watch(localeProvider).languageCode == 'ta';
    final conflicts = ref.watch(conflictHandlerProvider).pendingConflicts;
    ref.watch(dataRevisionProvider);

    return FutureBuilder(
      future: _load(),
      builder: (context, snapshot) {
        final d = snapshot.data;
        return KuralviPageScaffold(
          title: 'L14 · ${l10n.l14Title}',
          spokenSummary: '${d?.waitingOps.length ?? 0} changes waiting',
          body: ListView(
            padding: const EdgeInsets.all(KuralviSpacing.s16),
            children: [
              Wrap(
                spacing: KuralviSpacing.s8,
                runSpacing: KuralviSpacing.s8,
                children: [
                  _StateBadgeCount(
                    state: SyncVisualState.savedLocally,
                    count: d?.savedLocallyCount ?? 0,
                  ),
                  _StateBadgeCount(
                    state: SyncVisualState.queued,
                    count: d?.queuedCount ?? 0,
                  ),
                  _StateBadgeCount(
                    state: SyncVisualState.synced,
                    count: d?.syncedCount ?? 0,
                  ),
                  _StateBadgeCount(
                    state: SyncVisualState.delivered,
                    count: d?.deliveredCount ?? 0,
                  ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s12),
              FilledButton.icon(
                onPressed: _syncing
                    ? null
                    : () async {
                        setState(() => _syncing = true);
                        try {
                          await ref.read(manualSyncActionProvider)(ref);
                        } finally {
                          if (mounted) setState(() => _syncing = false);
                        }
                      },
                icon: const Icon(Icons.sync_rounded),
                label: Text(l10n.s07SyncNow),
              ),
              if (conflicts.isNotEmpty ||
                  (d != null && d.rejectedOps.isNotEmpty)) ...[
                const SizedBox(height: KuralviSpacing.s16),
                const Text(
                  'Needs Attention (Conflicts)',
                  style: KuralviTypography.title,
                ),
                const SizedBox(height: KuralviSpacing.s8),
                for (final c in conflicts)
                  Card(
                    color: KuralviColors.danger100,
                    child: Padding(
                      padding: const EdgeInsets.all(KuralviSpacing.s12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${c.entity} (${c.entityId})',
                            style: KuralviTypography.caption,
                          ),
                          const SizedBox(height: KuralviSpacing.s4),
                          Text(
                            isTa ? c.promptTa : c.promptEn,
                            style: KuralviTypography.body.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: KuralviSpacing.s8),
                          Wrap(
                            spacing: KuralviSpacing.s8,
                            runSpacing: KuralviSpacing.s8,
                            children: [
                              OutlinedButton(
                                onPressed: () => _resolveConflict(
                                  c,
                                  ConflictResolution.keepLocal,
                                ),
                                child: const Text('Keep phone'),
                              ),
                              FilledButton.tonal(
                                onPressed: () => _resolveConflict(
                                  c,
                                  ConflictResolution.acceptServer,
                                ),
                                child: const Text('Accept server'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                for (final op in d?.rejectedOps ?? const <OpLogData>[])
                  Card(
                    color: KuralviColors.danger100,
                    child: ListTile(
                      title: Text('${op.entity} · ${op.opType}'),
                      subtitle: Text(op.lastError ?? 'Rejected by server'),
                    ),
                  ),
              ],
              const SizedBox(height: KuralviSpacing.s16),
              Text(
                'Waiting Ops (${d?.waitingOps.length ?? 0})',
                style: KuralviTypography.title,
              ),
              const SizedBox(height: KuralviSpacing.s8),
              for (final op in (d?.waitingOps ?? const <OpLogData>[]).take(12))
                ListTile(
                  dense: true,
                  leading: SyncStateIcon(
                    state: op.state == 'queued'
                        ? SyncVisualState.queued
                        : SyncVisualState.savedLocally,
                    showLabel: false,
                  ),
                  title: Text('${op.entity} · ${op.opType}'),
                  subtitle: Text(op.entityId),
                ),
              const SizedBox(height: KuralviSpacing.s16),
              const Text(
                'Members Not Synced 2+ Days',
                style: KuralviTypography.title,
              ),
              const SizedBox(height: KuralviSpacing.s8),
              if (d == null || d.staleMembersDays.isEmpty)
                const Text(
                  'All phones synced recently.',
                  style: KuralviTypography.caption,
                )
              else
                for (final pair in d.staleMembersDays)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.phonelink_off_rounded),
                    title: Text(pair.$1.displayName),
                    subtitle: Text('Last activity ${pair.$2} days ago'),
                  ),
            ],
          ),
        );
      },
    );
  }
}

class _StateBadgeCount extends StatelessWidget {
  const _StateBadgeCount({required this.state, required this.count});

  final SyncVisualState state;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: KuralviSpacing.s12,
          vertical: KuralviSpacing.s8,
        ),
        child: Wrap(
          spacing: KuralviSpacing.s8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SyncStateIcon(state: state),
            Text('$count', style: KuralviTypography.title),
          ],
        ),
      ),
    );
  }
}
