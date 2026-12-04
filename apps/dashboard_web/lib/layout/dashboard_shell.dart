import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_dashboard_web/app/state.dart';
import 'package:kuralvi_dashboard_web/layout/w09_ai_coordinator_rail.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

final class _NavDestination {
  const _NavDestination({
    required this.path,
    required this.labelEn,
    required this.labelTa,
    required this.icon,
    this.isRoadmap = false,
    this.hideForOperator = false,
  });

  final String path;
  final String labelEn;
  final String labelTa;
  final IconData icon;
  final bool isRoadmap;
  final bool hideForOperator;
}

const List<_NavDestination> _destinations = <_NavDestination>[
  _NavDestination(
    path: '/',
    labelEn: 'Dashboard',
    labelTa: 'முகப்பு',
    icon: Icons.dashboard_outlined,
  ),
  _NavDestination(
    path: '/orders',
    labelEn: 'Orders & Production',
    labelTa: 'ஆர்டர்கள் & உற்பத்தி',
    icon: Icons.inventory_2_outlined,
  ),
  _NavDestination(
    path: '/members',
    labelEn: 'Members & Group',
    labelTa: 'உறுப்பினர்கள்',
    icon: Icons.groups_outlined,
  ),
  _NavDestination(
    path: '/finance',
    labelEn: 'Finance & Ledger',
    labelTa: 'நிதி & கணக்கு',
    icon: Icons.account_balance_wallet_outlined,
    hideForOperator: true,
  ),
  _NavDestination(
    path: '/approvals',
    labelEn: 'Approvals',
    labelTa: 'ஒப்புதல்கள்',
    icon: Icons.verified_user_outlined,
    hideForOperator: true,
  ),
  _NavDestination(
    path: '/inventory',
    labelEn: 'Inventory',
    labelTa: 'சரக்கு',
    icon: Icons.warehouse_outlined,
    isRoadmap: true,
  ),
  _NavDestination(
    path: '/loans',
    labelEn: 'Loans & Support',
    labelTa: 'கடன்கள்',
    icon: Icons.savings_outlined,
    isRoadmap: true,
  ),
  _NavDestination(
    path: '/meetings',
    labelEn: 'Meetings & Decisions',
    labelTa: 'கூட்டங்கள்',
    icon: Icons.event_note_outlined,
    isRoadmap: true,
  ),
  _NavDestination(
    path: '/learning',
    labelEn: 'Learning',
    labelTa: 'கற்றல்',
    icon: Icons.school_outlined,
    isRoadmap: true,
  ),
  _NavDestination(
    path: '/reports',
    labelEn: 'Reports',
    labelTa: 'அறிக்கைகள்',
    icon: Icons.summarize_outlined,
  ),
  _NavDestination(
    path: '/audit',
    labelEn: 'Activity (Audit)',
    labelTa: 'தணிக்கை பதிவு',
    icon: Icons.history_rounded,
  ),
  _NavDestination(
    path: '/settings',
    labelEn: 'Settings',
    labelTa: 'அமைப்புகள்',
    icon: Icons.settings_outlined,
  ),
];

/// Persistent responsive shell per `docs/14`, `docs/11` §6, and `docs/15` §9.
class DashboardShell extends ConsumerWidget {
  const DashboardShell({
    required this.currentPath,
    required this.child,
    super.key,
  });

  final String currentPath;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(webAuthSessionProvider);
    final locale = ref.watch(webLocaleProvider);
    final isTa = locale.languageCode == 'ta';
    final polling = ref.watch(dashboardSummaryProvider);
    final width = MediaQuery.sizeOf(context).width;
    final showPermanentSidebar = width >= 900;
    final showRightRail = width >= 1024;
    final isOperator = session?.isOperator ?? false;

    final visibleNav = _destinations
        .where((d) => !isOperator || !d.hideForOperator)
        .toList(growable: false);

