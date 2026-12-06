import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart' show Ok, OrderStatus, Role;
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/demo_config.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/repositories/role_scoped_repository.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_drawer.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

final class _MemberAssignment {
  const _MemberAssignment({
    required this.orderId,
    required this.shortProduct,
    required this.unit,
    required this.assignedUnits,
    required this.completedUnits,
    required this.daysLeft,
    required this.perDayTarget,
  });

  final String orderId;
  final String shortProduct;
  final String unit;
  final int assignedUnits;
  final int completedUnits;
  final int daysLeft;
  final int perDayTarget;

  int get remainingUnits => math.max(0, assignedUnits - completedUnits);

  double get progress =>
      assignedUnits <= 0 ? 0.0 : (completedUnits / assignedUnits).clamp(0, 1);
}

final class _MemberHomeViewData {
  const _MemberHomeViewData({
    required this.shg,
    required this.firstName,
    required this.assignments,
    required this.earnedInr,
    required this.unreadMessagesCount,
    required this.publishedLedgerId,
    this.approverOrderId,
  });

  final Shg shg;
  final String firstName;
  final List<_MemberAssignment> assignments;
  final int earnedInr;
  final int unreadMessagesCount;
  final String? publishedLedgerId;
  final String? approverOrderId;

  int get totalAssignedUnits =>
      assignments.fold<int>(0, (sum, a) => sum + a.assignedUnits);
}

/// Member Home ("M03") designed for low-literacy usability with large icons,
/// clear numbers, and speaker/long-press TTS affordances on every element.
class M03HomeScreen extends ConsumerStatefulWidget {
  const M03HomeScreen({super.key});

  @override
  ConsumerState<M03HomeScreen> createState() => _M03HomeScreenState();
}

