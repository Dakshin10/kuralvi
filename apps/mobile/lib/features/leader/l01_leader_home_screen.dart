import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/agent/proposals.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

final class _InboxAlertItem {
  const _InboxAlertItem({
    required this.urgencyRank,
    required this.route,
    required this.title,
    required this.reason,
    required this.suggestedByAgent,
    this.isDanger = false,
  });

  final int urgencyRank;
  final String route;
  final String title;
  final String reason;
  final bool suggestedByAgent;
  final bool isDanger;
}

final class _LeaderHomeSnapshot {
  const _LeaderHomeSnapshot({
    required this.activeOrdersCount,
    required this.groupProgressPct,
    required this.pendingPayoutsPaise,
    required this.totalMembers,
    required this.behindMembersCount,
    required this.inboxItems,
  });

  final int activeOrdersCount;
  final int groupProgressPct;
  final int pendingPayoutsPaise;
  final int totalMembers;
  final int behindMembersCount;
  final List<_InboxAlertItem> inboxItems;
}

/// L01 — Leader Home (`docs/13` L01, `docs/11` §3 & §5 read-only operator view).
class L01LeaderHomeScreen extends ConsumerStatefulWidget {
  const L01LeaderHomeScreen({super.key});

  @override
  ConsumerState<L01LeaderHomeScreen> createState() =>
      _L01LeaderHomeScreenState();
}

class _L01LeaderHomeScreenState extends ConsumerState<L01LeaderHomeScreen> {
  Future<_LeaderHomeSnapshot> _loadSnapshot() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final monitor = ref.read(orderMonitorProvider);
    final isTamil = ref.read(localeProvider).languageCode == 'ta';

    // Evaluate active orders via Phase 6 monitor cleanly on open
    if (profile.role == Role.leader) {
      await monitor.runOnAppOpen(groupId: profile.groupId);
    }

    final orders = await db.getOrdersForGroup(profile.groupId);
    final members = await db.getMembersForGroup(profile.groupId);
    final workerMembers = members
        .where((m) => m.role != Role.operator.name)
        .toList();
    final nameMap = {for (final m in members) m.id: m.displayName};

    final activeOrders = orders
        .where(
          (o) =>
              o.status == OrderStatus.confirmed.name ||
              o.status == OrderStatus.allocated.name ||
              o.status == OrderStatus.inProgress.name,
        )
        .toList();

    var totalOrdered = 0;
    var totalDone = 0;
    for (final o in activeOrders) {
      totalOrdered += o.quantity;
      final prog = await db.getProgressEntriesForOrder(o.id);
      totalDone += prog.fold<int>(0, (s, e) => s + e.units);
    }
    final pct = totalOrdered > 0
        ? math.min(100, (totalDone * 100) ~/ totalOrdered)
        : 0;

    final ledgers = await db.getLedgersForGroup(profile.groupId);
    var pendingPayoutPaise = 0;
    final inbox = <_InboxAlertItem>[];
    for (final l in ledgers) {
      if (l.status == 'published' || l.status == 'approved') {
        pendingPayoutPaise += l.totalNetPaise;
        inbox.add(
          _InboxAlertItem(
            urgencyRank: 2,
            route: '/l/orders/${l.orderId}/payout',
            title: 'Payout ready for quorum',
            reason:
                'Net ${(l.totalNetPaise / 100).toStringAsFixed(0)} '
                'rupees awaits approval.',
            suggestedByAgent: false,
          ),
        );
      }
    }

    final openAlerts = await db.getOpenDelayAlertsForGroup(profile.groupId);
    final pendingProposals = await db.getPendingProposalsForGroup(
      profile.groupId,
    );

    final behindMemberIds = <String>{};
    for (final a in openAlerts) {
      if (a.memberId != null) {
        behindMemberIds.add(a.memberId!);
      }
    }

    String humanizeIds(String text) {
      var out = text;
      for (final entry in nameMap.entries) {
        out = out.replaceAll(entry.key, entry.value);
      }
      return out;
    }

