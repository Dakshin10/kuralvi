import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/repositories/role_scoped_repository.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

final class _MemberOrderSummary {
  const _MemberOrderSummary({
    required this.orderId,
    required this.title,
    required this.assignedUnits,
    required this.completedUnits,
    required this.deadline,
    required this.daysLeft,
    required this.todayTarget,
    required this.reassignedVersion,
  });

  final String orderId;
  final String title;
  final int assignedUnits;
  final int completedUnits;
  final String deadline;
  final int daysLeft;
  final int todayTarget;
  final int reassignedVersion;
}

final class _MemberHomeSnapshot {
  const _MemberHomeSnapshot({
    required this.orders,
    required this.ownEarnedPaise,
    required this.unreadMessagesCount,
    required this.publishedLedgerId,
  });

  final List<_MemberOrderSummary> orders;
  final int ownEarnedPaise;
  final int unreadMessagesCount;
  final String? publishedLedgerId;
}

/// M03 — Member Home ("My Work Today", `docs/12` M03, `docs/10` F3).
/// Strictly role-scoped to the active profile; never renders or speaks another
/// member's records or earnings (`docs/15` §6, `T-SEC-1`).
class M03HomeScreen extends ConsumerStatefulWidget {
  const M03HomeScreen({super.key});

  @override
  ConsumerState<M03HomeScreen> createState() => _M03HomeScreenState();
}

class _M03HomeScreenState extends ConsumerState<M03HomeScreen> {
  Future<_MemberHomeSnapshot> _loadSnapshot() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final repo = ref.read(roleScopedRepoProvider);
    final now = ref.read(nowProvider)().toUtc();
    final viewer = ActiveViewer(
      profileId: profile.id,
      groupId: profile.groupId,
      role: profile.role == Role.leader ? Role.member : profile.role,
    );

    final allOrders = await db.getOrdersForGroup(profile.groupId);
    final isTamil = ref.read(localeProvider).languageCode == 'ta';
    final summaries = <_MemberOrderSummary>[];

    for (final o in allOrders) {
      if (o.status != OrderStatus.allocated.name &&
          o.status != OrderStatus.inProgress.name) {
        continue;
      }
      final allocRes = await repo.getAllocationLines(
        viewer,
        o.id,
        targetMemberId: profile.id,
      );
      final progRes = await repo.getProgressEntries(
        viewer,
        o.id,
        targetMemberId: profile.id,
      );
      if (allocRes is! Ok<List<dynamic>> || progRes is! Ok<List<dynamic>>) {
        continue;
      }
      final allocs = (allocRes as Ok<List<dynamic>>).value;
      if (allocs.isEmpty) continue;
      final maxVer = allocs
          .map((a) => (a as dynamic).allocationVersion as int)
          .reduce(math.max);
      final assigned = allocs
          .where((a) => (a as dynamic).allocationVersion == maxVer)
          .fold<int>(0, (s, a) => s + ((a as dynamic).units as int));
      if (assigned <= 0) continue;

      final done = (progRes as Ok<List<dynamic>>).value.fold<int>(
        0,
        (s, e) => s + ((e as dynamic).units as int),
      );
      final remaining = math.max(0, assigned - done);
      final today = DateTime.utc(now.year, now.month, now.day);
      final parsedDue = DateTime.tryParse(o.deadline);
      final due = parsedDue != null
          ? DateTime.utc(parsedDue.year, parsedDue.month, parsedDue.day)
          : today;
      final daysLeft = math.max(1, due.difference(today).inDays);
      final target = remaining == 0
          ? 0
          : (remaining + daysLeft - 1) ~/ daysLeft;

      summaries.add(
        _MemberOrderSummary(
          orderId: o.id,
          title: isTamil ? o.productNameTa : o.productName,
          assignedUnits: assigned,
          completedUnits: done,
          deadline: o.deadline,
          daysLeft: daysLeft,
          todayTarget: target,
          reassignedVersion: maxVer,
        ),
      );
    }

    // Own earnings across published/approved ledgers only via RoleScopedRepo
    var ownEarnedPaise = 0;
    String? publishedLedgerId;
    final ledgers = await db.getLedgersForGroup(profile.groupId);
    for (final led in ledgers) {
      if (led.status == 'published') {
        publishedLedgerId ??= led.id;
      }
      final linesRes = await repo.getLedgerLines(
        viewer,
        led.id,
        targetMemberId: profile.id,
      );
      if (linesRes is Ok<List<dynamic>>) {
        for (final l in (linesRes as Ok<List<dynamic>>).value) {
          ownEarnedPaise += (l as dynamic).amountPaise as int;
        }
      }
    }

