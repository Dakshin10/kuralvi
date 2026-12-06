import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/demo_config.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

String _roleSubtitle(ActiveProfile profile) {
  final roleLabel = switch (profile.role) {
    Role.leader => 'Group Leader',
    Role.operator => 'Operator',
    Role.approver => 'Approver',
    Role.member => 'Member',
  };
  final group = profile.groupName.trim().isEmpty
      ? 'Mullai SHG'
      : profile.groupName.trim();
  return '$roleLabel · $group';
}

String _relativeSyncAge(int? lastSyncedAtMs, DateTime now) {
  if (lastSyncedAtMs == null) return 'just now';
  final diffMin = now
      .toUtc()
      .difference(
        DateTime.fromMillisecondsSinceEpoch(lastSyncedAtMs, isUtc: true),
      )
      .inMinutes;
  if (diffMin <= 0) return 'just now';
  if (diffMin < 60) return '$diffMin min ago';
  final diffHours = diffMin ~/ 60;
  return '$diffHours hr ago';
}

/// App navigation drawer opened from ☰ in [KuralviHeader].
class KuralviDrawer extends ConsumerWidget {
  const KuralviDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(activeProfileProvider);
    final demoMode = ref.watch(demoModeProvider);
    final locale = ref.watch(localeProvider);
    final lastSyncedAtMs = ref.watch(lastSyncedAtMsProvider);
    ref
      ..watch(syncStateProvider)
      ..watch(dataRevisionProvider);

    final isLeader = profile.role == Role.leader;
    final isOperator = profile.role == Role.operator;
    final isTa = locale.languageCode == 'ta';
    final now = ref.read(nowProvider)();

    void navigateTo(String route) {
      Navigator.of(context).pop();
      context.push(route);
    }

