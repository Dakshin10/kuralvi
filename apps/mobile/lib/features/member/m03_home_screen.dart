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
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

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
    required this.village,
    required this.orders,
    required this.ownEarnedPaise,
    required this.unreadMessagesCount,
    required this.publishedLedgerId,
  });

  final String? village;
  final List<_MemberOrderSummary> orders;
  final int ownEarnedPaise;
  final int unreadMessagesCount;
  final String? publishedLedgerId;
}

/// Member Home ("My Work Today"). Strictly role-scoped to the active profile.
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

    final group = await db.getGroupById(profile.groupId);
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
      village: group?.village,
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
          title: l10n.m03Greeting(profile.name),
          spokenSummary: summarySpeech,
          isTabRoot: true,
          isHomeTab: true,
          showBell: true,
          hasUnreadNotifications: (data?.unreadMessagesCount ?? 0) > 0,
          onBellPressed: () => context.go('/m/messages'),
          body: ListView(
            padding: kuralviScreenPadding(context),
            children: [
              GreetingCard(
                name: profile.name,
                shgName: '${l10n.roleMember} · ${profile.groupName}',
                village: data?.village,
                greetingOverride: l10n.m03Greeting(profile.name),
                illustration: MemberAvatar(name: profile.name, size: 48),
              ),
              const SizedBox(height: KuralviSpacing.s16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.m03MyWorkToday,
                      style: KuralviTypography.subtitle,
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
                EmptyState(
                  icon: Icons.work_outline_rounded,
                  title: l10n.m03MyWorkToday,
                  hint: l10n.m03EmptyWork,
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
                    AlertCard(
                      leadingIcon: Icons.swap_horiz_rounded,
                      title: l10n.m03TaskChangedCard,
                      body: l10n.m03TodayTarget(order.todayTarget),
                      onTap: () =>
                          context.push('/m/work/${order.orderId}/report'),
                    ),
                  ],
                  const SizedBox(height: KuralviSpacing.s12),
                ],
              if (data?.publishedLedgerId != null) ...[
                AlertCard(
                  key: const Key('m03_agree_payout_card'),
                  leadingIcon: Icons.thumb_up_alt_outlined,
                  title: l10n.m03AgreePayoutCard,
                  body: '₹${data!.ownEarnedPaise ~/ 100}',
                  actionLabel: l10n.confirm,
                  onAction: () => context.push(
                    '/m/earnings/${data.publishedLedgerId}/agree',
                  ),
                  onTap: () => context.push(
                    '/m/earnings/${data.publishedLedgerId}/agree',
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s12),
              ],
              if (profile.role == Role.approver &&
                  data?.publishedLedgerId != null) ...[
                AlertCard(
                  key: const Key('m03_approver_card'),
                  leadingIcon: Icons.verified_outlined,
                  title: 'Approvals · ${l10n.quorumTitle}',
                  body: l10n.m03AgreePayoutCard,
                  onTap: () => context.push(
                    '/l/orders/${visibleOrders.firstOrNull?.orderId ?? 'ord_demo'}/payout',
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s12),
              ],
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: l10n.m03TileReport,
                      value: visibleOrders.isNotEmpty
                          ? '${visibleOrders.first.todayTarget}'
                          : '—',
                      backgroundColor: KuralviColors.tintMint,
                      trailing: const Icon(
                        Icons.mic_rounded,
                        color: KuralviColors.primary,
                      ),
                      onTap: () => context.go('/m/work'),
                    ),
                  ),
                  const SizedBox(width: KuralviSpacing.s12),
                  Expanded(
                    child: StatTile(
                      label: l10n.m03TileEarnings,
                      value: data != null
                          ? '₹${data.ownEarnedPaise ~/ 100}'
                          : '₹0',
                      backgroundColor: KuralviColors.tintSky,
                      trailing: const Icon(
                        Icons.currency_rupee_rounded,
                        color: KuralviColors.primary,
                      ),
                      onTap: () => context.go('/m/earnings'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s12),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: l10n.m03TileRecords,
                      value: l10n.l01SoonBadge,
                      backgroundColor: KuralviColors.tintSand,
                      trailing: const Icon(
                        Icons.description_outlined,
                        color: KuralviColors.primary,
                      ),
                      onTap: () => context.push('/m/records'),
                    ),
                  ),
                  const SizedBox(width: KuralviSpacing.s12),
                  Expanded(
                    child: StatTile(
                      label: l10n.m03TileMessages,
                      value: data != null && data.unreadMessagesCount > 0
                          ? '${data.unreadMessagesCount} ${l10n.m10Unheard}'
                          : '0',
                      backgroundColor: KuralviColors.tintLilac,
                      trailing: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: KuralviColors.primary,
                      ),
                      onTap: () => context.go('/m/messages'),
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
