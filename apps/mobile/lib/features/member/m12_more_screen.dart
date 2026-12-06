import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/demo_config.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

/// More menu: profile, messages, records, settings, help, and demo tools when enabled.
class M12MoreScreen extends ConsumerWidget {
  const M12MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    final demoMode = ref.watch(demoModeProvider);

    return KuralviPageScaffold(
      title: l10n.m12Title,
      spokenSummary: '${l10n.m12Title}. ${profile.name}',
      body: ListView(
        padding: kuralviScreenPadding(context),
        children: [
          SectionCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              minTileHeight: KuralviSpacing.minTouchMember,
              leading: MemberAvatar(name: profile.name),
              title: Text(profile.name, style: KuralviTypography.subtitle),
              subtitle: Text(
                '${profile.role.name} · ${profile.groupName}',
                style: KuralviTypography.caption,
              ),
            ),
          ),
          const SizedBox(height: KuralviSpacing.s12),
          SectionCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                if (demoMode)
                  ListTile(
                    minTileHeight: KuralviSpacing.minTouchMember,
                    leading: const Icon(
                      Icons.switch_account_rounded,
                      color: KuralviColors.primary,
                    ),
                    title: Text(l10n.switchProfile),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/m01'),
                  ),
                ListTile(
                  minTileHeight: KuralviSpacing.minTouchMember,
                  leading: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: KuralviColors.primary,
                  ),
                  title: Text(l10n.m10Title),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/m/messages'),
                ),
                ListTile(
                  minTileHeight: KuralviSpacing.minTouchMember,
                  leading: const Icon(
                    Icons.description_outlined,
                    color: KuralviColors.primary,
                  ),
                  title: Text(l10n.m11Title),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/m/records'),
                ),
                ListTile(
                  minTileHeight: KuralviSpacing.minTouchMember,
                  leading: const Icon(
                    Icons.settings_outlined,
                    color: KuralviColors.primary,
                  ),
                  title: Text(l10n.settingsTitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/settings'),
                ),
                ListTile(
                  minTileHeight: KuralviSpacing.minTouchMember,
                  leading: const Icon(
                    Icons.help_outline_rounded,
                    color: KuralviColors.primary,
                  ),
                  title: Text(l10n.helpTitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/help'),
                ),
                if (demoMode)
                  ListTile(
                    minTileHeight: KuralviSpacing.minTouchMember,
                    leading: const Icon(
                      Icons.info_outline_rounded,
                      color: KuralviColors.primary,
                    ),
                    title: Text(l10n.s07DisclosuresTitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => showDisclosuresDialog(context),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