    for (final p in pendingProposals) {
      final parsed = proposalFromRow(p);
      final isReassign = parsed is ReassignmentProposalRecord;
      final rawReason = isTamil && parsed.reasonsTa.isNotEmpty
          ? parsed.reasonsTa.first
          : (parsed.reasonsEn.isNotEmpty
                ? parsed.reasonsEn.first
                : 'Review Kuralvi proposal');
      final reason = humanizeIds(rawReason);
      final targetRoute = switch (parsed) {
        ReassignmentProposalRecord() ||
        BuyerExtensionProposalRecord() => '/l/orders/${p.orderId}/delay',
        AllocationProposalRecord() => '/l/orders/${p.orderId}/allocation',
      };
      String title;
      if (isReassign) {
        final orderAlert = openAlerts
            .where((a) => a.orderId == p.orderId)
            .firstOrNull;
        final who = orderAlert == null ? null : nameMap[orderAlert.memberId];
        title = who != null
            ? '$who is ${orderAlert!.daysLate} days behind — '
                  'Suggested reassignment'
            : 'Suggested reassignment';
      } else {
        title = parsed is AllocationProposalRecord
            ? 'Allocation ready'
            : 'Buyer extension draft';
      }
      inbox.add(
        _InboxAlertItem(
          urgencyRank: isReassign ? 0 : 1,
          route: targetRoute,
          title: title,
          reason: reason,
          suggestedByAgent: true,
          isDanger: isReassign,
        ),
      );
    }

    // Surface open delay alerts that don't yet have a reassignment card
    if (openAlerts.isNotEmpty && !inbox.any((item) => item.urgencyRank == 0)) {
      for (final alert in openAlerts) {
        final who = nameMap[alert.memberId] ?? 'Member';
        inbox.add(
          _InboxAlertItem(
            urgencyRank: 0,
            route: '/l/orders/${alert.orderId}/delay',
            title: '$who is ${alert.daysLate} days behind',
            reason: 'Forecast finish ${alert.forecastFinish} — open L07 plan.',
            suggestedByAgent: true,
            isDanger: true,
          ),
        );
      }
    }

    inbox.sort((a, b) => a.urgencyRank.compareTo(b.urgencyRank));

