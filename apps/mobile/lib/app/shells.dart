import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

String _syncStateWord(KuralviLocalizations l10n, SyncVisualState state) {
  return switch (state) {
    SyncVisualState.savedLocally => l10n.syncSavedLocally,
    SyncVisualState.queued => l10n.syncQueued,
    SyncVisualState.synced => l10n.syncSynced,
    SyncVisualState.delivered => l10n.syncDelivered,
  };
}

/// Opens a PIN re-prompt bottom sheet before approvals, disputes, or switching
/// shared-phone profiles (`docs/11` §1, `docs/16` §2).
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

/// Opens profile switcher modal sheet (`docs/11` §1, `docs/12` M01).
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
                leading: CircleAvatar(
                  backgroundColor: KuralviColors.primary100,
                  child: Text(
                    p.name.isEmpty ? '?' : p.name.substring(0, 1),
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

/// Shared scaffold enforcing AppBar contract across all screens (`docs/11` §1,
/// `docs/12`): profile avatar on root, Tamil TalkBack labels, worst pending
/// sync badge, and summary `ReadAloudButton`.
class KuralviPageScaffold extends ConsumerWidget {
  const KuralviPageScaffold({
    required this.title,
    required this.body,
    this.spokenSummary,
    this.isTabRoot = false,
    this.isHomeTab = false,
    this.extraActions = const <Widget>[],
    super.key,
  });

  final String title;
  final Widget body;
  final String? spokenSummary;
  final bool isTabRoot;
  final bool isHomeTab;
  final List<Widget> extraActions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    final syncState = ref.watch(syncStateProvider);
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
        appBar: AppBar(
          leading: isTabRoot
              ? Semantics(
                  button: true,
                  label: '${l10n.switchProfile} (${profile.name})',
                  child: IconButton(
                    tooltip: l10n.switchProfile,
                    onPressed: () => showProfileSwitcherSheet(context, ref),
                    icon: CircleAvatar(
                      backgroundColor: KuralviColors.primary100,
                      child: Text(
                        profile.name.isEmpty
                            ? '?'
                            : profile.name.substring(0, 1),
                        style: KuralviTypography.body.copyWith(
                          color: KuralviColors.primary700,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                )
              : null,
          title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            ...extraActions,
            Semantics(
              label: l10n.talkbackSyncStatus(syncWord),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: KuralviSpacing.s4,
                ),
                child: SyncStateIcon(state: syncState, showLabel: false),
              ),
            ),
            ReadAloudButton(
              semanticLabel: l10n.readAloud,
              onPressed: () {
                unawaited(speakUiSummary(ref, spokenSummary ?? title));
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
      onMicPressed: () => context.push('/m/speak?intent=report'),
      micTooltip: l10n.micTapToSpeak,
      destinations: [
        _NavTab(icon: Icons.home_rounded, label: l10n.navHome),
        _NavTab(icon: Icons.work_outline_rounded, label: l10n.navWork),
        _NavTab(icon: Icons.currency_rupee_rounded, label: l10n.navEarnings),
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
    final role = ref.watch(activeProfileProvider).role;
    final isOperator = role == Role.operator;

    if (isOperator) {
      return _ShellFrame(
        currentIndex: navigationShell.currentIndex,
        onTabSelected: (index) {
          switch (index) {
            case 0:
              navigationShell.goBranch(0, initialLocation: true);
            case 1:
              context.go('/l/group/assist');
            case 2:
              context.go('/l/sync');
            case 3:
              navigationShell.goBranch(3, initialLocation: true);
          }
        },
        onMicPressed: () => context.push('/l/group/assist'),
        micTooltip: l10n.l13Title,
        destinations: [
          _NavTab(icon: Icons.home_rounded, label: l10n.navHome),
          _NavTab(icon: Icons.edit_note_rounded, label: l10n.navAssist),
          _NavTab(icon: Icons.sync_rounded, label: l10n.navSync),
          _NavTab(icon: Icons.menu_rounded, label: l10n.navMore),
        ],
        child: navigationShell,
      );
    }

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
    final textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    return Scaffold(
      body: child,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: MicButton(
        size: KuralviSpacing.micFabSize,
        semanticLabel: micTooltip,
        onPressed: onMicPressed,
      ),
      bottomNavigationBar: BottomAppBar(
        height: 64 + 20 * textScale,
        padding: const EdgeInsets.symmetric(
          vertical: KuralviSpacing.s8,
          horizontal: KuralviSpacing.s12,
        ),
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
    final color = selected
        ? KuralviColors.primary500
        : KuralviColors.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusChip),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: KuralviSpacing.minTouchMember,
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
