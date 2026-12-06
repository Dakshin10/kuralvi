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

/// Caps the text scale for single-line controls (segmented buttons, dropdown
/// fields) that cannot wrap, so they never overflow at 200% font size.
class ClampedTextScale extends StatelessWidget {
  const ClampedTextScale({required this.child, this.max = 1.3, super.key});

  final Widget child;
  final double max;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        textScaler: media.textScaler.clamp(maxScaleFactor: max),
      ),
      child: child,
    );
  }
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

/// Standard screen padding. Inside the shell the bottom clearance is the
/// system inset + bottom bar height + 24 (`navBarHeight` already includes the
/// system inset), so the last row always scrolls clear of the mic.
EdgeInsets kuralviScreenPadding(BuildContext context) {
  final scope = KuralviShellScope.of(context);
  final bottom = scope != null && scope.isInsideShell
      ? scope.navBarHeight + KuralviSpacing.s24
      : MediaQuery.paddingOf(context).bottom + KuralviSpacing.s24;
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
    useRootNavigator: true,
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

/// Clears the saved role and returns to the role screen.
Future<void> logOutToRoleScreen(BuildContext context, WidgetRef ref) async {
  await ref.read(launchPreferencesStoreProvider).clear();
  ref.read(dataRevisionProvider.notifier).state += 1;
  if (!context.mounted) return;
  context.go('/s01?step=role');
}

/// Shared scaffold enforcing [KuralviHeader], offline banner, TalkBack labels
/// and the summary read-aloud trigger. Sync state lives in the drawer status
/// card, not in the header.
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
    this.unreadCount = 0,
    this.onBellPressed,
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
  final int unreadCount;
  final VoidCallback? onBellPressed;
  final List<Widget> extraActions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    final isOnline = ref.watch(onlineConnectivityProvider);
    final isSpeaking = ref.watch(uiSpeakingProvider);
    final insideShell = KuralviShellScope.of(context)?.isInsideShell ?? false;
    final homeRoute =
        (profile.role == Role.leader || profile.role == Role.operator)
        ? '/l/home'
        : '/m/home';

    return PopScope(
      // Home leaves the app with no dialog; other tab roots return to Home;
      // pushed screens pop normally.
      canPop: !isTabRoot || isHomeTab,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (isTabRoot && !isHomeTab) context.go(homeRoute);
      },
      child: Scaffold(
        drawer: isTabRoot && !insideShell ? const KuralviDrawer() : null,
        appBar: KuralviHeader(
          title: title,
          titleWidget: titleWidget,
          showDrawer: isTabRoot,
          showBack: !isTabRoot,
          showBell: showBell,
          hasUnreadNotifications: hasUnreadNotifications,
          unreadCount: unreadCount,
          onBellPressed: onBellPressed,
          onMenuPressed: () => KuralviShellScope.openDrawer(context),
          onBackPressed: () => Navigator.of(context).maybePop(),
          readAloudSemanticLabel: l10n.readAloud,
          isSpeaking: isSpeaking,
          onReadAloud: () {
            unawaited(speakUiSummary(ref, spokenSummary ?? title));
          },
          onStopReadAloud: () => unawaited(stopUiSpeech(ref)),
          extraActions: extraActions,
        ),
        body: Column(
          children: [
            if (!isOnline) OfflineBanner(onTap: () => context.push('/offline')),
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
    final hideCenterFab = RegExp(r'^/m/work/.+').hasMatch(uriPath);

    return _ShellFrame(
      scaffoldKey: _scaffoldKey,
      currentIndex: currentIndex,
      showCenterFab: !hideCenterFab,
      onTabSelected: (index) => widget.navigationShell.goBranch(
        index,
        initialLocation: index == currentIndex,
      ),
      onMicPressed: () => context.push('/m/work/report'),
      micTooltip: l10n.micTapToSpeak,
      micLabel: isTa ? 'பேசு' : 'Speak',
      destinations: [
        _NavTab(
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          label: l10n.navHome,
        ),
        _NavTab(
          icon: Icons.work_outline_rounded,
          selectedIcon: Icons.work_rounded,
          label: isTa ? l10n.navWork : 'My Work',
        ),
        _NavTab(
          icon: Icons.currency_rupee_rounded,
          selectedIcon: Icons.currency_rupee_rounded,
          label: l10n.navEarnings,
        ),
        _NavTab(
          icon: Icons.chat_bubble_outline_rounded,
          selectedIcon: Icons.chat_bubble_rounded,
          label: l10n.m10Title,
        ),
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
        micLabel: isTa ? 'பேசு' : 'Speak',
        destinations: [
          _NavTab(
            icon: Icons.home_outlined,
            selectedIcon: Icons.home_rounded,
            label: l10n.navHome,
          ),
          _NavTab(
            icon: Icons.edit_note_rounded,
            selectedIcon: Icons.edit_note_rounded,
            label: l10n.navAssist,
          ),
          _NavTab(
            icon: Icons.sync_rounded,
            selectedIcon: Icons.sync_rounded,
            label: l10n.navSync,
          ),
          _NavTab(
            icon: Icons.settings_outlined,
            selectedIcon: Icons.settings_rounded,
            label: l10n.settingsTitle,
          ),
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
      micLabel: isTa ? 'பேசு' : 'Speak',
      destinations: [
        _NavTab(
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          label: l10n.navHome,
        ),
        _NavTab(
          icon: Icons.inventory_2_outlined,
          selectedIcon: Icons.inventory_2_rounded,
          label: l10n.navOrders,
        ),
        _NavTab(
          icon: Icons.group_outlined,
          selectedIcon: Icons.group_rounded,
          label: isTa ? 'உறுப்பினர்கள்' : 'Members',
        ),
        _NavTab(
          icon: Icons.payments_outlined,
          selectedIcon: Icons.payments_rounded,
          label: isTa ? 'பட்டுவாடா' : 'Payments',
        ),
      ],
      child: widget.navigationShell,
    );
  }
}

final class _NavTab {
  const _NavTab({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Height of the bottom bar above the system inset.
const double _kBottomBarHeight = 72;

/// Diameter of the centre docked voice FAB inside the bottom bar.
const double _kNavFabSize = 56;

class _ShellFrame extends StatelessWidget {
  const _ShellFrame({
    required this.scaffoldKey,
    required this.currentIndex,
    required this.showCenterFab,
    required this.onTabSelected,
    required this.onMicPressed,
    required this.micTooltip,
    required this.micLabel,
    required this.destinations,
    required this.child,
  });

  final GlobalKey<ScaffoldState> scaffoldKey;
  final int currentIndex;
  final bool showCenterFab;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onMicPressed;
  final String micTooltip;
  final String micLabel;
  final List<_NavTab> destinations;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    // Keep bar labels readable but inside the fixed bar at large font scales.
    final barScaler = MediaQuery.textScalerOf(
      context,
    ).clamp(maxScaleFactor: 1.3);

    return Scaffold(
      key: scaffoldKey,
      drawer: const KuralviDrawer(),
      extendBody: true,
      body: KuralviShellScope(
        scaffoldKey: scaffoldKey,
        navBarHeight: _kBottomBarHeight + bottomInset,
        isInsideShell: true,
        child: child,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: showCenterFab
          ? VoiceOrb(
              size: _kNavFabSize,
              showLabel: false,
              semanticLabel: micTooltip,
              onPressed: onMicPressed,
            )
          : null,
      bottomNavigationBar: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: barScaler),
        child: BottomAppBar(
          height: _kBottomBarHeight + bottomInset,
          padding: const EdgeInsets.symmetric(horizontal: KuralviSpacing.s8),
          color: KuralviColors.surface,
          surfaceTintColor: KuralviColors.transparent,
          shadowColor: KuralviColors.sheetShadowColor,
          elevation: 4,
          notchMargin: 5,
          shape: showCenterFab ? const CircularNotchedRectangle() : null,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < 2; i++)
                Expanded(
                  child: _TabItem(
                    tab: destinations[i],
                    index: i,
                    total: destinations.length,
                    selected: currentIndex == i,
                    onTap: () => onTabSelected(i),
                  ),
                ),
              if (showCenterFab)
                SizedBox(
                  width: _kNavFabSize + KuralviSpacing.s16,
                  child: InkWell(
                    onTap: onMicPressed,
                    borderRadius: BorderRadius.circular(
                      KuralviSpacing.radiusInput,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: KuralviSpacing.s8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            micLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: KuralviTypography.labelSm.copyWith(
                              color: KuralviColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              for (var i = 2; i < 4; i++)
                Expanded(
                  child: _TabItem(
                    tab: destinations[i],
                    index: i,
                    total: destinations.length,
                    selected: currentIndex == i,
                    onTap: () => onTabSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Material 3 NavigationDestination behaviour: icon above an always-visible
/// label, outlined icon when unselected, filled icon plus a 64x32 pill
/// indicator when selected. The whole destination is one 48dp+ tap target.
class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.tab,
    required this.index,
    required this.total,
    required this.selected,
    required this.onTap,
  });

  final _NavTab tab;
  final int index;
  final int total;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? KuralviColors.primary
        : KuralviColors.textSecondary;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return Semantics(
      button: true,
      selected: selected,
      label: '${tab.label}, tab ${index + 1} of $total',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusInput),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: KuralviSpacing.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.only(
              top: KuralviSpacing.s8,
              bottom: KuralviSpacing.s8,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AnimatedContainer(
                  duration: reduce ? Duration.zero : KuralviSpacing.motionShort,
                  curve: KuralviSpacing.motionCurve,
                  width: 56,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? KuralviColors.primaryLight
                        : KuralviColors.transparent,
                    borderRadius: BorderRadius.circular(
                      KuralviSpacing.radiusPill,
                    ),
                  ),
                  child: Icon(
                    selected ? tab.selectedIcon : tab.icon,
                    color: color,
                    size: 22,
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s4),
                Text(
                  tab.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: KuralviTypography.labelSm.copyWith(
                    color: selected
                        ? KuralviColors.textPrimary
                        : KuralviColors.textSecondary,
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
