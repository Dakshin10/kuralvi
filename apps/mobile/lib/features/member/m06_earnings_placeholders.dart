import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// M06–M09 Phase 8 Money Screen Placeholders (`docs/12` M06–M09, Phase 7 #3).
/// Uses [RoadmapBanner] styling until Phase 8 wires full deterministic ledgers,
/// line explanations, disputes, and two-approver quorum releases.
class M06EarningsPlaceholderScreen extends ConsumerWidget {
  const M06EarningsPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    return KuralviPageScaffold(
      title: 'M06 · ${l10n.m03TileEarnings}',
      isTabRoot: true,
      spokenSummary: '${l10n.m03TileEarnings}. ${l10n.roadmapBanner}',
      body: ListView(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        children: [
          RoadmapBanner(
            title: 'M06 · ${l10n.m03TileEarnings} (Phase 8)',
            subtitle: '${profile.name}: ${l10n.simulatedDisclosure}',
          ),
        ],
      ),
    );
  }
}

class M07WhyPlaceholderScreen extends ConsumerWidget {
  const M07WhyPlaceholderScreen({required this.lineId, super.key});

  final String? lineId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    return KuralviPageScaffold(
      title: 'M07 · ${l10n.whyQuestion}',
      spokenSummary: l10n.roadmapBanner,
      body: Padding(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        child: RoadmapBanner(
          title: 'M07 · Line explanation ($lineId)',
          subtitle: l10n.roadmapBanner,
        ),
      ),
    );
  }
}

class M08DisputePlaceholderScreen extends ConsumerWidget {
  const M08DisputePlaceholderScreen({required this.lineId, super.key});

  final String? lineId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    return KuralviPageScaffold(
      title: 'M08 · Raise a problem',
      spokenSummary: l10n.roadmapBanner,
      body: Padding(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        child: RoadmapBanner(
          title: 'M08 · Dispute ($lineId)',
          subtitle: l10n.roadmapBanner,
        ),
      ),
    );
  }
}

class M09AgreePlaceholderScreen extends ConsumerWidget {
  const M09AgreePlaceholderScreen({required this.ledgerId, super.key});

  final String? ledgerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    return KuralviPageScaffold(
      title: 'M09 · ${l10n.m03AgreePayoutCard}',
      spokenSummary: l10n.roadmapBanner,
      body: Padding(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        child: RoadmapBanner(
          title: 'M09 · Payout agreement ($ledgerId)',
          subtitle: l10n.roadmapBanner,
        ),
      ),
    );
  }
}

/// L09 Phase 8 placeholder supporting Second Approver read-only
/// "Approve / Reject" preview (`docs/11` §4, `docs/13` L09).
class L09PayoutPlaceholderScreen extends ConsumerWidget {
  const L09PayoutPlaceholderScreen({required this.orderId, super.key});

  final String? orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    final role = ref.watch(activeProfileProvider).role;
    final isApprover = role == Role.approver;
    return KuralviPageScaffold(
      title: 'L09 · ${l10n.quorumTitle} ($orderId)',
      spokenSummary: isApprover
          ? 'Approver mode: Approve or Reject with reason'
          : l10n.roadmapBanner,
      body: ListView(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        children: [
          if (isApprover) ...[
            const Card(
              color: KuralviColors.primary50,
              child: Padding(
                padding: EdgeInsets.all(KuralviSpacing.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Approver Mode (Second Approver)',
                      style: KuralviTypography.title,
                    ),
                    SizedBox(height: KuralviSpacing.s8),
                    Text(
                      'Approve / Reject with reason only — editing disabled '
                      '(Phase 8 full quorum release).',
                      style: KuralviTypography.body,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: KuralviSpacing.s12),
          ],
          RoadmapBanner(
            title: 'L09 · Payout Approval ($orderId)',
            subtitle: l10n.roadmapBanner,
          ),
        ],
      ),
    );
  }
}
