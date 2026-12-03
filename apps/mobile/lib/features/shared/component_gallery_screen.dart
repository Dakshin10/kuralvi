import 'package:flutter/material.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// Debug-only gallery showing every `kuralvi_ui` component in all states.
class ComponentGalleryScreen extends StatelessWidget {
  const ComponentGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    void noop() {}

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.componentGalleryTitle),
        actions: [ReadAloudButton(onPressed: noop)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        children: [
          const _SectionHeader('MicButton (idle / listening / processing / error)'),
          Wrap(
            spacing: KuralviSpacing.s16,
            runSpacing: KuralviSpacing.s16,
            children: [
              MicButton(onPressed: noop),
              MicButton(onPressed: noop, state: MicButtonState.listening),
              MicButton(onPressed: noop, state: MicButtonState.processing),
              MicButton(onPressed: noop, state: MicButtonState.error),
            ],
          ),
          const _SectionHeader('ConfirmCard'),
          ConfirmCard(
            transcript: '500 பை ஆர்டர், 20 நாள், பைக்கு 100 ரூபாய்',
            fields: const [
              ConfirmField(
                label: 'பொருள் / Product',
                value: 'துணிப் பைகள்',
              ),
              ConfirmField(
                label: 'எண்ணிக்கை / Quantity',
                value: '500',
                source: FieldSource.ai,
                lowConfidence: true,
              ),
              ConfirmField(
                label: 'நாட்கள் / Days',
                value: '20',
                source: FieldSource.typed,
              ),
            ],
            onConfirm: noop,
            onEdit: noop,
            onCancel: noop,
          ),
          const _SectionHeader('ProgressCard'),
          ProgressCard(
            title: 'Cloth Bag Order',
            assignedUnits: 200,
            completedUnits: 120,
            dueLabel: 'Due 20 Dec',
            todayTargetLabel: "Today's target: 10 bags",
            onTap: noop,
          ),
          const SizedBox(height: KuralviSpacing.s12),
          const ProgressCard(
            title: 'Jute Bag Order',
            assignedUnits: 100,
            completedUnits: 20,
            dueLabel: 'Due 12 Dec',
            todayTargetLabel: 'Behind by 4 days',
            status: StatusChipKind.behind,
          ),
          const _SectionHeader('MoneyCard'),
          MoneyCard(
            title: 'Total Earned',
            amountText: '₹8,400',
            subtitle: 'Cloth Bag Order · 120 bags × ₹70',
            status: StatusChipKind.paidSimulated,
            showSimulatedBadge: true,
            onReadAloud: noop,
          ),
          const _SectionHeader('ProposalCard'),
          ProposalCard(
            kind: ProposalKind.reassignment,
            reason:
                'Jaya can finish ~35 of 50 remaining. '
                'Move 8 to Meena, 7 to Revathi.',
            impactLine: 'New finish: 19 Dec ✓',
            onApprove: noop,
            onEdit: noop,
            onNotNow: noop,
          ),
          const _SectionHeader('SyncStateIcon (4 states)'),
          const Wrap(
            spacing: KuralviSpacing.s16,
            runSpacing: KuralviSpacing.s8,
            children: [
              SyncStateIcon(state: SyncVisualState.savedLocally),
              SyncStateIcon(state: SyncVisualState.queued),
              SyncStateIcon(state: SyncVisualState.synced),
              SyncStateIcon(state: SyncVisualState.delivered),
            ],
          ),
          const _SectionHeader('StatusChip & SandboxBadge & RoadmapBanner'),
          const Wrap(
            spacing: KuralviSpacing.s8,
            runSpacing: KuralviSpacing.s8,
            children: [
              StatusChip(kind: StatusChipKind.onTrack),
              StatusChip(kind: StatusChipKind.behind),
              StatusChip(kind: StatusChipKind.paidSimulated),
              StatusChip(kind: StatusChipKind.waiting),
              SandboxBadge(),
            ],
          ),
          const SizedBox(height: KuralviSpacing.s12),
          const RoadmapBanner(
            subtitle: 'Coming soon — will connect to your SHG records (LokOS).',
          ),
          const _SectionHeader('QuorumChecklist'),
          const QuorumChecklist(
            items: [
              QuorumItem(
                label: 'Leader approval',
                actor: 'Kavitha',
                timeLabel: '10:05',
                completed: true,
              ),
              QuorumItem(
                label: 'Second approver',
                actor: 'Selvi',
                completed: false,
              ),
            ],
            primaryLabel: 'Release Payout (Simulated)',
            onPrimaryPressed: null,
            disabledReason: 'Waiting for Selvi (second approver).',
          ),
          const _SectionHeader('PinPad'),
          Center(
            child: PinPad(
              onCompleted: (_) {},
              onSpokenCount: (_) {},
            ),
          ),
          const SizedBox(height: KuralviSpacing.s32),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: KuralviSpacing.s24,
        bottom: KuralviSpacing.s12,
      ),
      child: Text(title, style: KuralviTypography.title),
    );
  }
}
