import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_drawer.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

String _syncStateWord(KuralviLocalizations l10n, SyncVisualState state) {
  return switch (state) {
    SyncVisualState.savedLocally => l10n.syncSavedLocally,
    SyncVisualState.queued => l10n.syncQueued,
    SyncVisualState.synced => l10n.syncSynced,
    SyncVisualState.delivered => l10n.syncDelivered,
  };
}

/// Exposes shell drawer key and bottom-nav height to descendant screens so
/// scrollable content always clears the centre mic FAB.
class KuralviShellScope extends InheritedWidget {
  const KuralviShellScope({
    required this.scaffoldKey,
    required this.navBarHeight,
    required this.isInsideShell,
    required super.child,
    super.key,
  });

  final GlobalKey<ScaffoldState>? scaffoldKey;
  final double navBarHeight;
  final bool isInsideShell;

  static KuralviShellScope? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<KuralviShellScope>();
  }

  static void openDrawer(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<KuralviShellScope>();
    final state = scope?.scaffoldKey?.currentState;
    if (state != null) {
      state.openDrawer();
      return;
    }
    Scaffold.maybeOf(context)?.openDrawer();
  }

  @override
  bool updateShouldNotify(covariant KuralviShellScope oldWidget) {
    return scaffoldKey != oldWidget.scaffoldKey ||
        navBarHeight != oldWidget.navBarHeight ||
        isInsideShell != oldWidget.isInsideShell;
  }
}

/// Standard screen padding with bottom clearance = nav height + 40 inside shell.
EdgeInsets kuralviScreenPadding(BuildContext context) {
  final scope = KuralviShellScope.of(context);
  final bottom = scope != null && scope.isInsideShell
      ? scope.navBarHeight + KuralviSpacing.s40
      : KuralviSpacing.s40;
  return EdgeInsets.fromLTRB(
    KuralviSpacing.screenPadding,
    KuralviSpacing.screenPadding,
    KuralviSpacing.screenPadding,
    bottom,
  );
}

