import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

String _roleSubtitle(ActiveProfile profile) {
  final roleLabel = switch (profile.role) {
    Role.leader => 'Group leader',
    Role.operator => 'Operator',
    Role.approver => 'Approver',
    Role.member => 'Member',
  };
  final group = profile.groupName.trim().isEmpty
      ? 'Mullai SHG'
      : profile.groupName.trim();
  return '$roleLabel, $group';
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

String _currentPath(BuildContext context) {
  try {
    return GoRouterState.of(context).uri.path;
  } on Object catch (_) {
    return '';
  }
}

/// App navigation drawer opened from the menu icon in [KuralviHeader].
/// Material 3 navigation drawer: flat header, a status card that owns the
/// sync and voice-mode state, naked icons, sentence-case labels.
class KuralviDrawer extends ConsumerWidget {
  const KuralviDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(activeProfileProvider);
    final locale = ref.watch(localeProvider);
    final lastSyncedAtMs = ref.watch(lastSyncedAtMsProvider);
    ref
      ..watch(syncStateProvider)
      ..watch(dataRevisionProvider);

    final isLeader = profile.role == Role.leader;
    final isOperator = profile.role == Role.operator;
    final isTa = locale.languageCode == 'ta';
    final now = ref.read(nowProvider)();
    final path = _currentPath(context);
    final width = math.min(360, MediaQuery.sizeOf(context).width * 0.85);

    void navigateTo(String route) {
      Navigator.of(context).pop();
      context.push(route);
    }

    bool isCurrent(String route) => path == route;

    return Drawer(
      width: width.toDouble(),
      backgroundColor: KuralviColors.surface,
      child: Semantics(
        explicitChildNodes: true,
        scopesRoute: true,
        namesRoute: true,
        label: 'Navigation drawer',
        child: Column(
          children: [
            KeyedSubtree(
              key: const Key('drawer_header'),
              child: Container(
                width: double.infinity,
                color: KuralviColors.primary,
                padding: EdgeInsets.fromLTRB(
                  KuralviSpacing.s16,
                  MediaQuery.paddingOf(context).top + KuralviSpacing.s16,
                  KuralviSpacing.s16,
                  KuralviSpacing.s16,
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
                              Text(
                                _roleSubtitle(profile),
                                style: KuralviTypography.bodyMd.copyWith(
                                  color: KuralviColors.onPrimarySoft,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: KuralviSpacing.s16),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<String>(
                        key: const Key('drawer_lang_toggle'),
                        showSelectedIcon: false,
                        expandedInsets: EdgeInsets.zero,
                        style: ButtonStyle(
                          side: const WidgetStatePropertyAll(
                            BorderSide(color: KuralviColors.onPrimarySoft),
                          ),
                          foregroundColor: WidgetStateProperty.resolveWith(
                            (s) => s.contains(WidgetState.selected)
                                ? KuralviColors.primary
                                : KuralviColors.onPrimary,
                          ),
                          backgroundColor: WidgetStateProperty.resolveWith(
                            (s) => s.contains(WidgetState.selected)
                                ? KuralviColors.onPrimary
                                : KuralviColors.transparent,
                          ),
                        ),
                        selected: {isTa ? 'ta' : 'en'},
                        onSelectionChanged: (s) {
                          ref.read(localeProvider.notifier).state = Locale(
                            s.first,
                          );
                        },
                        segments: const [
                          ButtonSegment(value: 'ta', label: Text('தமிழ்')),
                          ButtonSegment(value: 'en', label: Text('English')),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: KuralviSpacing.s12,
                  vertical: KuralviSpacing.s12,
                ),
                children: [
                  FutureBuilder<List<OpLogData>>(
                    future: ref.read(appDbProvider).getPendingOps(),
                    builder: (context, snapshot) {
                      final status = KuralviStatus.of(context);
                      final pendingCount = snapshot.data?.length ?? 0;
                      final allSynced = pendingCount == 0;
                      final statusText = allSynced
                          ? 'All changes saved'
                          : '$pendingCount '
                                '${pendingCount == 1 ? 'change' : 'changes'} '
                                'waiting to send';
                      return Container(
                        key: const Key('drawer_sync_card'),
                        padding: const EdgeInsets.all(KuralviSpacing.s12),
                        decoration: BoxDecoration(
                          color: KuralviColors.primaryLight,
                          borderRadius: BorderRadius.circular(
                            KuralviSpacing.radiusCard,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  allSynced
                                      ? Icons.check_circle_outline_rounded
                                      : Icons.schedule_rounded,
                                  size: 20,
                                  color: allSynced
                                      ? status.paidText
                                      : status.warnText,
                                ),
                                const SizedBox(width: KuralviSpacing.s8),
                                Expanded(
                                  child: Text(
                                    statusText,
                                    style: KuralviTypography.label.copyWith(
                                      color: allSynced
                                          ? status.paidText
                                          : status.warnText,
                                    ),
                                  ),
                                ),
                                if (!allSynced)
                                  TextButton(
                                    key: const Key('drawer_sync_now_btn'),
                                    onPressed: () => unawaited(
                                      ref.read(manualSyncActionProvider)(ref),
                                    ),
                                    child: const Text('Send now'),
                                  ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 28,
                                bottom: KuralviSpacing.s4,
                              ),
                              child: Text(
                                allSynced
                                    ? 'Last synced '
                                          '${_relativeSyncAge(lastSyncedAtMs, now)}.'
                                          ' Voice works on this phone, even '
                                          'offline.'
                                    : 'Voice works on this phone, even '
                                          'offline.',
                                style: KuralviTypography.caption.copyWith(
                                  color: KuralviColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  if (isLeader) ...[
                    const _SectionHeader('Group'),
                    _DrawerTile(
                      icon: Icons.rule_rounded,
                      title: 'Group rules',
                      selected: isCurrent('/l/rules'),
                      onTap: () => navigateTo('/l/rules'),
                    ),
                    _DrawerTile(
                      icon: Icons.campaign_outlined,
                      title: 'Announcements',
                      selected: isCurrent('/l/announce'),
                      onTap: () => navigateTo('/l/announce'),
                    ),
                    _DrawerTile(
                      icon: Icons.history_rounded,
                      title: 'Activity',
                      selected: isCurrent('/l/activity'),
                      onTap: () => navigateTo('/l/activity'),
                    ),
                  ],
                  const _SectionHeader('Tools'),
                  if (isLeader || isOperator) ...[
                    _DrawerTile(
                      icon: Icons.edit_note_rounded,
                      title: 'Record for a member',
                      selected: isCurrent('/l/group/assist'),
                      onTap: () => navigateTo('/l/group/assist'),
                    ),
                    _DrawerTile(
                      icon: Icons.sync_rounded,
                      title: 'Sync and offline',
                      selected: isCurrent('/l/sync'),
                      onTap: () => navigateTo('/l/sync'),
                    ),
                  ] else
                    _DrawerTile(
                      icon: Icons.description_outlined,
                      title: isTa
                          ? KuralviLocalizations.of(context).m11Title
                          : 'My records',
                      selected: isCurrent('/m/records'),
                      onTap: () => navigateTo('/m/records'),
                    ),
                  const _SectionHeader('App'),
                  _DrawerTile(
                    icon: Icons.settings_outlined,
                    title: isTa
                        ? KuralviLocalizations.of(context).settingsTitle
                        : 'Settings',
                    selected: isCurrent('/settings'),
                    onTap: () => navigateTo('/settings'),
                  ),
                  _DrawerTile(
                    icon: Icons.help_outline_rounded,
                    title: 'Help videos',
                    selected: isCurrent('/help'),
                    onTap: () => navigateTo('/help'),
                  ),
                  _DrawerTile(
                    icon: Icons.info_outline_rounded,
                    title: 'About Kuralvi',
                    onTap: () {
                      Navigator.of(context).pop();
                      unawaited(
                        showDialog<void>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Kuralvi (குரல்வி)'),
                            content: const Text(
                              'Voice-first order and payout app for '
                              'self-help groups.\n'
                              'Works offline. Voice runs on this phone.',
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
            const Divider(height: 1),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  KuralviSpacing.s12,
                  KuralviSpacing.s4,
                  KuralviSpacing.s12,
                  KuralviSpacing.s8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DrawerTile(
                      key: const Key('drawer_logout'),
                      icon: Icons.logout_rounded,
                      title: 'Log out',
                      onTap: () => unawaited(_confirmLogout(context, ref)),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: KuralviSpacing.s16,
                        vertical: KuralviSpacing.s4,
                      ),
                      child: Text(
                        'Kuralvi 1.0.0',
                        style: KuralviTypography.caption,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const Key('drawer_logout_dialog'),
        title: const Text('Log out?'),
        content: const Text('Your data stays on this phone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('drawer_logout_confirm'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    Navigator.of(context).pop();
    unawaited(logOutToRoleScreen(context, ref));
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        KuralviSpacing.s16,
        KuralviSpacing.s16,
        KuralviSpacing.s16,
        KuralviSpacing.s4,
      ),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: KuralviTypography.label.copyWith(
            color: KuralviColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// Navigation drawer destination: 56dp, naked 24dp icon, one-line label,
/// selected state shown with the Material 3 pill indicator. No chevron.
class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.selected = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: title,
      excludeSemantics: true,
      child: Material(
        color: selected
            ? Theme.of(context).colorScheme.secondaryContainer
            : KuralviColors.transparent,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: KuralviSpacing.s16,
              ),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 24,
                    color: selected
                        ? KuralviColors.primary
                        : KuralviColors.textSecondary,
                  ),
                  const SizedBox(width: KuralviSpacing.s16),
                  Expanded(
                    child: Text(
                      title,
                      style: KuralviTypography.label.copyWith(
                        color: KuralviColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
