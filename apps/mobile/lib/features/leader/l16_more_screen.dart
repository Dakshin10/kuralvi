import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// L16 — Leader / Operator More menu (`docs/13` L16, `docs/11` §§3, 5).
class L16MoreScreen extends ConsumerWidget {
  const L16MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    final isOperator = profile.role == Role.operator;

    final entries = <({IconData icon, String title, String route})>[
      if (!isOperator) ...[
        (icon: Icons.rule_rounded, title: l10n.l17Title, route: '/l/rules'),
        (
          icon: Icons.campaign_outlined,
          title: l10n.l15Title,
          route: '/l/announce',
        ),
        (
          icon: Icons.history_rounded,
          title: l10n.l18Title,
          route: '/l/activity',
        ),
      ],
      (
        icon: Icons.edit_note_rounded,
        title: l10n.l13Title,
        route: '/l/group/assist',
      ),
      (icon: Icons.sync_rounded, title: l10n.l14Title, route: '/l/sync'),
      (
        icon: Icons.settings_outlined,
        title: l10n.settingsTitle,
        route: '/settings',
      ),
      (icon: Icons.help_outline_rounded, title: l10n.helpTitle, route: '/help'),
      (
        icon: Icons.switch_account_outlined,
        title: l10n.switchProfile,
        route: '/m01',
      ),
      if (kDebugMode)
        (
          icon: Icons.science_outlined,
          title: 'Demo Simulation Menu (Debug)',
          route: '/debug/sim',
        ),
    ];

    return KuralviPageScaffold(
      title: 'L16 · ${l10n.l16Title}',
      spokenSummary: l10n.l16Title,
      isTabRoot: true,
      body: ListView.separated(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        itemCount: entries.length,
        separatorBuilder: (_, __) => const SizedBox(height: KuralviSpacing.s8),
        itemBuilder: (ctx, i) {
          final item = entries[i];
          return Card(
            child: ListTile(
              minTileHeight: KuralviSpacing.minTouchLeaderWeb,
              leading: Icon(item.icon, color: KuralviColors.primary700),
              title: Text(item.title, style: KuralviTypography.body),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(item.route),
            ),
          );
        },
      ),
    );
  }
}
