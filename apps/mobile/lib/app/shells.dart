import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// Opens a PIN re-prompt bottom sheet before sensitive actions.
Future<bool> showPinRepromptSheet(BuildContext context, WidgetRef ref) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(KuralviSpacing.radiusSheet),
      ),
    ),
    builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.all(KuralviSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('PIN', style: KuralviTypography.title),
            const SizedBox(height: KuralviSpacing.s16),
            PinPad(
              onSpokenCount: (msg) {
                ref.read(lastSpokenTextProvider.notifier).state = msg;
              },
              onCompleted: (_) => Navigator.of(ctx).pop(true),
            ),
          ],
        ),
      );
    },
  );
  return result ?? false;
}

/// Opens profile switcher modal sheet (`docs/11` §1, `docs/12` M01).
Future<void> showProfileSwitcherSheet(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = KuralviLocalizations.of(context);
  const profiles = [
    ActiveProfile(id: 'mem_meena', name: 'Meena', role: Role.member),
    ActiveProfile(id: 'mem_kavitha', name: 'Kavitha', role: Role.leader),
    ActiveProfile(id: 'mem_selvi', name: 'Selvi', role: Role.approver),
    ActiveProfile(id: 'op_cafe', name: 'JanAI Café', role: Role.operator),
  ];

  await showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(KuralviSpacing.radiusSheet),
      ),
    ),
    builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.all(KuralviSpacing.s20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.switchProfile, style: KuralviTypography.title),
            const SizedBox(height: KuralviSpacing.s12),
            for (final p in profiles)
              ListTile(
                minTileHeight: KuralviSpacing.minTouchMember,
                leading: CircleAvatar(
                  backgroundColor: KuralviColors.primary100,
                  child: Text(
                    p.name.substring(0, 1),
                    style: KuralviTypography.body.copyWith(
                      color: KuralviColors.primary700,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                title: Text(p.name, style: KuralviTypography.body),
                subtitle: Text(p.role.name, style: KuralviTypography.caption),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  final ok = await showPinRepromptSheet(context, ref);
                  if (!ok || !context.mounted) return;
                  ref.read(activeProfileProvider.notifier).state = p;
                  final target =
                      (p.role == Role.leader || p.role == Role.operator)
                          ? '/l/home'
                          : '/m/home';
                  context.go(target);
                },
              ),
          ],
        ),
      );
    },
  );
}

/// Shared scaffold enforcing global AppBar slots and back-stack rules.
class KuralviPageScaffold extends ConsumerWidget {
  const KuralviPageScaffold({
    required this.title,
    required this.body,
    this.spokenSummary,
    this.isTabRoot = false,
    this.isHomeTab = false,
    super.key,
  });

  final String title;
  final Widget body;
  final String? spokenSummary;
  final bool isTabRoot;
  final bool isHomeTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    final syncState = ref.watch(syncStateProvider);
    final homeRoute =
        (profile.role == Role.leader || profile.role == Role.operator)
            ? '/l/home'
            : '/m/home';

    return PopScope(
      canPop: !isTabRoot,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (isTabRoot && !isHomeTab) {
          context.go(homeRoute);
          return;
        }
        if (isHomeTab) {
          ref.read(lastSpokenTextProvider.notifier).state = l10n.exitPrompt;
          final shouldExit = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(l10n.exitPrompt),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: Text(l10n.confirm),
                ),
              ],
            ),
          );
          if ((shouldExit ?? false) && context.mounted) {
            unawaited(Navigator.of(context).maybePop());
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: isTabRoot
              ? IconButton(
                  tooltip: l10n.switchProfile,
                  onPressed: () => showProfileSwitcherSheet(context, ref),
                  icon: CircleAvatar(
                    backgroundColor: KuralviColors.primary100,
                    child: Text(
                      profile.name.substring(0, 1),
                      style: KuralviTypography.body.copyWith(
                        color: KuralviColors.primary700,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
              : null,
          title: Text(title, overflow: TextOverflow.ellipsis),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: KuralviSpacing.s4,
              ),
              child: SyncStateIcon(state: syncState, showLabel: false),
            ),
            ReadAloudButton(
              onPressed: () {
                ref.read(lastSpokenTextProvider.notifier).state =
                    spokenSummary ?? title;
              },
            ),
          ],
        ),
        body: body,
      ),
    );
  }
}

class MemberShell extends ConsumerWidget {
  const MemberShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    return _ShellFrame(
      currentIndex: navigationShell.currentIndex,
      onTabSelected: (index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      ),
      onMicPressed: () => context.push('/m/speak'),
      micTooltip: l10n.micTapToSpeak,
      destinations: [
        _NavTab(icon: Icons.home_rounded, label: l10n.navHome),
        _NavTab(icon: Icons.work_outline_rounded, label: l10n.navWork),
        _NavTab(
          icon: Icons.currency_rupee_rounded,
          label: l10n.navEarnings,
        ),
        _NavTab(icon: Icons.menu_rounded, label: l10n.navMore),
      ],
      child: navigationShell,
    );
  }
}

class LeaderShell extends ConsumerWidget {
  const LeaderShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    return _ShellFrame(
      currentIndex: navigationShell.currentIndex,
      onTabSelected: (index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      ),
      onMicPressed: () => context.push('/l/intake'),
      micTooltip: l10n.micTapToSpeak,
      destinations: [
        _NavTab(icon: Icons.home_rounded, label: l10n.navHome),
        _NavTab(icon: Icons.inventory_2_outlined, label: l10n.navOrders),
        _NavTab(icon: Icons.group_outlined, label: l10n.navGroup),
        _NavTab(icon: Icons.menu_rounded, label: l10n.navMore),
      ],
      child: navigationShell,
    );
  }
}

final class _NavTab {
  const _NavTab({required this.icon, required this.label});
  final IconData icon;
  final String label;
}

class _ShellFrame extends StatelessWidget {
  const _ShellFrame({
    required this.currentIndex,
    required this.onTabSelected,
    required this.onMicPressed,
    required this.micTooltip,
    required this.destinations,
    required this.child,
  });

  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onMicPressed;
  final String micTooltip;
  final List<_NavTab> destinations;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: MicButton(
        size: KuralviSpacing.micFabSize,
        semanticLabel: micTooltip,
        onPressed: onMicPressed,
      ),
      bottomNavigationBar: BottomAppBar(
        color: KuralviColors.surface,
        elevation: 4,
        notchMargin: 6,
        shape: const CircularNotchedRectangle(),
        child: Row(
          children: [
            Expanded(
              child: _TabItem(
                tab: destinations[0],
                selected: currentIndex == 0,
                onTap: () => onTabSelected(0),
              ),
            ),
            Expanded(
              child: _TabItem(
                tab: destinations[1],
                selected: currentIndex == 1,
                onTap: () => onTabSelected(1),
              ),
            ),
            const SizedBox(width: KuralviSpacing.micFabSize + 8),
            Expanded(
              child: _TabItem(
                tab: destinations[2],
                selected: currentIndex == 2,
                onTap: () => onTabSelected(2),
              ),
            ),
            Expanded(
              child: _TabItem(
                tab: destinations[3],
                selected: currentIndex == 3,
                onTap: () => onTabSelected(3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final _NavTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color =
        selected ? KuralviColors.primary500 : KuralviColors.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(KuralviSpacing.radiusChip),
      child: SizedBox(
        height: KuralviSpacing.minTouchMember,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(tab.icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(
              tab.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: KuralviTypography.caption.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