class _M03HomeScreenState extends ConsumerState<M03HomeScreen> {
  final PageController _pageController = PageController();
  int _activePage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<_MemberHomeViewData> _loadSnapshot() async {
    final profile = ref.read(activeProfileProvider);
    final repo = ref.read(kuralviRepositoryProvider);
    final db = ref.read(appDbProvider);
    final now = ref.read(nowProvider)();
    final isTa = ref.read(localeProvider).languageCode == 'ta';

    final shg = await repo.getShg();
    final dbOrders = await db.getOrdersForGroup(profile.groupId);
    final today = DateTime.utc(now.year, now.month, now.day);
    final assignments = <_MemberAssignment>[];
    final activeOrderIds = <String>{};

    if (dbOrders.isNotEmpty) {
      final scopedRepo = ref.read(roleScopedRepoProvider);
      final viewer = ActiveViewer(
        profileId: profile.id,
        groupId: profile.groupId,
        role: profile.role == Role.leader ? Role.member : profile.role,
      );
      for (final o in dbOrders) {
        if (o.status != OrderStatus.allocated.name &&
            o.status != OrderStatus.inProgress.name) {
          continue;
        }
        final allocRes = await scopedRepo.getAllocationLines(
          viewer,
          o.id,
          targetMemberId: profile.id,
        );
        final progRes = await scopedRepo.getProgressEntries(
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
        final parsedDue = DateTime.tryParse(o.deadline);
        final due = parsedDue != null
            ? DateTime.utc(parsedDue.year, parsedDue.month, parsedDue.day)
            : today;
        final daysLeft = math.max(1, due.difference(today).inDays);
        final perDay = remaining == 0
            ? 0
            : (remaining + daysLeft - 1) ~/ daysLeft;
        final rawProduct = isTa ? o.productNameTa : o.productName;
        assignments.add(
          _MemberAssignment(
            orderId: o.id,
            shortProduct: rawProduct.split(' (').first.trim(),
            unit: 'bags',
            assignedUnits: assigned,
            completedUnits: done,
            daysLeft: daysLeft,
            perDayTarget: perDay,
          ),
        );
      }
    } else {
      final activeOrders = await repo.getOrders(
        status: KuralviOrderStatus.active,
      );

      for (final order in activeOrders) {
        final alloc = order.allocations
            .where((a) => a.memberId == profile.id && a.assigned > 0)
            .firstOrNull;
        if (alloc == null) continue;
        activeOrderIds.add(order.id);

        final remaining = math.max(0, alloc.assigned - alloc.completed);
        final due = DateTime.utc(
          order.deadline.year,
          order.deadline.month,
          order.deadline.day,
        );
        final daysLeft = math.max(1, due.difference(today).inDays);
        final perDay = remaining == 0
            ? 0
            : (remaining + daysLeft - 1) ~/ daysLeft;

        final rawProduct = isTa ? order.productTa : order.product;
        final shortProduct = rawProduct.split(' (').first.trim();

        assignments.add(
          _MemberAssignment(
            orderId: order.id,
            shortProduct: shortProduct,
            unit: order.unit,
            assignedUnits: alloc.assigned,
            completedUnits: alloc.completed,
            daysLeft: daysLeft,
            perDayTarget: perDay,
          ),
        );
      }
    }

    final payments = await repo.getPayments(memberId: profile.id);
    var earnedInr = payments
        .where(
          (p) =>
              p.status == PaymentStatus.paid &&
              activeOrderIds.contains(p.orderId),
        )
        .fold<int>(0, (sum, p) => sum + p.amount);
    if (earnedInr == 0 && activeOrderIds.isEmpty) {
      earnedInr = await repo.getMemberLifetimeEarnings(profile.id);
    }

    final messages = await repo.getMessages(profile.id);
    final unreadCount = messages.where((m) => !m.isRead).length;

    String? publishedLedgerId;
    String? approverOrderId;
    if (profile.role == Role.approver) {
      approverOrderId = dbOrders.firstOrNull?.id;
      final ledgers = await db.getLedgersForGroup(profile.groupId);
      for (final led in ledgers) {
        if (led.status == 'published') {
          publishedLedgerId = led.id;
          break;
        }
      }
    }

    return _MemberHomeViewData(
      shg: shg,
      firstName: _firstName(profile.name),
      assignments: assignments,
      earnedInr: earnedInr,
      unreadMessagesCount: unreadCount,
      publishedLedgerId: publishedLedgerId,
      approverOrderId: approverOrderId,
    );
  }

  void _maybeSpeakFirstOpenGreeting(_MemberHomeViewData data) {
    final profile = ref.read(activeProfileProvider);
    final now = ref.read(nowProvider)().toLocal();
    final todayKey = '${profile.id}:${now.year}-${now.month}-${now.day}';
    final spokenSet = ref.read(firstOpenGreetingSpokenProvider);
    if (spokenSet.contains(todayKey) || data.assignments.isEmpty) return;

    final first = data.assignments.first;
    final targetWords = verbaliseTamilNumber(first.perDayTarget);
    final doneWords = verbaliseTamilNumber(first.completedUnits);
    final text =
        '${data.firstName}, இன்று $targetWords பைகள் செய்ய வேண்டும். '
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
    final isTa = ref.watch(localeProvider).languageCode == 'ta';
    final online = ref.watch(onlineConnectivityProvider);
    final syncState = ref.watch(syncStateProvider);
    final insideShell = KuralviShellScope.of(context)?.isInsideShell ?? false;
    final navPadding = kuralviScreenPadding(context);
    final topInset = MediaQuery.paddingOf(context).top;
    ref.watch(dataRevisionProvider);

    return FutureBuilder<_MemberHomeViewData>(
      future: _loadSnapshot(),
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (data != null) {
          _maybeSpeakFirstOpenGreeting(data);
        }

        final firstName = data?.firstName ?? _firstName(profile.name);
        final shgName = data?.shg.name ?? profile.groupName;
        final assignments = data?.assignments ?? const <_MemberAssignment>[];
        final earnedInr = data?.earnedInr ?? 0;
        final unreadCount = data?.unreadMessagesCount ?? 0;
        final spokenSummary = _buildSpokenSummary(
          firstName: firstName,
          assignments: assignments,
          earnedInr: earnedInr,
          isTa: isTa,
        );

        final header = KuralviHeader(
          title: isTa ? 'குரல்வி' : 'Kuralvi',
          centerTitle: true,
          roundedBottom: true,
          extraBottomPadding: online ? 24 : 0,
          showDrawer: true,
          onMenuPressed: () => KuralviShellScope.openDrawer(context),
          showBell: true,
          hasUnreadNotifications: unreadCount > 0,
          onBellPressed: () => context.go('/m/messages'),
          readAloudSemanticLabel: l10n.readAloud,
          onReadAloud: () => unawaited(speakUiSummary(ref, spokenSummary)),
          onTitleLongPress: () => showKuralviDemoSheet(context, ref),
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
        );

        final greetingCard = GreetingCard(
          name: firstName,
          shgName: shgName,
          greetingOverride: isTa
              ? 'வணக்கம், $firstName! 👋'
              : 'Vanakkam, $firstName! 👋',
          subtitle: isTa ? 'உறுப்பினர் · $shgName' : 'Member · $shgName',
          illustration: const _MemberCraftIllustration(),
        );

        final showSavedChip = !online ||
            (syncState != SyncVisualState.synced &&
                syncState != SyncVisualState.delivered);

        return Scaffold(
          backgroundColor: KuralviColors.background,
          drawer: insideShell ? null : const KuralviDrawer(),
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
                  child: greetingCard,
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
                      child: greetingCard,
                    ),
                  ],
                ),
              if (showSavedChip)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    KuralviSpacing.screenPadding,
                    KuralviSpacing.s8,
                    KuralviSpacing.screenPadding,
                    0,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      key: const Key('m03_saved_on_phone_chip'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: KuralviSpacing.s12,
                        vertical: KuralviSpacing.s4,
                      ),
                      decoration: BoxDecoration(
                        color: KuralviColors.tintSand,
                        borderRadius: BorderRadius.circular(
                          KuralviSpacing.radiusPill,
                        ),
                        border: Border.all(color: KuralviColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.phone_android_rounded,
                            size: 14,
                            color: KuralviColors.primary,
                          ),
                          const SizedBox(width: KuralviSpacing.s4),
                          Flexible(
                            child: Text(
                              isTa
                                  ? 'போனில் சேமிக்கப்பட்டது'
                                  : 'Saved on phone',
                              style: KuralviTypography.caption.copyWith(
                                color: KuralviColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: KuralviSpacing.cardGap),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: KuralviSpacing.screenPadding,
                ),
                child: Text(
                  isTa ? 'இன்றைய வேலை' : 'My work today',
                  style: KuralviTypography.subtitle,
                ),
              ),
              const SizedBox(height: KuralviSpacing.s8),
              if (assignments.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KuralviSpacing.screenPadding,
                  ),
                  child: EmptyState(
                    icon: Icons.work_outline_rounded,
                    title: isTa ? 'இன்றைய வேலை' : 'My work today',
                    hint: isTa
                        ? 'இன்னும் வேலை இல்லை. தலைவி இங்கே அனுப்புவார்.'
                        : 'No work yet. Your leader will send it here.',
                  ),
                )
              else if (assignments.length == 1)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KuralviSpacing.screenPadding,
                  ),
                  child: _WorkTodayCard(
                    assignment: assignments.first,
                    isTa: isTa,
                    onSpeak: () => unawaited(
                      speakUiSummary(
                        ref,
                        _assignmentSpeech(assignments.first, isTa: isTa),
                      ),
                    ),
                    onReport: () => context.push(
                      '/m/work/${assignments.first.orderId}/report',
                    ),
                  ),
                )
              else ...[
                SizedBox(
                  height: 236,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: assignments.length,
                    onPageChanged: (index) {
                      setState(() => _activePage = index);
                    },
                    itemBuilder: (context, index) {
                      final assignment = assignments[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: KuralviSpacing.screenPadding,
                        ),
                        child: _WorkTodayCard(
                          assignment: assignment,
                          isTa: isTa,
                          onSpeak: () => unawaited(
                            speakUiSummary(
                              ref,
                              _assignmentSpeech(assignment, isTa: isTa),
                            ),
                          ),
                          onReport: () => context.push(
                            '/m/work/${assignment.orderId}/report',
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(assignments.length, (i) {
                    final selected = i == _activePage;
                    return Container(
                      width: selected ? 18 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: selected
                            ? KuralviColors.primary
                            : KuralviColors.border,
                        borderRadius: BorderRadius.circular(
                          KuralviSpacing.radiusPill,
                        ),
                      ),
                    );
                  }),
                ),
              ],
              if (profile.role == Role.approver &&
                  data?.publishedLedgerId != null) ...[
                const SizedBox(height: KuralviSpacing.cardGap),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KuralviSpacing.screenPadding,
                  ),
                  child: AlertCard(
                    key: const Key('m03_approver_card'),
                    leadingIcon: Icons.verified_outlined,
                    title: 'Approvals · ${l10n.quorumTitle}',
                    body: l10n.m03AgreePayoutCard,
                    onTap: () {
                      final targetId =
                          data?.approverOrderId ??
                          assignments.firstOrNull?.orderId ??
                          'ORD-0108';
                      context.push('/l/orders/$targetId/payout');
                    },
                  ),
                ),
              ],
              const SizedBox(height: KuralviSpacing.cardGap),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: KuralviSpacing.screenPadding,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _MemberBigTile(
                            key: const Key('m03_tile_work'),
                            icon: Icons.shopping_bag_rounded,
                            iconColor: KuralviColors.primary,
                            backgroundColor: KuralviColors.tintMint,
                            label: isTa ? 'என் வேலை' : 'My Work',
                            value:
                                '${data?.totalAssignedUnits ?? 0} '
                                '${assignments.firstOrNull?.unit ?? 'bags'}',
                            onTap: () => context.go('/m/work'),
                            onSpeak: () {
                              final total = data?.totalAssignedUnits ?? 0;
                              final unit =
                                  assignments.firstOrNull?.unit ?? 'bags';
                              unawaited(
                                speakUiSummary(
                                  ref,
                                  isTa
                                      ? 'என் வேலை. $total பைகள்.'
                                      : 'My Work. $total $unit.',
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: KuralviSpacing.s12),
                        Expanded(
                          child: _MemberBigTile(
                            key: const Key('m03_tile_report'),
                            icon: Icons.mic_rounded,
                            iconColor: KuralviColors.danger,
                            backgroundColor: KuralviColors.tintPeach,
                            label: isTa ? 'வேலை சொல்' : 'Report Progress',
                            value: isTa ? 'குரலில் பதிவு' : 'Tap to speak',
                            onTap: () {
                              if (assignments.isNotEmpty) {
                                context.push(
                                  '/m/work/${assignments.first.orderId}/report',
                                );
                              } else {
                                context.go('/m/work');
                              }
                            },
                            onSpeak: () => unawaited(
                              speakUiSummary(
                                ref,
                                isTa
                                    ? 'வேலை சொல். குரலில் பதிவு செய்ய தட்டவும்.'
                                    : 'Report Progress. Tap to speak.',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: KuralviSpacing.s12),
                    Row(
                      children: [
                        Expanded(
                          child: _MemberBigTile(
                            key: const Key('m03_tile_earnings'),
                            icon: Icons.currency_rupee_rounded,
                            iconColor: KuralviColors.primaryDark,
                            backgroundColor: KuralviColors.tintSand,
                            label: isTa ? 'என் வருமானம்' : 'My Earnings',
                            value: '₹${_formatInr(earnedInr)}',
                            onTap: () => context.go('/m/earnings'),
                            onSpeak: () => unawaited(
                              speakUiSummary(
                                ref,
                                isTa
                                    ? 'என் வருமானம். ₹${_formatInr(earnedInr)}.'
                                    : 'My Earnings. ₹${_formatInr(earnedInr)}.',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: KuralviSpacing.s12),
                        Expanded(
                          child: _MemberBigTile(
                            key: const Key('m03_tile_messages'),
                            icon: Icons.chat_bubble_rounded,
                            iconColor: KuralviColors.primaryDark,
                            backgroundColor: KuralviColors.tintLilac,
                            label: isTa ? 'செய்திகள்' : 'Messages',
                            value: isTa
                                ? '$unreadCount புதியது'
                                : '$unreadCount new',
                            showBadgeDot: unreadCount > 0,
                            onTap: () => context.go('/m/messages'),
                            onSpeak: () => unawaited(
                              speakUiSummary(
                                ref,
                                isTa
                                    ? 'செய்திகள். $unreadCount புதிய செய்திகள்.'
                                    : 'Messages. $unreadCount new.',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: KuralviSpacing.s16),
              const _VillageHillsStrip(),
            ],
          ),
        );
      },
    );
  }

  static String _firstName(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return fullName;
    return trimmed.split(RegExp(r'\s+')).first;
  }

  static String _formatInr(int amount) {
    final s = amount.toString();
    if (s.length <= 3) return s;
    final last3 = s.substring(s.length - 3);
    var rest = s.substring(0, s.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) groups.insert(0, rest);
    return '${groups.join(',')},$last3';
  }

  static String _assignmentSpeech(_MemberAssignment a, {required bool isTa}) {
    final pct = (a.progress * 100).round();
    if (isTa) {
      return '${a.shortProduct}. ${a.completedUnits} / ${a.assignedUnits} '
          '($pct%). இன்னும் ${a.daysLeft} நாள். '
          'தினமும் ${a.perDayTarget} செய்க.';
    }
    return '${a.shortProduct}. ${a.completedUnits} of ${a.assignedUnits} '
        '${a.unit}, $pct percent. ${a.daysLeft} days left, '
        'aim for ${a.perDayTarget} ${a.unit} a day.';
  }

  static String _buildSpokenSummary({
    required String firstName,
    required List<_MemberAssignment> assignments,
    required int earnedInr,
    required bool isTa,
  }) {
    final formattedEarned = _formatInr(earnedInr);
    if (assignments.isEmpty) {
      return isTa
          ? 'வணக்கம் $firstName. இன்னும் வேலை இல்லை. '
              '₹$formattedEarned சம்பாதித்துள்ளீர்கள்.'
          : 'Vanakkam $firstName. No work yet. You earned ₹$formattedEarned.';
    }
    final first = assignments.first;
    if (isTa) {
      return 'வணக்கம் $firstName. இன்னும் ${first.daysLeft} நாளில் '
          '${first.remainingUnits} பைகள் மீதம் உள்ளன. '
          '₹$formattedEarned சம்பாதித்துள்ளீர்கள்.';
    }
    return 'Vanakkam $firstName. You have ${first.remainingUnits} '
        '${first.unit} left in ${first.daysLeft} days. '
        'You earned ₹$formattedEarned.';
  }
}

class _WorkTodayCard extends StatelessWidget {
  const _WorkTodayCard({
    required this.assignment,
    required this.isTa,
    required this.onSpeak,
    required this.onReport,
  });

  final _MemberAssignment assignment;
  final bool isTa;
  final VoidCallback onSpeak;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final pct = (assignment.progress * 100).round();

    return GestureDetector(
      onLongPress: onSpeak,
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: KuralviColors.tintPeach,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: KuralviColors.danger,
                    size: 22,
                  ),
                ),
                const SizedBox(width: KuralviSpacing.s12),
                Expanded(
                  child: Text(
                    '${assignment.shortProduct} · ${assignment.orderId}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KuralviTypography.subtitle,
                  ),
                ),
                IconButton(
                  tooltip: isTa ? 'வாசிக்க' : 'Read aloud',
                  onPressed: onSpeak,
                  icon: const Icon(
                    Icons.volume_up_rounded,
                    color: KuralviColors.primary,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: KuralviSpacing.s12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    '${assignment.completedUnits} / '
                    '${assignment.assignedUnits} ${assignment.unit}',
                    style: KuralviTypography.display.copyWith(fontSize: 24),
                  ),
                ),
                Text(
                  '$pct%',
                  style: KuralviTypography.title.copyWith(
                    color: KuralviColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: KuralviSpacing.s8),
            KProgressBar(value: assignment.progress),
            const SizedBox(height: KuralviSpacing.s8),
            Text(
              isTa
                  ? '${assignment.daysLeft} நாள் மீதம் · தினமும் '
                      '${assignment.perDayTarget} ${assignment.unit} இலக்கு'
                  : '${assignment.daysLeft} days left · aim for '
                      '${assignment.perDayTarget} ${assignment.unit} a day',
              style: KuralviTypography.caption,
            ),
            const SizedBox(height: KuralviSpacing.s12),
            PrimaryButton(
              key: Key('m03_report_btn_${assignment.orderId}'),
              label: isTa ? 'இன்றைய வேலை பதிவு செய்' : "Report today's work",
              icon: Icons.mic_rounded,
              onPressed: onReport,
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberBigTile extends StatelessWidget {
  const _MemberBigTile({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.label,
    required this.value,
    required this.onTap,
    required this.onSpeak,
    this.showBadgeDot = false,
    super.key,
  });

  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final String label;
  final String value;
  final VoidCallback onTap;
  final VoidCallback onSpeak;
  final bool showBadgeDot;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label. $value',
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          onLongPress: onSpeak,
          child: Container(
            constraints: const BoxConstraints(minHeight: 120),
            padding: const EdgeInsets.all(KuralviSpacing.s12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: KuralviColors.border),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: onSpeak,
                    child: const Padding(
                      padding: EdgeInsets.all(2),
                      child: Icon(
                        Icons.volume_up_rounded,
                        size: 18,
                        color: KuralviColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Icon(icon, size: 32, color: iconColor),
                        if (showBadgeDot)
                          Positioned(
                            top: -2,
                            right: -4,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: KuralviColors.danger,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KuralviTypography.subtitle.copyWith(
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KuralviTypography.label.copyWith(
                            color: KuralviColors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MemberCraftIllustration extends StatelessWidget {
  const _MemberCraftIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 52,
      decoration: BoxDecoration(
        color: KuralviColors.tintMint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 6,
            left: 10,
            child: CircleAvatar(
              radius: 11,
              backgroundColor: KuralviColors.primaryLight,
              child: Icon(
                Icons.shopping_bag_rounded,
                size: 14,
                color: KuralviColors.primary,
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 10,
            child: CircleAvatar(
              radius: 12,
              backgroundColor: KuralviColors.tintPeach,
              child: Icon(
                Icons.mic_rounded,
                size: 14,
                color: KuralviColors.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VillageHillsStrip extends StatelessWidget {
  const _VillageHillsStrip();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        height: 76,
        width: double.infinity,
        child: CustomPaint(painter: _VillageHillsPainter()),
      ),
    );
  }
}

class _VillageHillsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final backHill = Paint()..color = KuralviColors.primaryLight;
    final frontHill = Paint()..color = KuralviColors.tintMint;
    final roofPaint = Paint()..color = KuralviColors.primary;

    final backPath = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.45)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.10,
        size.width * 0.55,
        size.height * 0.48,
      )
      ..quadraticBezierTo(
        size.width * 0.80,
        size.height * 0.72,
        size.width,
        size.height * 0.30,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(backPath, backHill);

    final frontPath = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.65)
      ..quadraticBezierTo(
        size.width * 0.32,
        size.height * 0.36,
        size.width * 0.68,
        size.height * 0.62,
      )
      ..quadraticBezierTo(
        size.width * 0.86,
        size.height * 0.75,
        size.width,
        size.height * 0.52,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(frontPath, frontHill);

    // Small decorative village roofs
    final hutX = size.width * 0.18;
    final hutY = size.height * 0.44;
    final roof = Path()
      ..moveTo(hutX - 10, hutY)
      ..lineTo(hutX, hutY - 9)
      ..lineTo(hutX + 10, hutY)
      ..close();
    canvas.drawPath(roof, roofPaint);

    final hut2X = size.width * 0.78;
    final hut2Y = size.height * 0.48;
    final roof2 = Path()
      ..moveTo(hut2X - 8, hut2Y)
      ..lineTo(hut2X, hut2Y - 7)
      ..lineTo(hut2X + 8, hut2Y)
      ..close();
    canvas.drawPath(roof2, roofPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
