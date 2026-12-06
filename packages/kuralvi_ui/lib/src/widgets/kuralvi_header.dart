import 'package:flutter/material.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';
import 'package:kuralvi_ui/src/widgets/read_aloud_button.dart';

/// Green-gradient app bar with optional drawer/back, bell badge, and read-aloud trigger.
class KuralviHeader extends StatelessWidget implements PreferredSizeWidget {
  const KuralviHeader({
    required this.title,
    this.titleWidget,
    this.centerTitle = false,
    this.extraBottomPadding = 0,
    this.showBack = false,
    this.showDrawer = false,
    this.showBell = false,
    this.hasUnreadNotifications = false,
    this.roundedBottom = false,
    this.onBackPressed,
    this.onMenuPressed,
    this.onBellPressed,
    this.onReadAloud,
    this.onTitleLongPress,
    this.readAloudSemanticLabel,
    this.extraActions = const <Widget>[],
    super.key,
  });

  final String title;
  final Widget? titleWidget;
  final bool centerTitle;
  final double extraBottomPadding;
  final bool showBack;
  final bool showDrawer;
  final bool showBell;
  final bool hasUnreadNotifications;
  final bool roundedBottom;
  final VoidCallback? onBackPressed;
  final VoidCallback? onMenuPressed;
  final VoidCallback? onBellPressed;
  final VoidCallback? onReadAloud;
  final VoidCallback? onTitleLongPress;
  final String? readAloudSemanticLabel;
  final List<Widget> extraActions;

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + 8 + extraBottomPadding);

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final radius = roundedBottom
        ? const BorderRadius.vertical(
            bottom: Radius.circular(KuralviSpacing.radiusHeaderBottom),
          )
        : BorderRadius.zero;

    Widget? leadingWidget;
    if (showDrawer) {
      leadingWidget = IconButton(
        tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
        onPressed: onMenuPressed ?? () => Scaffold.maybeOf(context)?.openDrawer(),
        icon: const Icon(Icons.menu_rounded, color: KuralviColors.onPrimary),
      );
    } else if (showBack) {
      leadingWidget = BackButton(
        color: KuralviColors.onPrimary,
        onPressed: onBackPressed ??
            () => Navigator.of(context).maybePop(),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: KuralviColors.headerGradient,
        borderRadius: radius,
        boxShadow: KuralviSpacing.cardShadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          bottom: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: kToolbarHeight + 8,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KuralviSpacing.s4,
                  ),
                  child: Row(
                    children: [
                      if (leadingWidget != null) ...[
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: KuralviSpacing.minTouchTarget,
                            minHeight: KuralviSpacing.minTouchTarget,
                          ),
                          child: leadingWidget,
                        ),
                      ] else
                        const SizedBox(width: KuralviSpacing.s12),
                      Expanded(
                        child: GestureDetector(
                          onLongPress: onTitleLongPress,
                          child: Align(
                            alignment: centerTitle
                                ? Alignment.center
                                : Alignment.centerLeft,
                            child: titleWidget ??
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: KuralviTypography.title.copyWith(
                                    color: KuralviColors.onPrimary,
                                  ),
                                ),
                          ),
                        ),
                      ),
                      ...extraActions,
                      if (showBell)
                        Semantics(
                          button: true,
                          label: l10n.m10Title,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minWidth: KuralviSpacing.minTouchTarget,
                              minHeight: KuralviSpacing.minTouchTarget,
                            ),
                            child: IconButton(
                              tooltip: l10n.m10Title,
                              onPressed: onBellPressed,
                              icon: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  const Icon(
                                    Icons.notifications_none_rounded,
                                    color: KuralviColors.onPrimary,
                                  ),
                                  if (hasUnreadNotifications)
                                    Positioned(
                                      right: -1,
                                      top: -1,
                                      child: Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: KuralviColors.danger,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: KuralviColors.primary,
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      if (onReadAloud != null)
                        ReadAloudButton(
                          onPressed: onReadAloud,
                          semanticLabel:
                              readAloudSemanticLabel ?? l10n.readAloud,
                          color: KuralviColors.onPrimary,
                        ),
                    ],
                  ),
                ),
              ),
              if (extraBottomPadding > 0) SizedBox(height: extraBottomPadding),
            ],
          ),
        ),
      ),
    );
  }
}
