import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/auth/offline_join_bundle.dart';
import 'package:kuralvi_mobile/core/voice/recorder/voice_recorder.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/data/seed/mullai_demo_seed.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

enum _MemberFilter { all, working, free, behind }

final class _MemberAssignment {
  const _MemberAssignment({
    required this.order,
    required this.allocation,
  });

  final Order order;
  final Allocation allocation;
}

final class _MembersViewData {
  const _MembersViewData({
    required this.isEmptyGroupFallback,
    required this.members,
    required this.assignmentsByMember,
    required this.behindByMember,
    required this.earningsByMember,
    required this.reportsByMember,
    required this.activeOrderIds,
  });

  final bool isEmptyGroupFallback;
  final List<Member> members;
  final Map<String, List<_MemberAssignment>> assignmentsByMember;
  final Map<String, OrderDelayAlert> behindByMember;
  final Map<String, int> earningsByMember;
  final Map<String, List<ProgressReport>> reportsByMember;
  final List<String> activeOrderIds;
}

String _maskUpiId(String upiId) {
  final trimmed = upiId.trim();
  if (trimmed.isEmpty) return '—';
  final atIdx = trimmed.indexOf('@');
  if (atIdx <= 2) return '***${atIdx >= 0 ? trimmed.substring(atIdx) : ''}';
  return '${trimmed.substring(0, 2)}***${trimmed.substring(atIdx)}';
}