    final sidebar = Container(
      width: 248,
      color: KuralviColors.primary900,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(KuralviSpacing.s20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kuralvi · குரல்வி',
                  style: KuralviTypography.title.copyWith(
                    color: KuralviColors.onPrimary,
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s4),
                Text(
                  polling.summary?.group.name ?? 'SHG Dashboard',
                  style: KuralviTypography.caption.copyWith(
                    color: KuralviColors.primary200,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: KuralviColors.primary700, height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: KuralviSpacing.s8),
              children: [
                for (final item in visibleNav)
                  () {
                    final selected = item.path == '/'
                        ? currentPath == '/'
                        : currentPath.startsWith(item.path);
                    return ListTile(
                      selected: selected,
                      selectedTileColor: KuralviColors.primary700,
                      leading: Icon(
                        item.icon,
                        color: selected
                            ? KuralviColors.onPrimary
                            : KuralviColors.primary200,
                      ),
                      title: Text(
                        isTa ? item.labelTa : item.labelEn,
                        style: KuralviTypography.body.copyWith(
                          fontSize: 14,
                          color: selected
                              ? KuralviColors.onPrimary
                              : KuralviColors.primary100,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                      trailing: item.isRoadmap
                          ? Text(
                              'Soon',
                              style: KuralviTypography.caption.copyWith(
                                color: KuralviColors.primary200,
                                fontSize: 11,
                              ),
                            )
                          : null,
                      onTap: () {
                        if (!showPermanentSidebar) {
                          Navigator.of(context).maybePop();
                        }
                        context.go(item.path);
                      },
                    );
                  }(),
              ],
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      drawer: showPermanentSidebar ? null : Drawer(child: sidebar),
      endDrawer: showRightRail
          ? null
          : const Drawer(width: 348, child: W09AiCoordinatorRail()),
      floatingActionButton: showRightRail
          ? null
          : Builder(
              builder: (ctx) => FloatingActionButton.extended(
                key: const Key('w09_fab_toggle'),
                onPressed: () => Scaffold.of(ctx).openEndDrawer(),
                icon: const Icon(Icons.auto_awesome_rounded),
                label: Text(isTa ? 'AI' : 'AI Coordinator'),
              ),
            ),
      body: Row(
        children: [
          if (showPermanentSidebar) sidebar,
          Expanded(
            child: Column(
              children: [
                Container(
                  constraints: const BoxConstraints(minHeight: 64),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: KuralviSpacing.s16,
                    vertical: KuralviSpacing.s8,
                  ),
                  decoration: const BoxDecoration(
                    color: KuralviColors.surface,
                    border: Border(
                      bottom: BorderSide(color: KuralviColors.border),
                    ),
                  ),
                  child: Wrap(
                    spacing: KuralviSpacing.s12,
                    runSpacing: KuralviSpacing.s8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Wrap(
                        spacing: KuralviSpacing.s8,
                        runSpacing: KuralviSpacing.s8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (!showPermanentSidebar)
                            Builder(
                              builder: (ctx) => IconButton(
                                icon: const Icon(Icons.menu_rounded),
                                onPressed: () => Scaffold.of(ctx).openDrawer(),
                              ),
                            ),
                          if (isOperator)
                            Container(
                              key: const Key('web_assisted_mode_badge'),
                              padding: const EdgeInsets.symmetric(
                                horizontal: KuralviSpacing.s12,
                                vertical: KuralviSpacing.s4,
                              ),
                              decoration: BoxDecoration(
                                color: KuralviColors.accent100,
                                borderRadius: BorderRadius.circular(
                                  KuralviSpacing.radiusChip,
                                ),
                              ),
                              child: Text(
                                'Assisted mode',
                                style: KuralviTypography.caption.copyWith(
                                  color: KuralviColors.warning500,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          Container(
                            key: const Key('web_simulated_upi_banner'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: KuralviSpacing.s12,
                              vertical: KuralviSpacing.s4,
                            ),
                            decoration: BoxDecoration(
                              color: KuralviColors.info100,
                              borderRadius: BorderRadius.circular(
                                KuralviSpacing.radiusChip,
                              ),
                            ),
                            child: Text(
                              'Simulated UPI — no real money moved',
                              style: KuralviTypography.caption.copyWith(
                                color: KuralviColors.info500,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: KuralviSpacing.s12,
                        runSpacing: KuralviSpacing.s8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Last synced: '
                            '${formatTimeHms(polling.summary?.lastSyncedAtMs)}',
                            style: KuralviTypography.caption,
                          ),
                          SegmentedButton<String>(
                            key: const Key('web_lang_toggle'),
                            segments: const <ButtonSegment<String>>[
                              ButtonSegment<String>(
                                value: 'en',
                                label: Text('English'),
                              ),
                              ButtonSegment<String>(
                                value: 'ta',
                                label: Text('தமிழ்'),
                              ),
                            ],
                            selected: <String>{locale.languageCode},
                            onSelectionChanged: (sel) {
                              ref.read(webLocaleProvider.notifier).state =
                                  Locale(sel.first);
                            },
                          ),
                          PopupMenuButton<String>(
                            key: const Key('web_profile_menu'),
                            child: Chip(
                              avatar: const Icon(Icons.person_outline_rounded),
                              label: Text(session?.displayName ?? 'Profile'),
                            ),
                            onSelected: (value) {
                              if (value == 'logout') {
                                ref
                                        .read(webAuthSessionProvider.notifier)
                                        .state =
                                    null;
                                context.go('/login');
                              }
                            },
                            itemBuilder: (_) => <PopupMenuEntry<String>>[
                              PopupMenuItem<String>(
                                enabled: false,
                                child: Text('Role: ${session?.role ?? '-'}'),
                              ),
                              const PopupMenuDivider(),
                              const PopupMenuItem<String>(
                                value: 'logout',
                                child: Text('Sign out'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          ),
          if (showRightRail) const W09AiCoordinatorRail(),
        ],
      ),
    );
  }
}
