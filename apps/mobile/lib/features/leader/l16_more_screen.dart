import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/demo_config.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

/// Leader / Operator More menu.
class L16MoreScreen extends ConsumerWidget {
  const L16MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    final demoMode = ref.watch(demoModeProvider);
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
      if (demoMode) ...[
        (
          icon: Icons.switch_account_outlined,
          title: l10n.switchProfile,
          route: '/m01',
        ),
        (
          icon: Icons.widgets_outlined,
          title: l10n.componentGalleryTitle,
          route: '/gallery',
        ),
        (
          icon: Icons.science_outlined,
          title: 'Demo Simulation Menu',
          route: '/debug/sim',
        ),
      ],
    ];

    return KuralviPageScaffold(
      title: l10n.l16Title,
      spokenSummary: l10n.l16Title,
      body: ListView.separated(
        padding: kuralviScreenPadding(context),
        itemCount: entries.length,
        separatorBuilder: (_, __) => const SizedBox(height: KuralviSpacing.s12),
        itemBuilder: (ctx, i) {
          final item = entries[i];
          return SectionCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              minTileHeight: KuralviSpacing.minTouchLeaderWeb,
              leading: Icon(item.icon, color: KuralviColors.primary),
              title: Text(item.title, style: KuralviTypography.body),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: KuralviColors.textSecondary,
              ),
              onTap: () => context.push(item.route),
            ),
          );
        },
      ),
    );
  }
}