    // Estimate from accepted work when no published ledger yet
    if (ownEarnedPaise == 0 && allOrders.isNotEmpty) {
      final firstRate = allOrders.first.ratePaisePerUnit ?? 7000;
      final totalDone = summaries.fold<int>(0, (s, e) => s + e.completedUnits);
      ownEarnedPaise = totalDone * firstRate;
    }

    final announcements = await repo.getAnnouncements(viewer);
    final receipts = await db.getAnnouncementReceiptsForMember(profile.id);
    final heardIds = {
      for (final r in receipts)
        if (r.heardAt != null) r.announcementId,
    };
    final unreadCount = announcements
        .where((a) => !heardIds.contains(a.id))
        .length;

    return _MemberHomeSnapshot(
      orders: summaries,
      ownEarnedPaise: ownEarnedPaise,
      unreadMessagesCount: unreadCount,
      publishedLedgerId: publishedLedgerId,
    );
  }

  void _maybeSpeakFirstOpenGreeting(_MemberHomeSnapshot snap) {
    final profile = ref.read(activeProfileProvider);
    final now = ref.read(nowProvider)().toLocal();
    final todayKey = '${profile.id}:${now.year}-${now.month}-${now.day}';
    final spokenSet = ref.read(firstOpenGreetingSpokenProvider);
    if (spokenSet.contains(todayKey) || snap.orders.isEmpty) return;

    final first = snap.orders.first;
    final targetWords = verbaliseTamilNumber(first.todayTarget);
    final doneWords = verbaliseTamilNumber(first.completedUnits);
    final text =
        '${profile.name}, இன்று $targetWords பைகள் செய்ய வேண்டும். '
        '$doneWords முடிந்தது.';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(firstOpenGreetingSpokenProvider.notifier).state = {
        ...ref.read(firstOpenGreetingSpokenProvider),
        todayKey,
      };
      unawaited(speakUiSummary(ref, text));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    final syncState = ref.watch(syncStateProvider);
    ref.watch(dataRevisionProvider);

    return FutureBuilder<_MemberHomeSnapshot>(
      future: _loadSnapshot(),
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (data != null) {
          _maybeSpeakFirstOpenGreeting(data);
        }

        final visibleOrders = (data?.orders ?? const <_MemberOrderSummary>[])
            .take(2)
            .toList();
        final summarySpeech = visibleOrders.isNotEmpty
            ? '${l10n.m03Greeting(profile.name)}. '
                  '${l10n.m03TodayTarget(visibleOrders.first.todayTarget)}'
            : '${l10n.m03Greeting(profile.name)}. ${l10n.m03EmptyWork}';

        return KuralviPageScaffold(
          title: 'M03 · ${l10n.m03Greeting(profile.name)}',
          spokenSummary: summarySpeech,
          isTabRoot: true,
          isHomeTab: true,
          extraActions: [
            IconButton(
              tooltip: l10n.m10Title,
              onPressed: () => context.push('/m/messages'),
              icon: Badge.count(
                isLabelVisible: (data?.unreadMessagesCount ?? 0) > 0,
                count: data?.unreadMessagesCount ?? 0,
                child: const Icon(Icons.notifications_none_rounded),
              ),
            ),
          ],
          body: ListView(
            padding: const EdgeInsets.all(KuralviSpacing.s16),
            children: [
              Wrap(
                spacing: KuralviSpacing.s8,
                runSpacing: KuralviSpacing.s4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${l10n.roleMember} · ${profile.groupName}',
                    style: KuralviTypography.caption,
                  ),
                  if (syncState == SyncVisualState.savedLocally)
                    SyncStateIcon(state: syncState),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.m03MyWorkToday,
                      style: KuralviTypography.title,
                    ),
                  ),
                  if ((data?.orders.length ?? 0) > 2)
                    TextButton(
                      onPressed: () => context.go('/m/work'),
                      child: Text(l10n.m03SeeAllOrders),
                    ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s8),
              if (visibleOrders.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(KuralviSpacing.s20),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.work_outline_rounded,
                          size: 40,
                          color: KuralviColors.primary400,
                        ),
                        const SizedBox(height: KuralviSpacing.s8),
                        Text(
                          l10n.m03EmptyWork,
                          style: KuralviTypography.body,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                for (final order in visibleOrders) ...[
                  ProgressCard(
                    title: order.title,
                    assignedUnits: order.assignedUnits,
                    completedUnits: order.completedUnits,
                    dueLabel: '${order.deadline} (${order.daysLeft}d)',
                    todayTargetLabel: l10n.m03TodayTarget(order.todayTarget),
                    onTap: () =>
                        context.push('/m/work/${order.orderId}/report'),
                  ),
                  if (order.reassignedVersion > 1) ...[
                    const SizedBox(height: KuralviSpacing.s8),
                    Card(
                      color: KuralviColors.warning100,
                      child: ListTile(
                        leading: const Icon(
                          Icons.swap_horiz_rounded,
                          color: KuralviColors.warning500,
                        ),
                        title: Text(
                          l10n.m03TaskChangedCard,
                          style: KuralviTypography.body,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () =>
                            context.push('/m/work/${order.orderId}/report'),
                      ),
                    ),
                  ],
                  const SizedBox(height: KuralviSpacing.s12),
                ],
              if (data?.publishedLedgerId != null) ...[
                Card(
                  color: KuralviColors.primary50,
                  child: ListTile(
                    key: const Key('m03_agree_payout_card'),
                    leading: const Icon(
                      Icons.thumb_up_alt_outlined,
                      color: KuralviColors.primary500,
                    ),
                    title: Text(
                      l10n.m03AgreePayoutCard,
                      style: KuralviTypography.body,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(
                      '/m/earnings/${data!.publishedLedgerId}/agree',
                    ),
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s12),
              ],
              if (profile.role == Role.approver &&
                  data?.publishedLedgerId != null) ...[
                Card(
                  color: KuralviColors.accent100,
                  child: ListTile(
                    key: const Key('m03_approver_card'),
                    leading: const Icon(
                      Icons.verified_outlined,
                      color: KuralviColors.warning500,
                    ),
                    title: Text(
                      'Approvals · ${l10n.quorumTitle}',
                      style: KuralviTypography.body,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(
                      '/l/orders/${visibleOrders.firstOrNull?.orderId ?? 'ord_demo'}/payout',
                    ),
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s12),
              ],
              Row(
                children: [
                  Expanded(
                    child: _HomeTile(
                      icon: Icons.mic_rounded,
                      label: l10n.m03TileReport,
                      onTap: () => context.go('/m/work'),
                    ),
                  ),
                  const SizedBox(width: KuralviSpacing.s12),
                  Expanded(
                    child: _HomeTile(
                      icon: Icons.currency_rupee_rounded,
                      label: l10n.m03TileEarnings,
                      valueLabel: data != null
                          ? '₹${data.ownEarnedPaise ~/ 100}'
                          : null,
                      onTap: () => context.go('/m/earnings'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s12),
              Row(
                children: [
                  Expanded(
                    child: _HomeTile(
                      icon: Icons.description_outlined,
                      label: l10n.m03TileRecords,
                      onTap: () => context.push('/m/records'),
                    ),
                  ),
                  const SizedBox(width: KuralviSpacing.s12),
                  Expanded(
                    child: _HomeTile(
                      icon: Icons.chat_bubble_outline_rounded,
                      label: l10n.m03TileMessages,
                      valueLabel: data != null && data.unreadMessagesCount > 0
                          ? '${data.unreadMessagesCount} ${l10n.m10Unheard}'
                          : null,
                      onTap: () => context.push('/m/messages'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HomeTile extends StatelessWidget {
  const _HomeTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.valueLabel,
  });

  final IconData icon;
  final String label;
  final String? valueLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: valueLabel == null ? label : '$label $valueLabel',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        child: Container(
          constraints: const BoxConstraints(
            minHeight: KuralviSpacing.minTouchMember + 24,
          ),
          padding: const EdgeInsets.all(KuralviSpacing.s16),
          decoration: BoxDecoration(
            color: KuralviColors.surface,
            borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
            border: Border.all(color: KuralviColors.border),
            boxShadow: KuralviSpacing.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: KuralviColors.primary500, size: 28),
              const SizedBox(height: KuralviSpacing.s8),
              Text(label, style: KuralviTypography.body),
              if (valueLabel != null) ...[
                const SizedBox(height: KuralviSpacing.s4),
                Text(
                  valueLabel!,
                  style: KuralviTypography.bodyLg.copyWith(
                    color: KuralviColors.primary700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
