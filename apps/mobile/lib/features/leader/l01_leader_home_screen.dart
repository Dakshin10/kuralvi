import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/demo_config.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/agent/proposals.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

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
    required this.village,
    required this.activeOrdersCount,
    required this.groupProgressPct,
    required this.pendingPayoutsPaise,
    required this.totalMembers,
    required this.behindMembersCount,
    required this.inboxItems,
  });

  final String? village;
  final int activeOrdersCount;
  final int groupProgressPct;
  final int pendingPayoutsPaise;
  final int totalMembers;
  final int behindMembersCount;
  final List<_InboxAlertItem> inboxItems;
}

/// Leader Home screen.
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

    if (profile.role == Role.leader) {
      await monitor.runOnAppOpen(groupId: profile.groupId);
    }

    final group = await db.getGroupById(profile.groupId);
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
                'Net ₹${(l.totalNetPaise / 100).toStringAsFixed(0)} '
                'awaits approval.',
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

    if (openAlerts.isNotEmpty && !inbox.any((item) => item.urgencyRank == 0)) {
      for (final alert in openAlerts) {
        final who = nameMap[alert.memberId] ?? 'Member';
        inbox.add(
          _InboxAlertItem(
            urgencyRank: 0,
            route: '/l/orders/${alert.orderId}/delay',
            title: '$who is ${alert.daysLate} days behind',
            reason: 'Forecast finish ${alert.forecastFinish} — review plan.',
            suggestedByAgent: true,
            isDanger: true,
          ),
        );
      }
    }

    inbox.sort((a, b) => a.urgencyRank.compareTo(b.urgencyRank));

    return _LeaderHomeSnapshot(
      village: group?.village,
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
    final demoMode = ref.watch(demoModeProvider);
    ref.watch(dataRevisionProvider);
    final isOperator = profile.role == Role.operator;

    return FutureBuilder<_LeaderHomeSnapshot>(
      future: _loadSnapshot(),
      builder: (context, snapshot) {
        final snap = snapshot.data;
        if (snap != null) {
          _speakOpenSummary(snap);
        }

        final payoutPaise = snap?.pendingPayoutsPaise ?? 0;
        final payoutDisplay = '₹${payoutPaise ~/ 100}';
        final activeMembersLabel = snap == null
            ? '—'
            : '${snap.totalMembers} (${snap.behindMembersCount} behind)';

        return KuralviPageScaffold(
          title: l10n.l01Title(profile.name),
          spokenSummary: '${snap?.activeOrdersCount ?? 0} orders active',
          isTabRoot: true,
          isHomeTab: true,
          showBell: !isOperator,
          hasUnreadNotifications: (snap?.inboxItems.length ?? 0) > 0,
          onBellPressed: () => context.push('/l/announce'),
          body: SingleChildScrollView(
            padding: kuralviScreenPadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GreetingCard(
                  name: profile.name,
                  shgName: isOperator
                      ? 'Café Operator · ${profile.groupName}'
                      : profile.groupName,
                  village: snap?.village,
                  greetingOverride: l10n.l01Title(profile.name),
                  illustration: MemberAvatar(name: profile.name, size: 48),
                ),
                if (!cloudOnline) ...[
                  const SizedBox(height: KuralviSpacing.s8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: StatusPill(
                      variant: StatusPillVariant.pending,
                      label: l10n.offlineVoiceChip,
                    ),
                  ),
                ],
                if (isOperator) ...[
                  const SizedBox(height: KuralviSpacing.s12),
                  SectionCard(
                    title: 'Read-only Overview',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'JanAI Café operator has no approvals or payouts access.',
                          style: KuralviTypography.body,
                        ),
                        const SizedBox(height: KuralviSpacing.s12),
                        Wrap(
                          spacing: KuralviSpacing.s8,
                          runSpacing: KuralviSpacing.s8,
                          children: [
                            PrimaryButton(
                              label: l10n.l13Title,
                              icon: Icons.edit_note_rounded,
                              fullWidth: false,
                              onPressed: () => context.push('/l/group/assist'),
                            ),
                            SecondaryButton(
                              label: l10n.l14Title,
                              icon: Icons.sync_rounded,
                              fullWidth: false,
                              onPressed: () => context.push('/l/sync'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: KuralviSpacing.s12),
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        label: l10n.l01ActiveOrders,
                        value: '${snap?.activeOrdersCount ?? 0}',
                        backgroundColor: KuralviColors.tintMint,
                        onTap: () => context.go('/l/orders'),
                      ),
                    ),
                    const SizedBox(width: KuralviSpacing.s12),
                    Expanded(
                      child: StatTile(
                        label: l10n.l01GroupProgress,
                        value: '${snap?.groupProgressPct ?? 0}%',
                        backgroundColor: KuralviColors.tintSky,
                        progress: (snap?.groupProgressPct ?? 0) / 100.0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: KuralviSpacing.s12),
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        label: l10n.l01PendingPayouts,
                        value: payoutDisplay,
                        backgroundColor: KuralviColors.tintPeach,
                        isMoneyOwed: true,
                        numericValue: payoutPaise,
                        onTap: isOperator
                            ? null
                            : () => context.go('/l/payments'),
                      ),
                    ),
                    const SizedBox(width: KuralviSpacing.s12),
                    Expanded(
                      child: StatTile(
                        label: l10n.l01MembersActive,
                        value: activeMembersLabel,
                        backgroundColor: KuralviColors.tintLilac,
                        onTap: () => context.go('/l/group'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: KuralviSpacing.s20),
                if (!isOperator) ...[
                  Text(l10n.l01NeedsYou, style: KuralviTypography.subtitle),
                  const SizedBox(height: KuralviSpacing.s12),
                  if (snap == null || snap.inboxItems.isEmpty)
                    SectionCard(
                      child: Text(
                        'All orders on track — no urgent items right now.',
                        style: KuralviTypography.body,
                      ),
                    )
                  else
                    for (var i = 0; i < snap.inboxItems.length; i += 1)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: KuralviSpacing.s12,
                        ),
                        child: AlertCard(
                          key: ValueKey<String>('l01_inbox_item_$i'),
                          leadingIcon: snap.inboxItems[i].isDanger
                              ? Icons.warning_amber_rounded
                              : Icons.auto_awesome_rounded,
                          title: snap.inboxItems[i].title,
                          body: snap.inboxItems[i].suggestedByAgent
                              ? '${l10n.suggestedByKuralvi} · ${snap.inboxItems[i].reason}'
                              : snap.inboxItems[i].reason,
                          onTap: () => context.push(snap.inboxItems[i].route),
                        ),
                      ),
                  const SizedBox(height: KuralviSpacing.s8),
                  SectionCard(
                    title: 'Quick Actions',
                    child: Wrap(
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
                          onTap: () => context.go('/l/orders'),
                        ),
                        _TileButton(
                          icon: Icons.group_outlined,
                          label: l10n.l10Title,
                          onTap: () => context.go('/l/group'),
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
                  ),
                  const SizedBox(height: KuralviSpacing.s12),
                  SectionCard(
                    title: 'Roadmap Modules',
                    child: Wrap(
                      spacing: KuralviSpacing.s8,
                      runSpacing: KuralviSpacing.s8,
                      children: [
                        for (final label in const [
                          'Sales & Buyers',
                          'Inventory',
                          'Loans',
                          'Meetings',
                        ])
                          StatusPill(
                            variant: StatusPillVariant.pending,
                            label: '$label · ${l10n.l01SoonBadge}',
                          ),
                      ],
                    ),
                  ),
                ],
                if (demoMode) ...[
                  const SizedBox(height: KuralviSpacing.s16),
                  SecondaryButton(
                    icon: Icons.science_outlined,
                    label: 'Demo Simulation Menu',
                    onPressed: () => context.push('/debug/sim'),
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
      avatar: Icon(icon, color: KuralviColors.primary, size: 18),
      label: Text(label),
      backgroundColor: KuralviColors.primaryLight,
      side: const BorderSide(color: KuralviColors.border),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
      ),
      onPressed: onTap,
    );
  }
}
