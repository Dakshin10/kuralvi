import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// M12 — More tab (`docs/12` M12): profile, PIN change, switch profile,
/// messages, records, settings (S07), help (S08), and disclosures.
class M12MoreScreen extends ConsumerWidget {
  const M12MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);

    return KuralviPageScaffold(
      title: 'M12 · ${l10n.m12Title}',
      isTabRoot: true,
      spokenSummary: '${l10n.m12Title}. ${profile.name}',
      body: ListView(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        children: [
          Card(
            child: ListTile(
              minTileHeight: KuralviSpacing.minTouchMember,
              leading: CircleAvatar(
                backgroundColor: KuralviColors.primary100,
                child: Text(
                  profile.name.isEmpty ? '?' : profile.name.substring(0, 1),
                  style: KuralviTypography.body.copyWith(
                    color: KuralviColors.primary700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              title: Text(profile.name, style: KuralviTypography.title),
              subtitle: Text(
                '${profile.role.name} · ${profile.groupName}',
                style: KuralviTypography.caption,
              ),
            ),
          ),
          const SizedBox(height: KuralviSpacing.s12),
          Card(
            child: Column(
              children: [
                ListTile(
                  minTileHeight: KuralviSpacing.minTouchMember,
                  leading: const Icon(Icons.switch_account_rounded),
                  title: Text(l10n.switchProfile),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/m01'),
                ),
                ListTile(
                  minTileHeight: KuralviSpacing.minTouchMember,
                  leading: const Icon(Icons.chat_bubble_outline_rounded),
                  title: Text(l10n.m10Title),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/m/messages'),
                ),
                ListTile(
                  minTileHeight: KuralviSpacing.minTouchMember,
                  leading: const Icon(Icons.description_outlined),
                  title: Text(l10n.m11Title),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/m/records'),
                ),
                ListTile(
                  minTileHeight: KuralviSpacing.minTouchMember,
                  leading: const Icon(Icons.settings_outlined),
                  title: Text(l10n.settingsTitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/settings'),
                ),
                ListTile(
                  minTileHeight: KuralviSpacing.minTouchMember,
                  leading: const Icon(Icons.help_outline_rounded),
                  title: Text(l10n.helpTitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/help'),
                ),
                ListTile(
                  minTileHeight: KuralviSpacing.minTouchMember,
                  leading: const Icon(Icons.info_outline_rounded),
                  title: Text(l10n.s07DisclosuresTitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/settings'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