    return _LeaderHomeSnapshot(
      activeOrdersCount: activeOrders.length,
      groupProgressPct: pct,
      pendingPayoutsPaise: pendingPayoutPaise,
      totalMembers: workerMembers.length,
      behindMembersCount: behindMemberIds.length,
      inboxItems: inbox,
    );
  }

  void _speakOpenSummary(_LeaderHomeSnapshot snap) {
    final profile = ref.read(activeProfileProvider);
    final now = ref.read(nowProvider)().toLocal();
    final key = 'l01:${profile.id}:${now.year}-${now.month}-${now.day}';
    final spoken = ref.read(firstOpenGreetingSpokenProvider);
    if (spoken.contains(key)) return;

    final isTa = ref.read(localeProvider).languageCode == 'ta';
    final msg = isTa
        ? '${snap.activeOrdersCount} ஆர்டர்கள் செயல்பாட்டில். '
              '${snap.behindMembersCount} உறுப்பினர் பின்தங்கியுள்ளார். '
              '${snap.inboxItems.length} ஒப்புதல் காத்திருக்கிறது.'
        : '${snap.activeOrdersCount} orders active. '
              '${snap.behindMembersCount} member behind. '
              '${snap.inboxItems.length} item waiting for review.';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(firstOpenGreetingSpokenProvider.notifier).state = {
        ...ref.read(firstOpenGreetingSpokenProvider),
        key,
      };
      unawaited(speakUiSummary(ref, msg));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    final cloudOnline = ref.watch(cloudAiAvailableProvider);
    ref.watch(dataRevisionProvider);
    final isOperator = profile.role == Role.operator;

    return FutureBuilder<_LeaderHomeSnapshot>(
      future: _loadSnapshot(),
      builder: (context, snapshot) {
        final snap = snapshot.data;
        if (snap != null) {
          _speakOpenSummary(snap);
        }

        final payoutDisplay = snap == null
            ? '₹0'
            : '₹${snap.pendingPayoutsPaise ~/ 100}';
        final activeMembersLabel = snap == null
            ? '—'
            : '${snap.totalMembers} '
                  '(${snap.behindMembersCount} behind)';

        return KuralviPageScaffold(
          title: 'L01 · ${l10n.l01Title(profile.name)}',
          spokenSummary: '${snap?.activeOrdersCount ?? 0} orders active',
          isTabRoot: true,
          isHomeTab: true,
          extraActions: [
            if (!isOperator)
              IconButton(
                tooltip: l10n.l15Title,
                onPressed: () => context.push('/l/announce'),
                icon: const Icon(Icons.campaign_outlined),
              ),
          ],
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(KuralviSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: KuralviSpacing.s8,
                  runSpacing: KuralviSpacing.s4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      isOperator
                          ? 'Café Operator (Read-only) · ${profile.groupName}'
                          : 'Group Leader · ${profile.groupName}',
                      style: KuralviTypography.caption,
                    ),
                    if (!cloudOnline)
                      Chip(
                        avatar: const Icon(
                          Icons.offline_bolt_outlined,
                          size: 16,
                        ),
                        label: Text(l10n.offlineVoiceChip),
                      ),
                  ],
                ),
                if (isOperator) ...[
                  const SizedBox(height: KuralviSpacing.s12),
                  Card(
                    color: KuralviColors.info100,
                    child: Padding(
                      padding: const EdgeInsets.all(KuralviSpacing.s12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Read-only overview — JanAI Café operator has no '
                            'approvals or payouts access.',
                            style: KuralviTypography.body,
                          ),
                          const SizedBox(height: KuralviSpacing.s8),
                          Wrap(
                            spacing: KuralviSpacing.s8,
                            runSpacing: KuralviSpacing.s8,
                            children: [
                              FilledButton.icon(
                                onPressed: () =>
                                    context.push('/l/group/assist'),
                                icon: const Icon(Icons.edit_note_rounded),
                                label: Text(l10n.l13Title),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => context.push('/l/sync'),
                                icon: const Icon(Icons.sync_rounded),
                                label: Text(l10n.l14Title),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: KuralviSpacing.s12),
                // 4 KPI Cards (`docs/13` L01)
                Wrap(
                  spacing: KuralviSpacing.s8,
                  runSpacing: KuralviSpacing.s8,
                  children: [
                    _KpiCard(
                      title: l10n.l01ActiveOrders,
                      value: '${snap?.activeOrdersCount ?? 0}',
                    ),
                    _KpiCard(
                      title: l10n.l01GroupProgress,
                      value: '${snap?.groupProgressPct ?? 0}%',
                      progressFraction: (snap?.groupProgressPct ?? 0) / 100.0,
                    ),
                    _KpiCard(
                      title: l10n.l01PendingPayouts,
                      value: payoutDisplay,
                      accentColor: KuralviColors.moneyDue,
                    ),
                    _KpiCard(
                      title: l10n.l01MembersActive,
                      value: activeMembersLabel,
                    ),
                  ],
                ),
                const SizedBox(height: KuralviSpacing.s20),
                if (!isOperator) ...[
                  Text('⚠ ${l10n.l01NeedsYou}', style: KuralviTypography.title),
                  const SizedBox(height: KuralviSpacing.s8),
                  if (snap == null || snap.inboxItems.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(KuralviSpacing.s16),
                        child: Text(
                          'All orders on track — no urgent items right now.',
                          style: KuralviTypography.body,
                        ),
                      ),
                    )
                  else
                    for (var i = 0; i < snap.inboxItems.length; i += 1)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: KuralviSpacing.s8,
                        ),
                        child: Card(
                          key: ValueKey<String>('l01_inbox_item_$i'),
                          color: snap.inboxItems[i].isDanger
                              ? KuralviColors.danger100
                              : KuralviColors.primary50,
                          child: ListTile(
                            minTileHeight: KuralviSpacing.minTouchLeaderWeb,
                            leading: Icon(
                              snap.inboxItems[i].isDanger
                                  ? Icons.warning_amber_rounded
                                  : Icons.auto_awesome_rounded,
                              color: snap.inboxItems[i].isDanger
                                  ? KuralviColors.danger500
                                  : KuralviColors.primary700,
                            ),
                            title: Wrap(
                              spacing: KuralviSpacing.s8,
                              runSpacing: KuralviSpacing.s4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  snap.inboxItems[i].title,
                                  style: KuralviTypography.body.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (snap.inboxItems[i].suggestedByAgent)
                                  Text(
                                    l10n.suggestedByKuralvi,
                                    style: KuralviTypography.caption.copyWith(
                                      color: KuralviColors.primary700,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                              ],
                            ),
                            subtitle: Text(
                              snap.inboxItems[i].reason,
                              style: KuralviTypography.caption,
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => context.push(snap.inboxItems[i].route),
                          ),
                        ),
                      ),
                  const SizedBox(height: KuralviSpacing.s16),
                  const Text('Quick Actions', style: KuralviTypography.title),
                  const SizedBox(height: KuralviSpacing.s8),
                  Wrap(
                    spacing: KuralviSpacing.s8,
                    runSpacing: KuralviSpacing.s8,
                    children: [
                      _TileButton(
                        icon: Icons.mic_rounded,
                        label: l10n.l02Title,
                        onTap: () => context.push('/l/intake'),
                      ),
                      _TileButton(
                        icon: Icons.inventory_2_outlined,
                        label: l10n.l12Title,
                        onTap: () => context.push('/l/orders'),
                      ),
                      _TileButton(
                        icon: Icons.group_outlined,
                        label: l10n.l10Title,
                        onTap: () => context.push('/l/group'),
                      ),
                      _TileButton(
                        icon: Icons.edit_note_rounded,
                        label: l10n.l13Title,
                        onTap: () => context.push('/l/group/assist'),
                      ),
                      _TileButton(
                        icon: Icons.sync_rounded,
                        label: l10n.l14Title,
                        onTap: () => context.push('/l/sync'),
                      ),
                    ],
                  ),
                  const SizedBox(height: KuralviSpacing.s16),
                  const Text('Roadmap Modules', style: KuralviTypography.title),
                  const SizedBox(height: KuralviSpacing.s8),
                  Wrap(
                    spacing: KuralviSpacing.s8,
                    runSpacing: KuralviSpacing.s8,
                    children: [
                      for (final label in const [
                        'Sales & Buyers',
                        'Inventory',
                        'Loans',
                        'Meetings',
                      ])
                        _RoadmapSoonTile(
                          label: label,
                          soonLabel: l10n.l01SoonBadge,
                        ),
                    ],
                  ),
                ],
                if (kDebugMode) ...[
                  const SizedBox(height: KuralviSpacing.s16),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/debug/sim'),
                    icon: const Icon(Icons.science_outlined),
                    label: const Text('Demo Simulation Menu (Debug)'),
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

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    this.progressFraction,
    this.accentColor,
  });

  final String title;
  final String value;
  final double? progressFraction;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 158,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(KuralviSpacing.s12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: KuralviTypography.caption),
              const SizedBox(height: KuralviSpacing.s4),
              Text(
                value,
                style: KuralviTypography.title.copyWith(
                  color: accentColor ?? KuralviColors.primary700,
                ),
              ),
              if (progressFraction != null) ...[
                const SizedBox(height: KuralviSpacing.s8),
                LinearProgressIndicator(value: progressFraction),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TileButton extends StatelessWidget {
  const _TileButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, color: KuralviColors.primary700, size: 18),
      label: Text(label),
      onPressed: onTap,
    );
  }
}

class _RoadmapSoonTile extends StatelessWidget {
  const _RoadmapSoonTile({required this.label, required this.soonLabel});

  final String label;
  final String soonLabel;

  @override
  Widget build(BuildContext context) {
    return Chip(
      backgroundColor: KuralviColors.primary50,
      label: Text('$label · $soonLabel'),
    );
  }
}
