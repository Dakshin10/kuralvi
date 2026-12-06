import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart' show Role;
import 'package:kuralvi_mobile/app/demo_config.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

final class _LeaderHomeViewData {
  const _LeaderHomeViewData({
    required this.shg,
    required this.leaderFirstName,
    required this.metrics,
    required this.activeOrders,
    required this.worstAlert,
    required this.worstOrder,
    required this.recentActivity,
    required this.now,
  });

  final Shg shg;
  final String leaderFirstName;
  final ShgDashboardMetrics metrics;
  final List<Order> activeOrders;
  final OrderDelayAlert? worstAlert;
  final Order? worstOrder;
  final List<ActivityItem> recentActivity;
  final DateTime now;
}

/// Leader Home dashboard driven completely by [kuralviRepositoryProvider].
class L01LeaderHomeScreen extends ConsumerWidget {
  const L01LeaderHomeScreen({super.key});

  Future<_LeaderHomeViewData> _load(WidgetRef ref) async {
    final profile = ref.read(activeProfileProvider);
    if (profile.role == Role.leader) {
      await ref
          .read(orderMonitorProvider)
          .runOnAppOpen(groupId: profile.groupId);
    }
    final repo = ref.read(kuralviRepositoryProvider);
    final now = ref.read(nowProvider)();

    final shg = await repo.getShg();
    final members = await repo.getMembers();
    final metrics = await repo.getDashboardMetrics();
    final activeOrders = await repo.getOrders(
      status: KuralviOrderStatus.active,
    );
    final activity = await repo.getActivity();

    Member? leader;
    for (final m in members) {
      if (m.id == shg.leaderId || m.role == MemberRole.leader) {
        leader = m;
        break;
      }
    }
    final leaderName = leader?.name ?? ref.read(activeProfileProvider).name;
    final leaderFirstName = _firstName(leaderName);

    OrderDelayAlert? worstAlert;
    Order? worstOrder;
    for (final order in activeOrders) {
      final alerts = await repo.delayAlerts(order.id);
      if (alerts.isNotEmpty) {
        final candidate = alerts.first;
        if (worstAlert == null ||
            candidate.behindUnits > worstAlert.behindUnits) {
          worstAlert = candidate;
          worstOrder = order;
        }
      }
    }

    return _LeaderHomeViewData(
      shg: shg,
      leaderFirstName: leaderFirstName,
      metrics: metrics,
      activeOrders: activeOrders,
      worstAlert: worstAlert,
      worstOrder: worstOrder,
      recentActivity: activity.take(3).toList(growable: false),
      now: now,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(dataRevisionProvider);
    final isTa = ref.watch(localeProvider).languageCode == 'ta';
    final isOperator = ref.watch(activeProfileProvider).role == Role.operator;
    final online = ref.watch(onlineConnectivityProvider);
    final syncState = ref.watch(syncStateProvider);
    final navPadding = kuralviScreenPadding(context);
    final topInset = MediaQuery.paddingOf(context).top;

    return FutureBuilder<_LeaderHomeViewData>(
      future: _load(ref),
      builder: (context, snapshot) {
        final data = snapshot.data;
        final spokenSummary = _buildSpokenSummary(data, isTa: isTa);

        final header = KuralviHeader(
          title: 'Kuralvi',
          centerTitle: true,
          roundedBottom: true,
          extraBottomPadding: online ? 24 : 0,
          showDrawer: true,
          onMenuPressed: () => KuralviShellScope.openDrawer(context),
          showBell: true,
          hasUnreadNotifications: true,
          onBellPressed: () => context.push('/l/announce'),
          onReadAloud: () => unawaited(speakUiSummary(ref, spokenSummary)),
          onTitleLongPress: () => showKuralviDemoSheet(context, ref),
          extraActions: [
            Container(
              margin: const EdgeInsets.only(right: KuralviSpacing.s4),
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: KuralviColors.surface,
                shape: BoxShape.circle,
              ),
              child: SyncStateIcon(state: syncState, showLabel: false),
            ),
          ],
          titleWidget: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: KuralviColors.onPrimaryMuted,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.graphic_eq_rounded,
                  size: 16,
                  color: KuralviColors.onPrimary,
                ),
              ),
              const SizedBox(width: KuralviSpacing.s8),
              Flexible(
                child: Text(
                  isTa ? 'குரல்வி' : 'Kuralvi',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: KuralviTypography.title.copyWith(
                    color: KuralviColors.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        );

        final greetingWidget = data == null
            ? const GreetingCard(
                name: 'Kavitha',
                shgName: 'Mullai SHG',
                subtitle: 'Group Leader · Mullai SHG',
                illustration: _ThreeWomenIllustration(),
              )
            : GreetingCard(
                name: data.leaderFirstName,
                shgName: data.shg.name,
                greetingOverride: isTa
                    ? 'வணக்கம், ${data.leaderFirstName}! 👋'
                    : 'Vanakkam, ${data.leaderFirstName}! 👋',
                subtitle: isOperator
                    ? (isTa
                          ? 'உதவியாளர் · ${data.shg.name} (Read-only)'
                          : 'Café Operator · ${data.shg.name} (Read-only)')
                    : (isTa
                          ? 'குழு தலைவி · ${data.shg.name}'
                          : 'Group Leader · ${data.shg.name}'),
                caption: '${data.shg.village}, ${data.shg.district}',
                illustration: const _ThreeWomenIllustration(),
              );

        return Scaffold(
          backgroundColor: KuralviColors.background,
          body: ListView(
            padding: EdgeInsets.only(bottom: navPadding.bottom),
            children: [
              if (!online) ...[
                header,
                OfflineBanner(onTap: () => context.push('/offline')),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    KuralviSpacing.screenPadding,
                    KuralviSpacing.cardGap,
                    KuralviSpacing.screenPadding,
                    0,
                  ),
                  child: greetingWidget,
                ),
              ] else
                Stack(
                  children: [
                    header,
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        KuralviSpacing.screenPadding,
                        topInset + kToolbarHeight + 8,
                        KuralviSpacing.screenPadding,
                        0,
                      ),
                      child: greetingWidget,
                    ),
                  ],
                ),
              if (data == null)
                const Padding(
                  padding: EdgeInsets.all(KuralviSpacing.s24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                const SizedBox(height: KuralviSpacing.cardGap),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KuralviSpacing.screenPadding,
                  ),
                  child: _StatGrid(metrics: data.metrics, isTa: isTa),
                ),
                const SizedBox(height: KuralviSpacing.cardGap),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KuralviSpacing.screenPadding,
                  ),
                  child: _NeedsYouSection(
                    alert: data.worstAlert,
                    order: data.worstOrder,
                    isTa: isTa,
                  ),
                ),
                const SizedBox(height: KuralviSpacing.cardGap),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KuralviSpacing.screenPadding,
                  ),
                  child: _VoiceHeroCard(
                    isTa: isTa,
                    onTap: () => context.push('/l/intake'),
                  ),
                ),
                const SizedBox(height: KuralviSpacing.cardGap),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KuralviSpacing.screenPadding,
                  ),
                  child: _ActiveOrdersSection(
                    orders: data.activeOrders,
                    now: data.now,
                    isTa: isTa,
                  ),
                ),
                const SizedBox(height: KuralviSpacing.cardGap),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KuralviSpacing.screenPadding,
                  ),
                  child: _QuickActionsGrid(
                    isTa: isTa,
                    firstActiveOrderId: data.activeOrders.isNotEmpty
                        ? data.activeOrders.first.id
                        : null,
                  ),
                ),
                const SizedBox(height: KuralviSpacing.cardGap),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KuralviSpacing.screenPadding,
                  ),
                  child: _RecentActivitySection(
                    items: data.recentActivity,
                    now: data.now,
                    isTa: isTa,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  static String _buildSpokenSummary(
    _LeaderHomeViewData? data, {
    required bool isTa,
  }) {
    if (data == null) return isTa ? 'குரல்வி முகப்பு' : 'Kuralvi Leader Home';
    final count = data.metrics.activeOrderCount;
    final due = _formatInr(data.metrics.pendingPayoutsTotal);
    final alert = data.worstAlert;
    final order = data.worstOrder;

    if (isTa) {
      if (alert != null && order != null) {
        final first = _firstName(alert.memberName);
        return '$count செயல்பாட்டில் உள்ள ஆர்டர்கள். $due கொடுக்க வேண்டும். '
            '$first ${alert.behindUnits} பின்தங்கியுள்ளார்.';
      }
      return '$count செயல்பாட்டில் உள்ள ஆர்டர்கள். $due கொடுக்க வேண்டும். '
          'அனைத்து ஆர்டர்களும் சரியான வேகத்தில் உள்ளன.';
    }

    if (alert != null && order != null) {
      final first = _firstName(alert.memberName);
      return '$count active orders. $due to pay. '
          '$first is behind by ${alert.behindUnits} ${order.unit}.';
    }
    return '$count active orders. $due to pay. All orders on track.';
  }
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.metrics, required this.isTa});

  final ShgDashboardMetrics metrics;
  final bool isTa;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: StatTile(
                  key: const Key('l01_stat_active_orders'),
                  label: isTa ? 'செயல்பாட்டு ஆர்டர்கள்' : 'Active Orders',
                  value: '${metrics.activeOrderCount}',
                  backgroundColor: KuralviColors.tintSky,
                  onTap: () => context.go('/l/orders'),
                ),
              ),
              const SizedBox(width: KuralviSpacing.cardGap),
              Expanded(
                child: StatTile(
                  key: const Key('l01_stat_members'),
                  label: isTa ? 'மொத்த உறுப்பினர்கள்' : 'Total Members',
                  value: '${metrics.memberCount}',
                  onTap: () => context.go('/l/group'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: KuralviSpacing.cardGap),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: StatTile(
                  key: const Key('l01_stat_pending_payouts'),
                  label: isTa ? 'நிலுவை சம்பளம்' : 'Pending Payouts',
                  value: _formatInr(metrics.pendingPayoutsTotal),
                  backgroundColor: KuralviColors.tintPeach,
                  isMoneyOwed: true,
                  numericValue: metrics.pendingPayoutsTotal,
                  onTap: () => context.go('/l/payments'),
                ),
              ),
              const SizedBox(width: KuralviSpacing.cardGap),
              Expanded(
                child: StatTile(
                  key: const Key('l01_stat_revenue'),
                  label: isTa ? 'இந்த மாத வருமானம்' : "This Month's Revenue",
                  value: _formatInr(metrics.thisMonthRevenue),
                  backgroundColor: KuralviColors.tintSand,
                  onTap: () => context.go('/l/payments'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NeedsYouSection extends StatelessWidget {
  const _NeedsYouSection({
    required this.alert,
    required this.order,
    required this.isTa,
  });

  final OrderDelayAlert? alert;
  final Order? order;
  final bool isTa;

  @override
  Widget build(BuildContext context) {
    if (alert == null || order == null) {
      return Container(
        key: const Key('l01_all_on_track'),
        padding: const EdgeInsets.symmetric(
          horizontal: KuralviSpacing.s16,
          vertical: KuralviSpacing.s12,
        ),
        decoration: BoxDecoration(
          color: KuralviColors.tintMint,
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
          border: Border.all(color: KuralviColors.border),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: KuralviColors.success,
              size: 20,
            ),
            const SizedBox(width: KuralviSpacing.s8),
            Expanded(
              child: Text(
                isTa
                    ? 'அனைத்து ஆர்டர்களும் சரியான வேகத்தில் ✓'
                    : 'All orders on track ✓',
                style: KuralviTypography.subtitle.copyWith(
                  color: KuralviColors.success,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final shortMember = _shortMemberName(alert!.memberName);
    final shortProduct = isTa
        ? order!.productTa
        : _shortProductName(order!.product);
    final title = isTa
        ? '$shortMember $shortProduct ஆர்டரில் ${alert!.behindUnits} '
              'பின்தங்கியுள்ளார்'
        : '$shortMember is behind by ${alert!.behindUnits} ${order!.unit} '
              'on $shortProduct';

    return SectionCard(
      title: isTa ? 'உங்கள் கவனம் தேவை' : 'Needs you',
      child: AlertCard(
        key: const Key('l01_needs_you_alert'),
        title: title,
        body: alert!.suggestionText,
        actionLabel: isTa ? 'பரிந்துரை பார்க்க' : 'View suggestion',
        onAction: () =>
            context.push('/l/orders/${alert!.orderId}?tab=progress'),
      ),
    );
  }
}

class _VoiceHeroCard extends StatelessWidget {
  const _VoiceHeroCard({required this.isTa, required this.onTap});

  final bool isTa;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('l01_voice_hero_card'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusHeaderBottom),
        boxShadow: KuralviSpacing.cardShadow,
      ),
      child: Material(
        color: KuralviColors.tintPeach,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            KuralviSpacing.radiusHeaderBottom,
          ),
          side: const BorderSide(color: KuralviColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(KuralviSpacing.s16),
            child: Row(
              children: [
                VoiceOrb(
                  size: 80,
                  useAccentColor: true,
                  showLabel: false,
                  semanticLabel: isTa
                      ? 'குழு உதவியாளரிடம் பேசுங்கள்'
                      : 'Speak to your SHG Assistant',
                  onPressed: onTap,
                ),
                const SizedBox(width: KuralviSpacing.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isTa
                            ? 'குழு உதவியாளரிடம் பேசுங்கள்'
                            : 'Speak to your SHG Assistant',
                        style: KuralviTypography.title,
                      ),
                      const SizedBox(height: KuralviSpacing.s4),
                      Text(
                        isTa
                            ? 'ஆர்டர் உருவாக்க, வேலை பிரிக்க, '
                                  'முன்னேற்றம் பார்க்க…'
                            : 'Create an order, assign work, check progress…',
                        style: KuralviTypography.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActiveOrdersSection extends StatelessWidget {
  const _ActiveOrdersSection({
    required this.orders,
    required this.now,
    required this.isTa,
  });

  final List<Order> orders;
  final DateTime now;
  final bool isTa;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: isTa ? 'செயல்பாட்டு ஆர்டர்கள்' : 'Active orders',
      actionLabel: isTa ? 'அனைத்தும்' : 'See all',
      onActionTap: () => context.go('/l/orders'),
      child: Column(
        children: [
          for (var i = 0; i < orders.length; i++) ...[
            if (i > 0) const Divider(height: KuralviSpacing.s20),
            _ActiveOrderRow(order: orders[i], now: now, isTa: isTa),
          ],
        ],
      ),
    );
  }
}

class _ActiveOrderRow extends StatelessWidget {
  const _ActiveOrderRow({
    required this.order,
    required this.now,
    required this.isTa,
  });

  final Order order;
  final DateTime now;
  final bool isTa;

  @override
  Widget build(BuildContext context) {
    final daysLeft = math.max(0, order.deadline.difference(now).inDays);
    final fraction = order.quantity > 0
        ? (order.totalCompleted / order.quantity).clamp(0.0, 1.0)
        : 0.0;
    final tint = order.id.endsWith('9')
        ? KuralviColors.tintSand
        : KuralviColors.tintMint;
    final icon = order.id.endsWith('9')
        ? Icons.shopping_basket_outlined
        : Icons.shopping_bag_outlined;

    return Semantics(
      button: true,
      label: '${order.product} ${order.id}',
      child: InkWell(
        key: Key('l01_order_${order.id}'),
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusInput),
        onTap: () => context.push('/l/orders/${order.id}'),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: KuralviSpacing.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: tint,
                      borderRadius: BorderRadius.circular(
                        KuralviSpacing.radiusInput,
                      ),
                    ),
                    child: Icon(icon, color: KuralviColors.primary),
                  ),
                  const SizedBox(width: KuralviSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isTa ? order.productTa : order.product,
                          style: KuralviTypography.subtitle,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${order.id} · ${order.totalCompleted} / '
                          '${order.quantity} · ${order.completionPercent}%',
                          style: KuralviTypography.caption.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: KuralviSpacing.s8),
                  StatusPill(
                    variant: StatusPillVariant.pending,
                    label: isTa ? '$daysLeftநாள்' : '${daysLeft}d left',
                  ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s8),
              KProgressBar(value: fraction),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid({
    required this.isTa,
    required this.firstActiveOrderId,
  });

  final bool isTa;
  final String? firstActiveOrderId;

  @override
  Widget build(BuildContext context) {
    final allocateRoute = firstActiveOrderId == null
        ? '/l/orders'
        : '/l/orders/$firstActiveOrderId/allocation';

    return SectionCard(
      title: isTa ? 'விரைவு செயல்கள்' : 'Quick actions',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _QuickActionItem(
              key: const Key('l01_qa_new_order'),
              icon: Icons.mic_rounded,
              tint: KuralviColors.tintPeach,
              label: isTa ? 'புதிய ஆர்டர்' : 'New Order',
              onTap: () => context.push('/l/intake'),
            ),
          ),
          Expanded(
            child: _QuickActionItem(
              key: const Key('l01_qa_allocate'),
              icon: Icons.assignment_ind_outlined,
              tint: KuralviColors.tintSky,
              label: isTa ? 'வேலை பிரி' : 'Allocate Work',
              onTap: () => context.push(allocateRoute),
            ),
          ),
          Expanded(
            child: _QuickActionItem(
              key: const Key('l01_qa_payment'),
              icon: Icons.payments_outlined,
              tint: KuralviColors.tintMint,
              label: isTa ? 'பணம் செலுத்து' : 'Record Payment',
              onTap: () => context.go('/l/payments'),
            ),
          ),
          Expanded(
            child: _QuickActionItem(
              key: const Key('l01_qa_announce'),
              icon: Icons.campaign_outlined,
              tint: KuralviColors.tintLilac,
              label: isTa ? 'அறிவிப்பு' : 'Announcement',
              onTap: () => context.push('/l/announce'),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  const _QuickActionItem({
    required this.icon,
    required this.tint,
    required this.label,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final Color tint;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusInput),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: KuralviSpacing.minTouchTarget,
            minHeight: KuralviSpacing.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: KuralviSpacing.s4,
              vertical: KuralviSpacing.s4,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: tint,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: KuralviColors.primary),
                ),
                const SizedBox(height: KuralviSpacing.s8),
                Text(
                  label,
                  style: KuralviTypography.caption.copyWith(
                    color: KuralviColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentActivitySection extends StatelessWidget {
  const _RecentActivitySection({
    required this.items,
    required this.now,
    required this.isTa,
  });

  final List<ActivityItem> items;
  final DateTime now;
  final bool isTa;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: isTa ? 'சமீபத்திய செயல்பாடு' : 'Recent activity',
      actionLabel: isTa ? 'அனைத்தும்' : 'See all',
      onActionTap: () => context.push('/l/activity'),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: KuralviSpacing.s16),
            _ActivityRow(item: items[i], now: now, isTa: isTa),
          ],
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.item,
    required this.now,
    required this.isTa,
  });

  final ActivityItem item;
  final DateTime now;
  final bool isTa;

  @override
  Widget build(BuildContext context) {
    final (icon, bg, fg) = switch (item.kind) {
      ActivityKind.payment => (
        Icons.currency_rupee_rounded,
        KuralviColors.tintMint,
        KuralviColors.success,
      ),
      ActivityKind.progress => (
        Icons.inventory_2_outlined,
        KuralviColors.tintSky,
        KuralviColors.primary,
      ),
      ActivityKind.orderCreated => (
        Icons.mic_none_rounded,
        KuralviColors.tintPeach,
        KuralviColors.warning500,
      ),
      ActivityKind.allocation => (
        Icons.group_outlined,
        KuralviColors.tintLilac,
        KuralviColors.primary,
      ),
      ActivityKind.alert => (
        Icons.warning_amber_rounded,
        KuralviColors.accentLight,
        KuralviColors.warning500,
      ),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Icon(icon, size: 18, color: fg),
        ),
        const SizedBox(width: KuralviSpacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.title, style: KuralviTypography.body),
              const SizedBox(height: 2),
              Text(item.subtitle, style: KuralviTypography.caption),
            ],
          ),
        ),
        const SizedBox(width: KuralviSpacing.s8),
        Text(
          _formatRelativeTime(item.occurredAt, now, isTa: isTa),
          style: KuralviTypography.caption,
        ),
      ],
    );
  }
}

class _ThreeWomenIllustration extends StatelessWidget {
  const _ThreeWomenIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      height: 56,
      padding: const EdgeInsets.symmetric(
        horizontal: KuralviSpacing.s4,
        vertical: KuralviSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: KuralviColors.tintMint,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusInput),
      ),
      child: const FittedBox(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Icon(Icons.person_rounded, color: KuralviColors.accent, size: 22),
            Icon(
              Icons.person_rounded,
              color: KuralviColors.primary,
              size: 28,
            ),
            Icon(Icons.person_rounded, color: KuralviColors.danger, size: 22),
          ],
        ),
      ),
    );
  }
}

String _firstName(String fullName) {
  final parts = fullName.trim().split(RegExp(r'\s+'));
  return parts.isEmpty || parts.first.isEmpty ? fullName : parts.first;
}

String _shortMemberName(String fullName) {
  final parts = fullName.trim().split(RegExp(r'\s+'));
  if (parts.length < 2) return fullName;
  final last = parts[1];
  return last.endsWith('.') ? '${parts[0]} $last' : '${parts[0]} $last.';
}

String _shortProductName(String product) {
  final parenIdx = product.indexOf('(');
  if (parenIdx <= 0) return product.trim();
  return product.substring(0, parenIdx).trim();
}

String _formatInr(int amount) {
  final sign = amount < 0 ? '-' : '';
  final s = amount.abs().toString();
  if (s.length <= 3) return '$sign₹$s';
  final tail = s.substring(s.length - 3);
  var head = s.substring(0, s.length - 3);
  final buf = <String>[];
  while (head.length > 2) {
    buf.insert(0, head.substring(head.length - 2));
    head = head.substring(0, head.length - 2);
  }
  if (head.isNotEmpty) buf.insert(0, head);
  return '$sign₹${buf.join(',')},$tail';
}

String _formatRelativeTime(
  DateTime occurredAt,
  DateTime now, {
  required bool isTa,
}) {
  final diff = now.difference(occurredAt);
  if (diff.inMinutes < 60) {
    final m = math.max(1, diff.inMinutes);
    return isTa ? '$mநி' : '${m}m ago';
  }
  if (diff.inHours < 24) {
    return isTa ? '${diff.inHours}ம' : '${diff.inHours}h ago';
  }
  return isTa ? '${diff.inDays}நா' : '${diff.inDays}d ago';
}