    return Drawer(
      backgroundColor: KuralviColors.background,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            // Green gradient drawer header
            GestureDetector(
              key: const Key('drawer_header'),
              onLongPress: () {
                if (!demoMode) return;
                Navigator.of(context).pop();
                showKuralviDemoSheet(context, ref);
              },
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  KuralviSpacing.s16,
                  MediaQuery.paddingOf(context).top + KuralviSpacing.s16,
                  KuralviSpacing.s16,
                  KuralviSpacing.s16,
                ),
                decoration: const BoxDecoration(
                  gradient: KuralviColors.headerGradient,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        MemberAvatar(name: profile.name, size: 56),
                        const SizedBox(width: KuralviSpacing.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile.name,
                                style: KuralviTypography.title.copyWith(
                                  color: KuralviColors.onPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _roleSubtitle(profile),
                                style: KuralviTypography.caption.copyWith(
                                  color: KuralviColors.primaryLight,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: KuralviSpacing.s12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Material(
                        color: KuralviColors.onPrimaryMuted,
                        borderRadius: BorderRadius.circular(
                          KuralviSpacing.radiusPill,
                        ),
                        child: InkWell(
                          key: const Key('drawer_lang_toggle'),
                          borderRadius: BorderRadius.circular(
                            KuralviSpacing.radiusPill,
                          ),
                          onTap: () {
                            ref.read(localeProvider.notifier).state = Locale(
                              isTa ? 'en' : 'ta',
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: KuralviSpacing.s12,
                              vertical: KuralviSpacing.s8,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'தமிழ்',
                                    style: KuralviTypography.label.copyWith(
                                      color: KuralviColors.onPrimary,
                                      fontWeight: isTa
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                    ),
                                  ),
                                  Text(
                                    ' | ',
                                    style: KuralviTypography.label.copyWith(
                                      color: KuralviColors.primaryLight,
                                    ),
                                  ),
                                  Text(
                                    'EN',
                                    style: KuralviTypography.label.copyWith(
                                      color: KuralviColors.onPrimary,
                                      fontWeight: !isTa
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Sync status card + grouped navigation list
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(KuralviSpacing.s12),
                children: [
                  FutureBuilder<List<OpLogData>>(
                    future: ref.read(appDbProvider).getPendingOps(),
                    builder: (context, snapshot) {
                      final pendingCount = snapshot.data?.length ?? 0;
                      final allSynced = pendingCount == 0;
                      final statusText = allSynced
                          ? 'All data synced · '
                                '${_relativeSyncAge(lastSyncedAtMs, now)}'
                          : '$pendingCount '
                                '${pendingCount == 1 ? 'change' : 'changes'} '
                                'waiting to sync';
                      return SectionCard(
                        key: const Key('drawer_sync_card'),
                        padding: const EdgeInsets.all(KuralviSpacing.s12),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: allSynced
                                    ? KuralviColors.success
                                    : KuralviColors.accent,
                              ),
                            ),
                            const SizedBox(width: KuralviSpacing.s8),
                            Expanded(
                              child: Text(
                                statusText,
                                style: KuralviTypography.caption.copyWith(
                                  color: KuralviColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (!allSynced)
                              TextButton(
                                key: const Key('drawer_sync_now_btn'),
                                onPressed: () => unawaited(
                                  ref.read(manualSyncActionProvider)(ref),
                                ),
                                child: const Text('Sync now'),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: KuralviSpacing.s12),

                  if (isLeader) ...[
                    const _SectionHeader('GROUP'),
                    SectionCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          _DrawerTile(
                            icon: Icons.rule_rounded,
                            tint: KuralviColors.tintMint,
                            title: 'Group rules & approvers',
                            onTap: () => navigateTo('/l/rules'),
                          ),
                          const Divider(height: 1, color: KuralviColors.border),
                          _DrawerTile(
                            icon: Icons.campaign_outlined,
                            tint: KuralviColors.tintPeach,
                            title: 'Announcements',
                            onTap: () => navigateTo('/l/announce'),
                          ),
                          const Divider(height: 1, color: KuralviColors.border),
                          _DrawerTile(
                            icon: Icons.history_rounded,
                            tint: KuralviColors.tintSky,
                            title: 'Activity log',
                            onTap: () => navigateTo('/l/activity'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: KuralviSpacing.s12),
                  ],

                  if (isLeader || isOperator) ...[
                    const _SectionHeader('TOOLS'),
                    SectionCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          _DrawerTile(
                            icon: Icons.edit_note_rounded,
                            tint: KuralviColors.tintSand,
                            title: 'Assisted entry (record for a member)',
                            onTap: () => navigateTo('/l/group/assist'),
                          ),
                          const Divider(height: 1, color: KuralviColors.border),
                          _DrawerTile(
                            icon: Icons.sync_rounded,
                            tint: KuralviColors.tintMint,
                            title: 'Sync & offline',
                            onTap: () => navigateTo('/l/sync'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: KuralviSpacing.s12),
                  ] else ...[
                    const _SectionHeader('TOOLS'),
                    SectionCard(
                      padding: EdgeInsets.zero,
                      child: _DrawerTile(
                        icon: Icons.description_outlined,
                        tint: KuralviColors.tintSky,
                        title: isTa
                            ? KuralviLocalizations.of(context).m11Title
                            : 'My records (savings & loans)',
                        onTap: () => navigateTo('/m/records'),
                      ),
                    ),
                    const SizedBox(height: KuralviSpacing.s12),
                  ],

                  const _SectionHeader('APP'),
                  SectionCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _DrawerTile(
                          icon: Icons.settings_outlined,
                          tint: KuralviColors.tintSky,
                          title: isTa
                              ? KuralviLocalizations.of(context).settingsTitle
                              : 'Settings',
                          onTap: () => navigateTo('/settings'),
                        ),
                        const Divider(height: 1, color: KuralviColors.border),
                        _DrawerTile(
                          icon: Icons.help_outline_rounded,
                          tint: KuralviColors.tintLilac,
                          title: (isLeader || isOperator)
                              ? 'Help (video tips)'
                              : 'Help (short video tips)',
                          onTap: () => navigateTo('/help'),
                        ),
                        const Divider(height: 1, color: KuralviColors.border),
                        _DrawerTile(
                          icon: Icons.info_outline_rounded,
                          tint: KuralviColors.tintMint,
                          title: 'About Kuralvi',
                          onTap: () {
                            Navigator.of(context).pop();
                            unawaited(
                              showDialog<void>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Kuralvi (குரல்வி)'),
                                  content: const Text(
                                    'Voice-first SHG order & payout platform.\n'
                                    'Works offline · On-device voice.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.of(ctx).pop(),
                                      child: const Text('OK'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  if (demoMode) ...[
                    const SizedBox(height: KuralviSpacing.s12),
                    const _SectionHeader('DEMO'),
                    SectionCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          if (isLeader || isOperator) ...[
                            _DrawerTile(
                              icon: Icons.science_outlined,
                              tint: KuralviColors.tintPeach,
                              title: 'Demo simulation',
                              onTap: () => navigateTo('/debug/sim'),
                            ),
                            const Divider(
                              height: 1,
                              color: KuralviColors.border,
                            ),
                            _DrawerTile(
                              icon: Icons.widgets_outlined,
                              tint: KuralviColors.tintLilac,
                              title: 'Component gallery',
                              onTap: () => navigateTo('/gallery'),
                            ),
                            const Divider(
                              height: 1,
                              color: KuralviColors.border,
                            ),
                          ],
                          _DrawerTile(
                            icon: Icons.switch_account_outlined,
                            tint: KuralviColors.tintSky,
                            title: 'Switch profile',
                            onTap: () {
                              Navigator.of(context).pop();
                              unawaited(showProfileSwitcherSheet(context, ref));
                            },
                          ),
                          const Divider(height: 1, color: KuralviColors.border),
                          _DrawerTile(
                            icon: Icons.privacy_tip_outlined,
                            tint: KuralviColors.tintSand,
                            title: 'Mocks & integrations disclosure',
                            onTap: () {
                              Navigator.of(context).pop();
                              unawaited(showDisclosuresDialog(context));
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Footer caption
            const Padding(
              padding: EdgeInsets.fromLTRB(
                KuralviSpacing.s16,
                KuralviSpacing.s8,
                KuralviSpacing.s16,
                KuralviSpacing.s12,
              ),
              child: Text(
                'v1.0.0 · Works offline · On-device voice',
                textAlign: TextAlign.center,
                style: KuralviTypography.caption,
              ),
            ),
          ],
        ),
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
      padding: const EdgeInsets.fromLTRB(
        KuralviSpacing.s4,
        0,
        KuralviSpacing.s4,
        KuralviSpacing.s4,
      ),
      child: Text(
        title,
        style: KuralviTypography.label.copyWith(
          color: KuralviColors.textSecondary,
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.icon,
    required this.tint,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final Color tint;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: KuralviSpacing.minTouchTarget,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
        child: Icon(icon, size: 18, color: KuralviColors.primary),
      ),
      title: Text(title, style: KuralviTypography.body),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: KuralviColors.textSecondary,
      ),
      onTap: onTap,
    );
  }
}