/// Opens a PIN re-prompt bottom sheet before approvals, disputes, or switching
/// shared-phone profiles.
Future<bool> showPinRepromptSheet(
  BuildContext context,
  WidgetRef ref, {
  String? verifyForMemberId,
}) async {
  final l10n = KuralviLocalizations.of(context);
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(KuralviSpacing.radiusSheet),
      ),
    ),
    builder: (ctx) {
      String? errorText;
      var padKey = 0;
      return StatefulBuilder(
        builder: (innerCtx, setModalState) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(KuralviSpacing.s24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.m01Title, style: KuralviTypography.title),
                  const SizedBox(height: KuralviSpacing.s16),
                  PinPad(
                    key: ValueKey<int>(padKey),
                    errorText: errorText,
                    onSpokenCount: (msg) {
                      ref.read(lastSpokenTextProvider.notifier).state = msg;
                    },
                    onCompleted: (pin) async {
                      if (verifyForMemberId == null) {
                        Navigator.of(ctx).pop(true);
                        return;
                      }
                      final db = ref.read(appDbProvider);
                      final dbMember = await db.getMemberById(
                        verifyForMemberId,
                      );
                      if (dbMember == null) {
                        if (ctx.mounted) Navigator.of(ctx).pop(true);
                        return;
                      }
                      final res = await ref
                          .read(pinAuthServiceProvider)
                          .verifyMemberPin(
                            memberId: verifyForMemberId,
                            pin: pin,
                          );
                      if (!ctx.mounted) return;
                      if (res.ok) {
                        Navigator.of(ctx).pop(true);
                      } else {
                        final msg = res.locked
                            ? l10n.m01PinLocked(res.remainingSeconds)
                            : (res.errorMessage ?? l10n.micErrorRetry);
                        unawaited(speakUiSummary(ref, msg));
                        setModalState(() {
                          errorText = msg;
                          padKey += 1;
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
  return result ?? false;
}

/// Opens profile switcher modal sheet.
Future<void> showProfileSwitcherSheet(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = KuralviLocalizations.of(context);
  final active = ref.read(activeProfileProvider);
  final dbMembers = await ref
      .read(appDbProvider)
      .getMembersForGroup(active.groupId);
  if (!context.mounted) return;

  final profiles = dbMembers.isNotEmpty
      ? [
          for (final m in dbMembers)
            ActiveProfile(
              id: m.id,
              name: m.displayName,
              groupId: m.groupId,
              groupName: active.groupName,
              role: Role.values.firstWhere(
                (r) => r.name == m.role,
                orElse: () => Role.member,
              ),
              voiceNameAudioRef: m.voiceNameAudioRef,
            ),
        ]
      : const [
          ActiveProfile(id: 'mem_meena', name: 'Meena', role: Role.member),
          ActiveProfile(id: 'mem_revathi', name: 'Revathi', role: Role.member),
          ActiveProfile(id: 'mem_jaya', name: 'Jaya', role: Role.member),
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
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(KuralviSpacing.s20),
          children: [
            Text(l10n.switchProfile, style: KuralviTypography.title),
            const SizedBox(height: KuralviSpacing.s12),
            for (final p in profiles)
              ListTile(
                minTileHeight: KuralviSpacing.minTouchMember,
                leading: MemberAvatar(name: p.name),
                title: Text(p.name, style: KuralviTypography.body),
                subtitle: Text(p.role.name, style: KuralviTypography.caption),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  final ok = await showPinRepromptSheet(
                    context,
                    ref,
                    verifyForMemberId: p.id,
                  );
                  if (!ok || !context.mounted) return;
                  ref.read(activeProfileProvider.notifier).state = p;
                  ref.read(dataRevisionProvider.notifier).state += 1;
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

/// Shared scaffold enforcing [KuralviHeader], offline banner, TalkBack labels,
/// sync badge, and summary read-aloud trigger.
class KuralviPageScaffold extends ConsumerWidget {
  const KuralviPageScaffold({
    required this.title,
    required this.body,
    this.titleWidget,
    this.spokenSummary,
    this.isTabRoot = false,
    this.isHomeTab = false,
    this.showBell = false,
    this.hasUnreadNotifications = false,
    this.onBellPressed,
    this.onTitleLongPress,
    this.extraActions = const <Widget>[],
    super.key,
  });

  final String title;
  final Widget? titleWidget;
  final Widget body;
  final String? spokenSummary;
  final bool isTabRoot;
  final bool isHomeTab;
  final bool showBell;
  final bool hasUnreadNotifications;
  final VoidCallback? onBellPressed;
  final VoidCallback? onTitleLongPress;
  final List<Widget> extraActions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    final syncState = ref.watch(syncStateProvider);
    final isOnline = ref.watch(onlineConnectivityProvider);
    final insideShell = KuralviShellScope.of(context)?.isInsideShell ?? false;
    final homeRoute =
        (profile.role == Role.leader || profile.role == Role.operator)
        ? '/l/home'
        : '/m/home';
    final syncWord = _syncStateWord(l10n, syncState);

    return PopScope(
      canPop: !isTabRoot,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (isTabRoot && !isHomeTab) {
          context.go(homeRoute);
          return;
        }
        if (isHomeTab) {
          unawaited(speakUiSummary(ref, l10n.exitPrompt));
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
        drawer: isTabRoot && !insideShell ? const KuralviDrawer() : null,
        appBar: KuralviHeader(
          title: title,
          titleWidget: titleWidget,
          showDrawer: isTabRoot,
          showBack: !isTabRoot,
          roundedBottom: isHomeTab,
          showBell: showBell,
          hasUnreadNotifications: hasUnreadNotifications,
          onBellPressed: onBellPressed,
          onTitleLongPress: onTitleLongPress,
          onMenuPressed: () => KuralviShellScope.openDrawer(context),
          onBackPressed: () => Navigator.of(context).maybePop(),
          readAloudSemanticLabel: l10n.readAloud,
          onReadAloud: () {
            unawaited(speakUiSummary(ref, spokenSummary ?? title));
          },
          extraActions: [
            ...extraActions,
            Semantics(
              label: l10n.talkbackSyncStatus(syncWord),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: KuralviSpacing.s4,
                ),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: KuralviColors.surface,
                    shape: BoxShape.circle,
                  ),
                  child: SyncStateIcon(state: syncState, showLabel: false),
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            if (!isOnline)
              OfflineBanner(onTap: () => context.push('/offline')),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class MemberShell extends ConsumerStatefulWidget {
  const MemberShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<MemberShell> createState() => _MemberShellState();
}

class _MemberShellState extends ConsumerState<MemberShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final isTa = ref.watch(localeProvider).languageCode == 'ta';
    final currentIndex = widget.navigationShell.currentIndex;
    final uriPath = GoRouterState.of(context).uri.path;
    final hideCenterFab = currentIndex == 1 || uriPath.startsWith('/m/work');

    return _ShellFrame(
      scaffoldKey: _scaffoldKey,
      currentIndex: currentIndex,
      showCenterFab: !hideCenterFab,
      onTabSelected: (index) => widget.navigationShell.goBranch(
        index,
        initialLocation: index == currentIndex,
      ),
      onMicPressed: () => context.push('/m/speak?intent=report'),
      micTooltip: l10n.micTapToSpeak,
      destinations: [
        _NavTab(icon: Icons.home_rounded, label: l10n.navHome),
        _NavTab(
          icon: Icons.work_outline_rounded,
          label: isTa ? l10n.navWork : 'My Work',
        ),
        _NavTab(icon: Icons.currency_rupee_rounded, label: l10n.navEarnings),
        _NavTab(icon: Icons.chat_bubble_outline_rounded, label: l10n.m10Title),
      ],
      child: widget.navigationShell,
    );
  }
}

class LeaderShell extends ConsumerStatefulWidget {
  const LeaderShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<LeaderShell> createState() => _LeaderShellState();
}

class _LeaderShellState extends ConsumerState<LeaderShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final isTa = ref.watch(localeProvider).languageCode == 'ta';
    final role = ref.watch(activeProfileProvider).role;
    final isOperator = role == Role.operator;
    final currentIndex = widget.navigationShell.currentIndex;

    if (isOperator) {
      return _ShellFrame(
        scaffoldKey: _scaffoldKey,
        currentIndex: currentIndex,
        showCenterFab: true,
        onTabSelected: (index) {
          switch (index) {
            case 0:
              widget.navigationShell.goBranch(0, initialLocation: true);
            case 1:
              context.go('/l/group/assist');
            case 2:
              context.go('/l/sync');
            case 3:
              context.push('/settings');
          }
        },
        onMicPressed: () => context.push('/l/group/assist'),
        micTooltip: l10n.l13Title,
        destinations: [
          _NavTab(icon: Icons.home_rounded, label: l10n.navHome),
          _NavTab(icon: Icons.edit_note_rounded, label: l10n.navAssist),
          _NavTab(icon: Icons.sync_rounded, label: l10n.navSync),
          _NavTab(icon: Icons.settings_outlined, label: l10n.settingsTitle),
        ],
        child: widget.navigationShell,
      );
    }

    return _ShellFrame(
      scaffoldKey: _scaffoldKey,
      currentIndex: currentIndex,
      showCenterFab: true,
      onTabSelected: (index) => widget.navigationShell.goBranch(
        index,
        initialLocation: index == currentIndex,
      ),
      onMicPressed: () => context.push('/l/intake'),
      micTooltip: l10n.micTapToSpeak,
      destinations: [
        _NavTab(icon: Icons.home_rounded, label: l10n.navHome),
        _NavTab(icon: Icons.inventory_2_outlined, label: l10n.navOrders),
        _NavTab(
          icon: Icons.group_outlined,
          label: isTa ? 'உறுப்பினர்கள்' : 'Members',
        ),
        _NavTab(
          icon: Icons.payments_outlined,
          label: isTa ? 'பட்டுவாடா' : 'Payments',
        ),
      ],
      child: widget.navigationShell,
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
    required this.scaffoldKey,
    required this.currentIndex,
    required this.showCenterFab,
    required this.onTabSelected,
    required this.onMicPressed,
    required this.micTooltip,
    required this.destinations,
    required this.child,
  });

  final GlobalKey<ScaffoldState> scaffoldKey;
  final int currentIndex;
  final bool showCenterFab;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onMicPressed;
  final String micTooltip;
  final List<_NavTab> destinations;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    final navHeight = 64 + 18 * textScale;

    return Scaffold(
      key: scaffoldKey,
      drawer: const KuralviDrawer(),
      extendBody: true,
      body: KuralviShellScope(
        scaffoldKey: scaffoldKey,
        navBarHeight: navHeight,
        isInsideShell: true,
        child: child,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: showCenterFab
          ? VoiceOrb(
              size: KuralviSpacing.micFabSize,
              state: VoiceOrbState.idle,
              showLabel: false,
              semanticLabel: micTooltip,
              onPressed: onMicPressed,
            )
          : null,
      bottomNavigationBar: BottomAppBar(
        height: navHeight,
        padding: const EdgeInsets.symmetric(
          vertical: KuralviSpacing.s4,
          horizontal: KuralviSpacing.s8,
        ),
        color: KuralviColors.surface,
        elevation: 6,
        notchMargin: 8,
        shape: showCenterFab ? const CircularNotchedRectangle() : null,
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
            if (showCenterFab)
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
    final color = selected
        ? KuralviColors.primary
        : KuralviColors.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusInput),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: KuralviSpacing.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: KuralviSpacing.s4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(tab.icon, color: color, size: 22),
                const SizedBox(height: 2),
                Flexible(
                  child: Text(
                    tab.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KuralviTypography.caption.copyWith(
                      color: color,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