String _shortProductLabel(String product) {
  final words = product
      .replaceAll(RegExp(r'\([^)]*\)'), '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.length <= 2) return words.join(' ');
  return '${words[0]} ${words[1]}';
}

String _formatRupeesIndian(int amount) {
  final digits = amount.abs().toString();
  if (digits.length <= 3) return '₹$digits';
  final lastThree = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  final groups = <String>[];
  while (rest.length > 2) {
    groups.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) groups.insert(0, rest);
  return '₹${groups.join(',')},$lastThree';
}

/// L10 — Group Members tab: header count, search, single-select filters,
/// 3-tile summary strip, member cards, profile bottom sheet, and add member.
class L10GroupListScreen extends ConsumerStatefulWidget {
  const L10GroupListScreen({super.key});

  @override
  ConsumerState<L10GroupListScreen> createState() => _L10GroupListScreenState();
}

class _L10GroupListScreenState extends ConsumerState<L10GroupListScreen> {
  final _searchCtrl = TextEditingController();
  _MemberFilter _filter = _MemberFilter.all;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<_MembersViewData> _load() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    if (profile.groupId != MullaiDemoSeed.shgId) {
      final dbMembers = await db.getMembersForGroup(profile.groupId);
      final workers = dbMembers
          .where((m) => m.id != profile.id && m.role != Role.operator.name)
          .toList();
      if (workers.isEmpty) {
        return const _MembersViewData(
          isEmptyGroupFallback: true,
          members: <Member>[],
          assignmentsByMember: <String, List<_MemberAssignment>>{},
          behindByMember: <String, OrderDelayAlert>{},
          earningsByMember: <String, int>{},
          reportsByMember: <String, List<ProgressReport>>{},
          activeOrderIds: <String>[],
        );
      }
    }

    final repo = ref.read(kuralviRepositoryProvider);
    final members = await repo.getMembers();
    final activeOrders = await repo.getOrders(
      status: KuralviOrderStatus.active,
    );
    final payments = await repo.getPayments();
    final reports = await repo.getProgressReports();

    final assignmentsByMember = <String, List<_MemberAssignment>>{};
    final behindByMember = <String, OrderDelayAlert>{};
    for (final order in activeOrders) {
      for (final alloc in order.allocations) {
        assignmentsByMember
            .putIfAbsent(alloc.memberId, () => <_MemberAssignment>[])
            .add(_MemberAssignment(order: order, allocation: alloc));
      }
      final alerts = await repo.delayAlerts(order.id);
      for (final alert in alerts) {
        final existing = behindByMember[alert.memberId];
        if (existing == null || alert.behindUnits > existing.behindUnits) {
          behindByMember[alert.memberId] = alert;
        }
      }
    }

    final earningsByMember = <String, int>{};
    for (final p in payments) {
      earningsByMember[p.memberId] =
          (earningsByMember[p.memberId] ?? 0) + p.amount;
    }

    final reportsByMember = <String, List<ProgressReport>>{};
    for (final r in reports) {
      reportsByMember.putIfAbsent(r.memberId, () => <ProgressReport>[]).add(r);
    }

    return _MembersViewData(
      isEmptyGroupFallback: false,
      members: members,
      assignmentsByMember: assignmentsByMember,
      behindByMember: behindByMember,
      earningsByMember: earningsByMember,
      reportsByMember: reportsByMember,
      activeOrderIds: [for (final o in activeOrders) o.id],
    );
  }

  Future<void> _openAddMemberSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: KuralviColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(KuralviSpacing.radiusHeaderBottom),
        ),
      ),
      builder: (_) => const _AddMemberSheet(),
    );
  }

  Future<void> _openProfileSheet(
    Member member,
    List<_MemberAssignment> assignments,
    int earnings,
    List<ProgressReport> reports,
    List<String> activeOrderIds,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: KuralviColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(KuralviSpacing.radiusHeaderBottom),
        ),
      ),
      builder: (_) => _MemberProfileSheet(
        member: member,
        assignments: assignments,
        earnings: earnings,
        reports: reports.take(3).toList(growable: false),
        defaultOrderId: activeOrderIds.isNotEmpty ? activeOrderIds.first : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    ref.watch(dataRevisionProvider);

    return FutureBuilder<_MembersViewData>(
      future: _load(),
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (data != null && data.isEmptyGroupFallback) {
          final qrBundle = OfflineJoinBundleParser.encodeDemoQrBundle(
            now: ref.read(nowProvider)(),
            groupId: profile.groupId,
            groupName: profile.groupName,
          );
          return KuralviPageScaffold(
            title: l10n.l10Title,
            spokenSummary: 'No members yet',
            isTabRoot: true,
            body: ListView(
              padding: kuralviScreenPadding(context),
              children: [
                const EmptyState(
                  icon: Icons.group_add_outlined,
                  title: 'No members yet',
                  hint: 'Share this offline QR bundle to add group members.',
                ),
                const SizedBox(height: KuralviSpacing.s12),
                SectionCard(
                  child: SelectableText(
                    qrBundle,
                    style: KuralviTypography.caption,
                  ),
                ),
              ],
            ),
          );
        }

        final allMembers = data?.members ?? const <Member>[];
        final assignmentsByMember =
            data?.assignmentsByMember ??
            const <String, List<_MemberAssignment>>{};
        final behindByMember =
            data?.behindByMember ?? const <String, OrderDelayAlert>{};

        final workingCount = allMembers
            .where((m) => (assignmentsByMember[m.id] ?? const []).isNotEmpty)
            .length;
        final freeCount = math.max(0, allMembers.length - workingCount);
        final behindCount = behindByMember.length;

        final rawQuery = _searchCtrl.text.trim();
        final query = rawQuery.toLowerCase();
        final filtered = allMembers.where((m) {
          final isWorking = (assignmentsByMember[m.id] ?? const []).isNotEmpty;
          final isBehind = behindByMember.containsKey(m.id);
          final passesFilter = switch (_filter) {
            _MemberFilter.all => true,
            _MemberFilter.working => isWorking,
            _MemberFilter.free => !isWorking,
            _MemberFilter.behind => isBehind,
          };
          if (!passesFilter) return false;
          if (query.isEmpty) return true;
          return m.name.toLowerCase().contains(query) ||
              m.skills.any((s) => s.toLowerCase().contains(query));
        }).toList(growable: false);

        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final compactSummary = textScale <= 1.35;

        return KuralviPageScaffold(
          title: 'Members',
          titleWidget: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Members',
                  style: KuralviTypography.title.copyWith(
                    color: KuralviColors.onPrimary,
                  ),
                ),
                const SizedBox(width: KuralviSpacing.s8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KuralviSpacing.s8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: KuralviColors.onPrimaryMuted,
                    borderRadius: BorderRadius.circular(
                      KuralviSpacing.radiusPill,
                    ),
                  ),
                  child: Text(
                    '${allMembers.length}',
                    style: KuralviTypography.label.copyWith(
                      color: KuralviColors.onPrimary,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          spokenSummary:
              '${allMembers.length} members. $workingCount working, '
              '$freeCount free, $behindCount behind.',
          isTabRoot: true,
          extraActions: [
            IconButton(
              key: const Key('l10_add_member_btn'),
              tooltip: 'Add member',
              onPressed: () => unawaited(_openAddMemberSheet()),
              constraints: const BoxConstraints(
                minWidth: KuralviSpacing.minTouchTarget,
                minHeight: KuralviSpacing.minTouchTarget,
              ),
              icon: const Icon(
                Icons.add_rounded,
                color: KuralviColors.onPrimary,
              ),
            ),
          ],
          body: ListView(
            padding: kuralviScreenPadding(context),
            children: [
              TextField(
                key: const Key('l10_search_field'),
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: KuralviColors.surface,
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: 'Search name or skill',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      KuralviSpacing.radiusInput,
                    ),
                    borderSide: const BorderSide(color: KuralviColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      KuralviSpacing.radiusInput,
                    ),
                    borderSide: const BorderSide(color: KuralviColors.border),
                  ),
                ),
              ),
              const SizedBox(height: KuralviSpacing.s12),

              // Single-select filter chips row
              Wrap(
                spacing: KuralviSpacing.s8,
                runSpacing: KuralviSpacing.s8,
                children: [
                  _FilterPill(
                    label: 'All',
                    selected: _filter == _MemberFilter.all,
                    onTap: () => setState(() => _filter = _MemberFilter.all),
                  ),
                  _FilterPill(
                    label: 'Working now',
                    selected: _filter == _MemberFilter.working,
                    onTap: () =>
                        setState(() => _filter = _MemberFilter.working),
                  ),
                  _FilterPill(
                    label: 'Free',
                    selected: _filter == _MemberFilter.free,
                    onTap: () => setState(() => _filter = _MemberFilter.free),
                  ),
                  _FilterPill(
                    label: 'Behind',
                    selected: _filter == _MemberFilter.behind,
                    onTap: () =>
                        setState(() => _filter = _MemberFilter.behind),
                  ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s12),

              // 3 mini StatTiles summary strip
              if (compactSummary)
                Row(
                  children: [
                    Expanded(
                      child: _MiniStatTile(
                        label: '$workingCount working',
                        tint: KuralviColors.tintMint,
                      ),
                    ),
                    const SizedBox(width: KuralviSpacing.s8),
                    Expanded(
                      child: _MiniStatTile(
                        label: '$freeCount free',
                        tint: KuralviColors.tintSky,
                      ),
                    ),
                    const SizedBox(width: KuralviSpacing.s8),
                    Expanded(
                      child: _MiniStatTile(
                        label: '$behindCount behind',
                        tint: KuralviColors.tintPeach,
                      ),
                    ),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _MiniStatTile(
                      label: '$workingCount working',
                      tint: KuralviColors.tintMint,
                    ),
                    const SizedBox(height: KuralviSpacing.s8),
                    _MiniStatTile(
                      label: '$freeCount free',
                      tint: KuralviColors.tintSky,
                    ),
                    const SizedBox(height: KuralviSpacing.s8),
                    _MiniStatTile(
                      label: '$behindCount behind',
                      tint: KuralviColors.tintPeach,
                    ),
                  ],
                ),
              const SizedBox(height: KuralviSpacing.s12),

              if (data != null && filtered.isEmpty)
                EmptyState(
                  icon: Icons.person_search_rounded,
                  title: rawQuery.isNotEmpty
                      ? 'No member named ‘$rawQuery’'
                      : 'No members match this filter',
                  hint: 'Try a different name, skill, or filter.',
                )
              else
                for (final member in filtered)
                  _MemberRowCard(
                    member: member,
                    assignments:
                        assignmentsByMember[member.id] ??
                        const <_MemberAssignment>[],
                    isBehind: behindByMember.containsKey(member.id),
                    onTap: () => unawaited(
                      _openProfileSheet(
                        member,
                        assignmentsByMember[member.id] ??
                            const <_MemberAssignment>[],
                        data?.earningsByMember[member.id] ?? 0,
                        data?.reportsByMember[member.id] ??
                            const <ProgressReport>[],
                        data?.activeOrderIds ?? const <String>[],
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

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? KuralviColors.primaryLight : KuralviColors.surface,
      borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(
            horizontal: KuralviSpacing.s16,
            vertical: KuralviSpacing.s8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(KuralviSpacing.radiusPill),
            border: Border.all(
              color: selected ? KuralviColors.primary : KuralviColors.border,
            ),
          ),
          child: Text(
            label,
            style: KuralviTypography.label.copyWith(
              color: selected
                  ? KuralviColors.primary
                  : KuralviColors.textSecondary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniStatTile extends StatelessWidget {
  const _MiniStatTile({required this.label, required this.tint});

  final String label;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: KuralviSpacing.s12,
        vertical: KuralviSpacing.s12,
      ),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        border: Border.all(color: KuralviColors.border),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: KuralviTypography.label.copyWith(
          color: KuralviColors.textPrimary,
          fontWeight: FontWeight.w700,
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _MemberRowCard extends StatelessWidget {
  const _MemberRowCard({
    required this.member,
    required this.assignments,
    required this.isBehind,
    required this.onTap,
  });

  final Member member;
  final List<_MemberAssignment> assignments;
  final bool isBehind;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isLeader = member.role == MemberRole.leader;
    final primary = assignments.isNotEmpty ? assignments.first : null;
    final primaryFrac = primary != null && primary.allocation.assigned > 0
        ? (primary.allocation.completed / primary.allocation.assigned).clamp(
            0.0,
            1.0,
          )
        : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: KuralviSpacing.s12),
      child: SectionCard(
        padding: EdgeInsets.zero,
        child: InkWell(
          key: Key('l10_member_${member.id}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
          child: Padding(
            padding: const EdgeInsets.all(KuralviSpacing.s16),
            child: Row(
              children: [
                MemberAvatar(name: member.name),
                const SizedBox(width: KuralviSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: KuralviSpacing.s4,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(member.name, style: KuralviTypography.subtitle),
                          if (isLeader)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: KuralviSpacing.s8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: KuralviColors.accentLight,
                                borderRadius: BorderRadius.circular(
                                  KuralviSpacing.radiusPill,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.workspace_premium_rounded,
                                    size: 13,
                                    color: KuralviColors.accent,
                                  ),
                                  const SizedBox(width: 2),
                                  Flexible(
                                    child: Text(
                                      'Leader',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: KuralviTypography.caption.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: KuralviSpacing.s4),
                      Wrap(
                        spacing: KuralviSpacing.s4,
                        runSpacing: KuralviSpacing.s4,
                        children: [
                          for (final skill in member.skills)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: KuralviSpacing.s8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: KuralviColors.background,
                                borderRadius: BorderRadius.circular(
                                  KuralviSpacing.radiusPill,
                                ),
                                border: Border.all(
                                  color: KuralviColors.border,
                                ),
                              ),
                              child: Text(
                                skill,
                                style: KuralviTypography.caption,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: KuralviSpacing.s8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (primary != null) ...[
                        Text(
                          '${primary.allocation.completed}/'
                          '${primary.allocation.assigned} '
                          '${_shortProductLabel(primary.order.product)}',
                          textAlign: TextAlign.end,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: KuralviTypography.caption.copyWith(
                            color: KuralviColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                        const SizedBox(height: KuralviSpacing.s4),
                        SizedBox(
                          width: 96,
                          child: KProgressBar(
                            value: primaryFrac,
                            isBehind: isBehind,
                          ),
                        ),
                      ] else
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: KuralviSpacing.s12,
                            vertical: KuralviSpacing.s4,
                          ),
                          decoration: BoxDecoration(
                            color: KuralviColors.tintMint,
                            borderRadius: BorderRadius.circular(
                              KuralviSpacing.radiusPill,
                            ),
                          ),
                          child: Text(
                            'Free',
                            style: KuralviTypography.caption.copyWith(
                              color: KuralviColors.success,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      if (isBehind) ...[
                        const SizedBox(height: KuralviSpacing.s4),
                        const StatusPill(
                          variant: StatusPillVariant.behind,
                          label: 'Behind',
                        ),
                      ],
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

class _MemberProfileSheet extends ConsumerStatefulWidget {
  const _MemberProfileSheet({
    required this.member,
    required this.assignments,
    required this.earnings,
    required this.reports,
    this.defaultOrderId,
  });

  final Member member;
  final List<_MemberAssignment> assignments;
  final int earnings;
  final List<ProgressReport> reports;
  final String? defaultOrderId;

  @override
  ConsumerState<_MemberProfileSheet> createState() =>
      _MemberProfileSheetState();
}

class _MemberProfileSheetState extends ConsumerState<_MemberProfileSheet> {
  bool _composingMessage = false;
  final _msgCtrl = TextEditingController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.member;
    return SafeArea(
      child: Padding(
        key: const Key('l10_profile_sheet'),
        padding: EdgeInsets.fromLTRB(
          KuralviSpacing.screenPadding,
          KuralviSpacing.s16,
          KuralviSpacing.screenPadding,
          MediaQuery.viewInsetsOf(context).bottom + KuralviSpacing.s24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  MemberAvatar(name: m.name, size: 64),
                  const SizedBox(width: KuralviSpacing.s16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.name, style: KuralviTypography.title),
                        const SizedBox(height: KuralviSpacing.s4),
                        Text(
                          'UPI: ${_maskUpiId(m.upiId)}',
                          style: KuralviTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    key: const Key('l10_profile_call_btn'),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Calling ${m.phone}')),
                      );
                    },
                    icon: const Icon(Icons.call_outlined, size: 18),
                    label: const Text('Call'),
                  ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s12),
              Text(m.phone, style: KuralviTypography.caption),
              const SizedBox(height: KuralviSpacing.s8),
              Wrap(
                spacing: KuralviSpacing.s8,
                runSpacing: KuralviSpacing.s4,
                children: [
                  for (final s in m.skills)
                    Chip(
                      label: Text(s, style: KuralviTypography.caption),
                      backgroundColor: KuralviColors.background,
                      side: const BorderSide(color: KuralviColors.border),
                    ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s12),
              Container(
                padding: const EdgeInsets.all(KuralviSpacing.s12),
                decoration: BoxDecoration(
                  color: KuralviColors.tintSand,
                  borderRadius: BorderRadius.circular(
                    KuralviSpacing.radiusCard,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Earnings this month',
                        style: KuralviTypography.label,
                      ),
                    ),
                    const SizedBox(width: KuralviSpacing.s8),
                    Text(
                      _formatRupeesIndian(widget.earnings),
                      style: KuralviTypography.subtitle.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: KuralviSpacing.s12),
              const Text(
                'Current assignments',
                style: KuralviTypography.subtitle,
              ),
              const SizedBox(height: KuralviSpacing.s4),
              if (widget.assignments.isEmpty)
                const Text(
                  'No active assignments',
                  style: KuralviTypography.caption,
                )
              else
                for (final a in widget.assignments)
                  Padding(
                    padding: const EdgeInsets.only(bottom: KuralviSpacing.s8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${a.order.product} · '
                          '${a.allocation.completed}/${a.allocation.assigned} '
                          '${a.order.unit}',
                          style: KuralviTypography.body,
                        ),
                        const SizedBox(height: 4),
                        KProgressBar(
                          value: a.allocation.assigned > 0
                              ? (a.allocation.completed / a.allocation.assigned)
                                    .clamp(0.0, 1.0)
                              : 0,
                        ),
                      ],
                    ),
                  ),
              const SizedBox(height: KuralviSpacing.s12),
              const Text(
                'Last 3 progress reports',
                style: KuralviTypography.subtitle,
              ),
              const SizedBox(height: KuralviSpacing.s4),
              if (widget.reports.isEmpty)
                const Text(
                  'No progress reports yet',
                  style: KuralviTypography.caption,
                )
              else
                for (final r in widget.reports)
                  Padding(
                    padding: const EdgeInsets.only(bottom: KuralviSpacing.s4),
                    child: Text(
                      '${r.reportedAt.day}/${r.reportedAt.month}: '
                      '${r.units} units — “${r.transcript}”',
                      style: KuralviTypography.caption,
                    ),
                  ),
              if (_composingMessage) ...[
                const SizedBox(height: KuralviSpacing.s12),
                TextField(
                  key: const Key('l10_msg_field'),
                  controller: _msgCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Message',
                    hintText: 'Write a message…',
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s8),
                PrimaryButton(
                  key: const Key('l10_msg_send_confirm'),
                  label: 'Send',
                  onPressed: () async {
                    final body = _msgCtrl.text.trim();
                    if (body.isEmpty) return;
                    await ref
                        .read(kuralviRepositoryProvider)
                        .sendDirectMessage(memberId: m.id, body: body);
                    ref.read(dataRevisionProvider.notifier).state += 1;
                    if (!context.mounted) return;
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Message sent to ${m.name}')),
                    );
                  },
                ),
              ],
              const SizedBox(height: KuralviSpacing.s16),
              PrimaryButton(
                key: const Key('l10_assign_work_btn'),
                label: 'Assign work',
                onPressed: () {
                  Navigator.of(context).pop();
                  final orderId = widget.assignments.isNotEmpty
                      ? widget.assignments.first.order.id
                      : widget.defaultOrderId;
                  if (orderId != null) {
                    context.push('/l/orders/$orderId?tab=allocation');
                  } else {
                    context.go('/l/orders');
                  }
                },
              ),
              const SizedBox(height: KuralviSpacing.s8),
              SecondaryButton(
                key: const Key('l10_send_msg_btn'),
                label: 'Send message',
                onPressed: () {
                  setState(() => _composingMessage = !_composingMessage);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddMemberSheet extends ConsumerStatefulWidget {
  const _AddMemberSheet();

  @override
  ConsumerState<_AddMemberSheet> createState() => _AddMemberSheetState();
}

class _AddMemberSheetState extends ConsumerState<_AddMemberSheet> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController(text: '+91 98422 ');
  final _skillsCtrl = TextEditingController(text: 'stitching');
  final _upiCtrl = TextEditingController();

  bool _listening = false;
  VoiceRecorder? _recorder;

  @override
  void dispose() {
    final rec = _recorder;
    _recorder = null;
    if (rec != null) {
      unawaited(rec.dispose());
    }
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _skillsCtrl.dispose();
    _upiCtrl.dispose();
    super.dispose();
  }

  Future<void> _listenVoiceAdd() async {
    if (_listening) {
      await _recorder?.stopByUser();
      return;
    }
    setState(() => _listening = true);
    final recorder = ref.read(voiceRecorderFactoryProvider)();
    _recorder = recorder;
    try {
      await recorder.startFromUserTap();
      final capture = await recorder.waitForStop();
      await recorder.dispose();
      _recorder = null;
      if (!mounted) return;
      final outcome = await ref
          .read(sttRouterProvider)
          .transcribeWithRetry(
            pcm16Mono16k: capture.pcm16Mono16k,
            cloudAiConsented: ref.read(appSettingsProvider).cloudAiConsented,
            isOnline: ref.read(onlineConnectivityProvider),
          );
      if (!mounted) return;
      final text = outcome.result.transcript.trim();
      if (text.isNotEmpty) {
        _nameCtrl.text = text
            .replaceAll('புது உறுப்பினர் சேர்க்கவும்', '')
            .trim();
      }
    } on Object catch (_) {
      await _recorder?.dispose();
      _recorder = null;
    } finally {
      if (mounted) {
        setState(() => _listening = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        key: const Key('l10_add_member_sheet'),
        padding: EdgeInsets.fromLTRB(
          KuralviSpacing.screenPadding,
          KuralviSpacing.s16,
          KuralviSpacing.screenPadding,
          MediaQuery.viewInsetsOf(context).bottom + KuralviSpacing.s24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Add member', style: KuralviTypography.title),
              const SizedBox(height: KuralviSpacing.s8),
              SecondaryButton(
                key: const Key('l10_voice_add_btn'),
                icon: _listening ? Icons.graphic_eq_rounded : Icons.mic_rounded,
                label: _listening
                    ? 'Listening…'
                    : 'புது உறுப்பினர் சேர்க்கவும்',
                onPressed: () => unawaited(_listenVoiceAdd()),
              ),
              const SizedBox(height: KuralviSpacing.s12),
              TextField(
                key: const Key('l10_add_name_field'),
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Member name'),
              ),
              const SizedBox(height: KuralviSpacing.s12),
              TextField(
                key: const Key('l10_add_phone_field'),
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
              const SizedBox(height: KuralviSpacing.s12),
              TextField(
                key: const Key('l10_add_skills_field'),
                controller: _skillsCtrl,
                decoration: const InputDecoration(
                  labelText: 'Skills (comma separated)',
                ),
              ),
              const SizedBox(height: KuralviSpacing.s12),
              TextField(
                key: const Key('l10_add_upi_field'),
                controller: _upiCtrl,
                decoration: const InputDecoration(labelText: 'UPI ID'),
              ),
              const SizedBox(height: KuralviSpacing.s16),
              PrimaryButton(
                key: const Key('l10_add_save_btn'),
                label: 'Add member',
                onPressed: () async {
                  final name = _nameCtrl.text.trim();
                  if (name.isEmpty) return;
                  final skills = _skillsCtrl.text
                      .split(',')
                      .map((s) => s.trim())
                      .where((s) => s.isNotEmpty)
                      .toList(growable: false);
                  final upi = _upiCtrl.text.trim().isEmpty
                      ? '${name.toLowerCase().replaceAll(' ', '.')}@mockupi'
                      : _upiCtrl.text.trim();
                  final member = Member(
                    id: '',
                    name: name,
                    initials: MemberAvatar.initialsFor(name),
                    role: MemberRole.member,
                    skills: skills.isEmpty ? const ['stitching'] : skills,
                    phone: _phoneCtrl.text.trim(),
                    upiId: upi,
                    avatarColorIndex: name.hashCode.abs() % 8,
                  );
                  await ref.read(kuralviRepositoryProvider).addMember(member);
                  ref.read(dataRevisionProvider.notifier).state += 1;
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
