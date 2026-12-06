import 'package:flutter/material.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

/// Visual gallery showing every shared Kuralvi widget with sample data (`/gallery`).
class ComponentGalleryScreen extends StatefulWidget {
  const ComponentGalleryScreen({super.key});

  @override
  State<ComponentGalleryScreen> createState() => _ComponentGalleryScreenState();
}

class _ComponentGalleryScreenState extends State<ComponentGalleryScreen> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    void noop() {}

    return Scaffold(
      appBar: KuralviHeader(
        title: l10n.componentGalleryTitle,
        showBack: true,
        onReadAloud: noop,
      ),
      body: ListView(
        padding: const EdgeInsets.all(KuralviSpacing.screenPadding),
        children: [
          const _SectionHeader('KuralviHeader (Home Rounded + Bell + Speaker)'),
          ClipRRect(
            borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
            child: KuralviHeader(
              title: 'Mullai SHG',
              showDrawer: true,
              showBell: true,
              hasUnreadNotifications: true,
              roundedBottom: true,
              onMenuPressed: noop,
              onBellPressed: noop,
              onReadAloud: noop,
            ),
          ),
          const _SectionHeader('OfflineBanner'),
          const OfflineBanner(),
          const _SectionHeader('GreetingCard'),
          GreetingCard(
            name: 'Meena',
            shgName: 'Mullai SHG',
            village: 'Thondamuthur',
            illustration: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: KuralviColors.tintMint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.eco_rounded,
                color: KuralviColors.primary,
              ),
            ),
          ),
          const _SectionHeader('StatTile (Tints, Delta, Progress, Money Owed)'),
          Row(
            children: const [
              Expanded(
                child: StatTile(
                  label: 'Active Orders',
                  value: '3',
                  backgroundColor: KuralviColors.tintMint,
                  deltaText: '+1 today',
                ),
              ),
              SizedBox(width: KuralviSpacing.cardGap),
              Expanded(
                child: StatTile(
                  label: 'Group Progress',
                  value: '68%',
                  backgroundColor: KuralviColors.tintSky,
                  progress: 0.68,
                ),
              ),
            ],
          ),
          const SizedBox(height: KuralviSpacing.cardGap),
          Row(
            children: const [
              Expanded(
                child: StatTile(
                  label: 'Pending Payouts (> 0)',
                  value: '₹4,200',
                  backgroundColor: KuralviColors.tintPeach,
                  isMoneyOwed: true,
                  numericValue: 420000,
                ),
              ),
              SizedBox(width: KuralviSpacing.cardGap),
              Expanded(
                child: StatTile(
                  label: 'Pending Payouts (Zero)',
                  value: '₹0',
                  backgroundColor: KuralviColors.tintSand,
                  isMoneyOwed: true,
                  numericValue: 0,
                ),
              ),
            ],
          ),
          const SizedBox(height: KuralviSpacing.cardGap),
          const StatTile(
            label: 'Active Members',
            value: '15 (1 behind)',
            backgroundColor: KuralviColors.tintLilac,
            progress: 0.45,
            isBehind: true,
          ),
          const _SectionHeader('SectionCard & MemberAvatar (8 Hash Colors)'),
          SectionCard(
            title: 'SHG Members',
            actionLabel: 'See all',
            onActionTap: noop,
            child: const Wrap(
              spacing: KuralviSpacing.s8,
              runSpacing: KuralviSpacing.s8,
              children: [
                MemberAvatar(name: 'Meena'),
                MemberAvatar(name: 'Kavitha Devi'),
                MemberAvatar(name: 'Revathi'),
                MemberAvatar(name: 'Jaya Lakshmi'),
                MemberAvatar(name: 'Selvi'),
                MemberAvatar(name: 'Anitha'),
                MemberAvatar(name: 'Bala'),
                MemberAvatar(name: 'Lakshmi'),
              ],
            ),
          ),
          const _SectionHeader('MemberProgressRow & KProgressBar'),
          SectionCard(
            child: Column(
              children: const [
                MemberProgressRow(
                  name: 'Meena',
                  done: 36,
                  assigned: 40,
                  subtitle: 'Cloth Bags · On track',
                  trailing: StatusPill(variant: StatusPillVariant.done),
                ),
                Divider(),
                MemberProgressRow(
                  name: 'Jaya',
                  done: 14,
                  assigned: 40,
                  isBehind: true,
                  subtitle: 'Cloth Bags · Behind by 3 days',
                  trailing: StatusPill(variant: StatusPillVariant.behind),
                ),
              ],
            ),
          ),
          const SizedBox(height: KuralviSpacing.cardGap),
          const SectionCard(
            title: 'KProgressBar (Normal vs Behind)',
            child: Column(
              children: [
                KProgressBar(value: 0.72),
                SizedBox(height: KuralviSpacing.s12),
                KProgressBar(value: 0.35, isBehind: true),
              ],
            ),
          ),
          const _SectionHeader('StatusPill (All 5 Variants)'),
          Wrap(
            spacing: KuralviSpacing.s8,
            runSpacing: KuralviSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const StatusPill(variant: StatusPillVariant.paid),
              StatusPill(variant: StatusPillVariant.payNow, onTap: noop),
              const StatusPill(variant: StatusPillVariant.pending),
              const StatusPill(variant: StatusPillVariant.behind),
              const StatusPill(variant: StatusPillVariant.done),
            ],
          ),
          const _SectionHeader('AlertCard'),
          AlertCard(
            title: 'Jaya is 3 days behind',
            body: 'Move 12 bags from Jaya to Meena and Revathi to finish on time.',
            actionLabel: 'Review Plan',
            onAction: noop,
          ),
          const _SectionHeader('PrimaryButton & SecondaryButton'),
          PrimaryButton(
            label: 'Confirm & Save',
            icon: Icons.check_rounded,
            onPressed: noop,
          ),
          const SizedBox(height: KuralviSpacing.cardGap),
          SecondaryButton(
            label: 'Edit Details',
            icon: Icons.edit_outlined,
            onPressed: noop,
          ),
          const _SectionHeader('SegmentedTabs'),
          SegmentedTabs<int>(
            selected: _selectedTab,
            onChanged: (v) => setState(() => _selectedTab = v),
            items: const [
              SegmentedTabItem(value: 0, label: 'Active'),
              SegmentedTabItem(value: 1, label: 'Completed'),
              SegmentedTabItem(value: 2, label: 'Drafts'),
            ],
          ),
          const _SectionHeader('VoiceOrb, WaveformBar & TranscriptBubble'),
          Wrap(
            spacing: KuralviSpacing.s16,
            runSpacing: KuralviSpacing.s16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              VoiceOrb(onPressed: noop, state: VoiceOrbState.idle),
              VoiceOrb(onPressed: noop, state: VoiceOrbState.listening),
              VoiceOrb(onPressed: noop, state: VoiceOrbState.processing),
              VoiceOrb(
                onPressed: noop,
                size: KuralviSpacing.micFabSize,
                showLabel: false,
              ),
            ],
          ),
          const SizedBox(height: KuralviSpacing.s12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              WaveformBar(isListening: false),
              WaveformBar(isListening: true, audioLevel: 0.7),
            ],
          ),
          const SizedBox(height: KuralviSpacing.s12),
          const TranscriptBubble(
            text: 'இன்று 30 பைகள் முடித்தேன் · Finished 30 bags today',
          ),
          const _SectionHeader('EmptyState'),
          EmptyState(
            icon: Icons.inbox_outlined,
            title: 'No orders yet',
            hint: 'Tap the mic button below to speak your first group order.',
            actionLabel: 'Speak Order',
            actionIcon: Icons.mic_rounded,
            onAction: noop,
          ),
          const _SectionHeader('Domain Cards (Progress, Money, Confirm, Proposal, Quorum, PinPad)'),
          ProgressCard(
            title: 'Cloth Bag Order',
            assignedUnits: 200,
            completedUnits: 120,
            dueLabel: 'Due 20 Dec',
            todayTargetLabel: "Today's target: 10 bags",
            onTap: noop,
          ),
          const SizedBox(height: KuralviSpacing.cardGap),
          MoneyCard(
            title: 'Total Earned',
            amountText: '₹8,400',
            subtitle: 'Cloth Bag Order · 120 bags × ₹70',
            status: StatusChipKind.paidSimulated,
            showSimulatedBadge: true,
            onReadAloud: noop,
          ),
          const SizedBox(height: KuralviSpacing.cardGap),
          ConfirmCard(
            transcript: '500 பை ஆர்டர், 20 நாள், பைக்கு 100 ரூபாய்',
            fields: const [
              ConfirmField(label: 'பொருள் / Product', value: 'துணிப் பைகள்'),
              ConfirmField(
                label: 'எண்ணிக்கை / Quantity',
                value: '500',
                source: FieldSource.ai,
                lowConfidence: true,
              ),
            ],
            onConfirm: noop,
            onEdit: noop,
            onCancel: noop,
          ),
          const SizedBox(height: KuralviSpacing.cardGap),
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
          const SizedBox(height: KuralviSpacing.cardGap),
          const Wrap(
            spacing: KuralviSpacing.s12,
            runSpacing: KuralviSpacing.s8,
            children: [
              SyncStateIcon(state: SyncVisualState.savedLocally),
              SyncStateIcon(state: SyncVisualState.queued),
              SyncStateIcon(state: SyncVisualState.synced),
              SyncStateIcon(state: SyncVisualState.delivered),
              SandboxBadge(),
            ],
          ),
          const SizedBox(height: KuralviSpacing.cardGap),
          const RoadmapBanner(
            subtitle: 'Coming soon — will connect to your SHG records (LokOS).',
          ),
          const SizedBox(height: KuralviSpacing.cardGap),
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
          const SizedBox(height: KuralviSpacing.cardGap),
          Center(
            child: PinPad(onCompleted: (_) {}, onSpokenCount: (_) {}),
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
      child: Text(title, style: KuralviTypography.subtitle),
    );
  }
}
