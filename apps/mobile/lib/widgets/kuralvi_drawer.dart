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

/// App navigation drawer opened from the hamburger icon in [KuralviHeader].
/// Holds secondary "More" destinations and, when [demoModeProvider] is true,
/// the Demo/Gallery/Profile-switch tools via long-press on the header or list.
class KuralviDrawer extends ConsumerWidget {
  const KuralviDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    final demoMode = ref.watch(demoModeProvider);
    final isLeader = profile.role == Role.leader;
    final isOperator = profile.role == Role.operator;

    void navigateTo(String route) {
      Navigator.of(context).pop();
      context.push(route);
    }

    return Drawer(
      child: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            GestureDetector(
              onLongPress: () {
                if (!demoMode) return;
                Navigator.of(context).pop();
                showKuralviDemoSheet(context, ref);
              },
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  KuralviSpacing.s20,
                  MediaQuery.paddingOf(context).top + KuralviSpacing.s20,
                  KuralviSpacing.s20,
                  KuralviSpacing.s20,
                ),
                decoration: const BoxDecoration(
                  gradient: KuralviColors.headerGradient,
                ),
                child: Row(
                  children: [
                    MemberAvatar(name: profile.name, size: 52),
                    const SizedBox(width: KuralviSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.appTitle,
                            style: KuralviTypography.caption.copyWith(
                              color: KuralviColors.primaryLight,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            profile.name,
                            style: KuralviTypography.title.copyWith(
                              color: KuralviColors.onPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${profile.role.name} · ${profile.groupName}',
                            style: KuralviTypography.caption.copyWith(
                              color: KuralviColors.primaryLight,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: KuralviSpacing.s8),
            if (isLeader) ...[
              _DrawerTile(
                icon: Icons.rule_rounded,
                title: l10n.l17Title,
                onTap: () => navigateTo('/l/rules'),
              ),
              _DrawerTile(
                icon: Icons.campaign_outlined,
                title: l10n.l15Title,
                onTap: () => navigateTo('/l/announce'),
              ),
              _DrawerTile(
                icon: Icons.history_rounded,
                title: l10n.l18Title,
                onTap: () => navigateTo('/l/activity'),
              ),
              _DrawerTile(
                icon: Icons.edit_note_rounded,
                title: l10n.l13Title,
                onTap: () => navigateTo('/l/group/assist'),
              ),
              _DrawerTile(
                icon: Icons.sync_rounded,
                title: l10n.l14Title,
                onTap: () => navigateTo('/l/sync'),
              ),
            ] else if (isOperator) ...[
              _DrawerTile(
                icon: Icons.edit_note_rounded,
                title: l10n.l13Title,
                onTap: () => navigateTo('/l/group/assist'),
              ),
              _DrawerTile(
                icon: Icons.sync_rounded,
                title: l10n.l14Title,
                onTap: () => navigateTo('/l/sync'),
              ),
            ] else ...[
              _DrawerTile(
                icon: Icons.description_outlined,
                title: l10n.m11Title,
                onTap: () => navigateTo('/m/records'),
              ),
            ],
            _DrawerTile(
              icon: Icons.settings_outlined,
              title: l10n.settingsTitle,
              onTap: () => navigateTo('/settings'),
            ),
            _DrawerTile(
              icon: Icons.help_outline_rounded,
              title: l10n.helpTitle,
              onTap: () => navigateTo('/help'),
            ),
            if (demoMode) ...[
              const Divider(height: KuralviSpacing.s24),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: KuralviSpacing.s16,
                  vertical: KuralviSpacing.s4,
                ),
                child: Text(
                  'Demo Tools',
                  style: KuralviTypography.label,
                ),
              ),
              _DrawerTile(
                icon: Icons.switch_account_outlined,
                title: l10n.switchProfile,
                onTap: () {
                  Navigator.of(context).pop();
                  showProfileSwitcherSheet(context, ref);
                },
              ),
              _DrawerTile(
                icon: Icons.widgets_outlined,
                title: l10n.componentGalleryTitle,
                onTap: () => navigateTo('/gallery'),
              ),
              _DrawerTile(
                icon: Icons.science_outlined,
                title: 'Demo Simulation Menu',
                onTap: () => navigateTo('/debug/sim'),
              ),
              _DrawerTile(
                icon: Icons.info_outline_rounded,
                title: l10n.s07DisclosuresTitle,
                onTap: () {
                  Navigator.of(context).pop();
                  showDisclosuresDialog(context);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: KuralviSpacing.minTouchTarget,
      leading: Icon(icon, color: KuralviColors.primary),
      title: Text(title, style: KuralviTypography.body),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: KuralviColors.textSecondary,
      ),
      onTap: onTap,
    );
  }
}
