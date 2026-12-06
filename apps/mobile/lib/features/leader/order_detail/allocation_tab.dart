import 'package:flutter/material.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/features/leader/order_detail/allocation_math.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

enum AllocationMode { auto, manual }

String _capitalise(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

/// Allocation tab body: mode toggle, totals card, member rows, capacity card.
///
/// Stateless: the parent owns the working allocation and applies edits.
// Note (voice): accept "Meena-க்கு 20 அதிகம்" style edits. The existing parser
// (`parseCodeMixedSlots`) extracts quantity/days/price only, not per-member
// deltas, so the centre mic is not wired on this screen yet.
class AllocationTab extends StatelessWidget {
  const AllocationTab({
    required this.order,
    required this.lines,
    required this.members,
    required this.mode,
    required this.daysLeft,
    required this.editRevision,
    required this.onModeChanged,
    required this.onStep,
    required this.onSetUnits,
    required this.onAddMember,
    required this.onSuggest,
    super.key,
  });

  final Order order;
  final List<Allocation> lines;
  final List<Member> members;
  final AllocationMode mode;
  final int daysLeft;

  /// Bumped when units change outside the text field so fields refresh.
  final int editRevision;
  final ValueChanged<AllocationMode> onModeChanged;
  final void Function(String memberId, int delta) onStep;
  final void Function(String memberId, int units) onSetUnits;
  final VoidCallback onAddMember;
  final VoidCallback onSuggest;

  Member? _member(String id) {
    for (final m in members) {
      if (m.id == id) return m;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final summary = summarizeAllocation(lines, order.quantity);
    final manual = mode == AllocationMode.manual;
    final unit = order.unit;

    final (captionText, captionColor) = switch (summary.fit) {
      AllocationFit.exact => (
        '${summary.total} / ${order.quantity} $unit assigned ✓',
        KuralviColors.success,
      ),
      AllocationFit.short => (
        '${summary.total} / ${order.quantity} $unit assigned · '
            '${summary.difference} $unit not assigned',
        KuralviColors.warning500,
      ),
      AllocationFit.over => (
        '${summary.total} / ${order.quantity} $unit assigned · '
            '${summary.difference} $unit over',
        KuralviColors.danger,
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedTabs<AllocationMode>(
          selected: mode,
          onChanged: onModeChanged,
          items: const [
            SegmentedTabItem(
              value: AllocationMode.auto,
              label: 'Auto suggestion',
            ),
            SegmentedTabItem(value: AllocationMode.manual, label: 'Manual'),
          ],
        ),
        const SizedBox(height: KuralviSpacing.s12),
        SectionCard(
          key: const Key('od_alloc_card'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Work allocation '
                '(${summary.memberCount} of ${members.length} members)',
                key: const Key('od_alloc_title'),
                style: KuralviTypography.subtitle,
              ),
              const SizedBox(height: KuralviSpacing.s12),
              KProgressBar(
                value: summary.fraction,
                isBehind: summary.fit != AllocationFit.exact,
              ),
              const SizedBox(height: KuralviSpacing.s8),
              Text(
                captionText,
                key: const Key('od_alloc_caption'),
                style: KuralviTypography.caption.copyWith(
                  color: captionColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: KuralviSpacing.s12),
        if (lines.isEmpty)
          EmptyState(
            icon: Icons.groups_outlined,
            title: 'No work assigned yet',
            hint: 'Let the assistant suggest a fair split across members.',
            actionLabel: 'Suggest allocation',
            onAction: onSuggest,
          )
        else
          for (final line in lines) ...[
            _MemberRow(
              key: Key('od_row_${line.memberId}'),
              line: line,
              member: _member(line.memberId),
              unit: unit,
              manual: manual,
              editRevision: editRevision,
              onStep: onStep,
              onSetUnits: onSetUnits,
            ),
            const SizedBox(height: KuralviSpacing.s8),
          ],
        if (manual)
          SecondaryButton(
            key: const Key('od_add_member_btn'),
            icon: Icons.add_rounded,
            label: '+ Add member',
            onPressed: onAddMember,
          )
        else if (lines.isNotEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: KuralviSpacing.s4),
            child: Text(
              'Based on skill and past speed',
              key: Key('od_auto_caption'),
              style: KuralviTypography.caption,
            ),
          ),
        if (summary.fit == AllocationFit.exact && summary.memberCount > 0) ...[
          const SizedBox(height: KuralviSpacing.s12),
          Container(
            key: const Key('od_capacity_card'),
            padding: const EdgeInsets.all(KuralviSpacing.s12),
            decoration: BoxDecoration(
              color: KuralviColors.tintMint,
              borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
              border: Border.all(color: KuralviColors.border),
            ),
            child: Text(
              '✓ Matches group capacity '
              '(${summary.memberCount} members, $daysLeft days)',
              style: KuralviTypography.body.copyWith(
                color: KuralviColors.success,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.line,
    required this.member,
    required this.unit,
    required this.manual,
    required this.editRevision,
    required this.onStep,
    required this.onSetUnits,
    super.key,
  });

  final Allocation line;
  final Member? member;
  final String unit;
  final bool manual;
  final int editRevision;
  final void Function(String memberId, int delta) onStep;
  final void Function(String memberId, int units) onSetUnits;

  @override
  Widget build(BuildContext context) {
    final id = line.memberId;
    final name = member?.name ?? id;
    final skill = (member?.skills.isNotEmpty ?? false)
        ? _capitalise(member!.skills.first)
        : '';

    return SectionCard(
      padding: const EdgeInsets.symmetric(
        horizontal: KuralviSpacing.s12,
        vertical: KuralviSpacing.s8,
      ),
      child: Row(
        children: [
          MemberAvatar(name: name, size: 40),
          const SizedBox(width: KuralviSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: KuralviTypography.body),
                if (skill.isNotEmpty)
                  Text(skill, style: KuralviTypography.caption),
              ],
            ),
          ),
          if (manual) ...[
            IconButton(
              key: Key('od_minus_$id'),
              tooltip: 'Remove $allocationStep for $name',
              constraints: const BoxConstraints(
                minWidth: KuralviSpacing.minTouchTarget,
                minHeight: KuralviSpacing.minTouchTarget,
              ),
              onPressed: () => onStep(id, -allocationStep),
              icon: const Icon(Icons.remove_circle_outline_rounded),
            ),
            SizedBox(
              width: 56,
              child: TextFormField(
                key: ValueKey<String>('od_units_${id}_$editRevision'),
                initialValue: '${line.assigned}',
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(isDense: true),
                onChanged: (v) {
                  final parsed = int.tryParse(v.trim());
                  if (parsed != null && parsed >= 0) onSetUnits(id, parsed);
                },
              ),
            ),
            IconButton(
              key: Key('od_plus_$id'),
              tooltip: 'Add $allocationStep for $name',
              constraints: const BoxConstraints(
                minWidth: KuralviSpacing.minTouchTarget,
                minHeight: KuralviSpacing.minTouchTarget,
              ),
              onPressed: () => onStep(id, allocationStep),
              icon: const Icon(Icons.add_circle_outline_rounded),
            ),
          ] else
            Text(
              '${line.assigned} $unit',
              key: Key('od_units_$id'),
              style: KuralviTypography.subtitle,
            ),
        ],
      ),
    );
  }
}
