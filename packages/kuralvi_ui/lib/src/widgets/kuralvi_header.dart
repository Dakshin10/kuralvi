import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';
import 'package:kuralvi_ui/src/widgets/read_aloud_button.dart';

/// Flat forest app bar (design v2): menu / back, title (+ optional second
/// line), numeric bell badge, read-aloud. The bar paints behind the status
/// bar, so scrolled content can never slide under the camera cut-out.
class KuralviHeader extends StatelessWidget implements PreferredSizeWidget {
  const KuralviHeader({
    required this.title,
    this.titleWidget,
    this.subtitle,
    this.backLabel,
    this.centerTitle = false,
    this.extraBottomPadding = 0,
    this.showBack = false,
    this.showDrawer = false,
    this.showBell = false,
    this.hasUnreadNotifications = false,
    this.unreadCount = 0,
    this.roundedBottom = false,
    this.isSpeaking = false,
    this.onBackPressed,
    this.onMenuPressed,
    this.onBellPressed,
    this.onReadAloud,
    this.onStopReadAloud,
    this.onTitleLongPress,
    this.readAloudSemanticLabel,
    this.extraActions = const <Widget>[],
    super.key,
  });

  final String title;
  final Widget? titleWidget;

  /// Second line under the title (caption, white 85%).
  final String? subtitle;

  /// When set, the back control is arrow + this word (for example "Home").
  final String? backLabel;
  final bool centerTitle;
  final double extraBottomPadding;
  final bool showBack;
  final bool showDrawer;
  final bool showBell;
  final bool hasUnreadNotifications;

  /// Numeric badge on the bell. 0 hides it.
  final int unreadCount;

  /// Kept for call-site compatibility; the bar is always flat now.
  final bool roundedBottom;
  final bool isSpeaking;
  final VoidCallback? onBackPressed;
  final VoidCallback? onMenuPressed;
  final VoidCallback? onBellPressed;
  final VoidCallback? onReadAloud;
  final VoidCallback? onStopReadAloud;
  final VoidCallback? onTitleLongPress;
  final String? readAloudSemanticLabel;

  /// Screen actions placed before read-aloud. Max 2 trailing actions total.
  final List<Widget> extraActions;

  static const double _toolbarHeight = kToolbarHeight + 8;

  @override
  Size get preferredSize =>
      Size.fromHeight(_toolbarHeight + extraBottomPadding);

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);

    Widget? leadingWidget;
    if (showDrawer) {
      leadingWidget = IconButton(
        tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
        onPressed:
            onMenuPressed ?? () => Scaffold.maybeOf(context)?.openDrawer(),
        icon: const Icon(Icons.menu_rounded, color: KuralviColors.onPrimary),
      );
    } else if (showBack) {
      leadingWidget = backLabel == null
          ? BackButton(
              color: KuralviColors.onPrimary,
              onPressed:
                  onBackPressed ?? () => Navigator.of(context).maybePop(),
            )
          : Padding(
              padding: const EdgeInsets.only(left: 8),
              child: InkWell(
                key: const Key('header_back_home'),
                borderRadius: BorderRadius.circular(20),
                onTap: onBackPressed ?? () => Navigator.of(context).maybePop(),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: KuralviSpacing.minTouchTarget,
                    minHeight: KuralviSpacing.minTouchTarget,
                  ),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: KuralviColors.onPrimary.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: KuralviColors.onPrimary.withValues(
                            alpha: 0.24,
                          ),
                        ),
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 108),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.arrow_back_rounded,
                                size: 18,
                                color: KuralviColors.onPrimary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                backLabel!,
                                maxLines: 1,
                                style: KuralviTypography.label.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  height: 1.1,
                                  color: KuralviColors.onPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
    }

    final titleText = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: KuralviTypography.title.copyWith(color: KuralviColors.onPrimary),
    );

    final titleColumn =
        titleWidget ??
        (subtitle == null
            ? titleText
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  titleText,
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KuralviTypography.caption.copyWith(
                      color: KuralviColors.onPrimarySoft,
                    ),
                  ),
                ],
              ));

    final badgeCount = unreadCount > 0 ? unreadCount : 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: KuralviColors.primary,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Material(
        color: KuralviColors.primary,
        child: SafeArea(
          bottom: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: _toolbarHeight,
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
                        if (showBack && backLabel != null)
                          const SizedBox(width: KuralviSpacing.s12),
                      ] else
                        const SizedBox(width: KuralviSpacing.s12),
                      Expanded(
                        child: GestureDetector(
                          onLongPress: onTitleLongPress,
                          child: Align(
                            alignment: centerTitle
                                ? Alignment.center
                                : Alignment.centerLeft,
                            // Scales down instead of clipping at large text.
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: centerTitle
                                  ? Alignment.center
                                  : Alignment.centerLeft,
                              child: titleColumn,
                            ),
                          ),
                        ),
                      ),
                      if (showBack && backLabel != null)
                        const SizedBox(width: KuralviSpacing.s8),
                      ...extraActions,
                      if (showBell)
                        Semantics(
                          button: true,
                          label: badgeCount > 0
                              ? '${l10n.m10Title}, $badgeCount'
                              : l10n.m10Title,
                          excludeSemantics: true,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minWidth: KuralviSpacing.minTouchTarget,
                              minHeight: KuralviSpacing.minTouchTarget,
                            ),
                            child: IconButton(
                              tooltip: l10n.m10Title,
                              onPressed: onBellPressed,
                              icon: Badge(
                                isLabelVisible: badgeCount > 0,
                                label: Text('$badgeCount'),
                                backgroundColor: KuralviColors.accent,
                                textColor: KuralviColors.textPrimary,
                                child: const Icon(
                                  Icons.notifications_none_rounded,
                                  color: KuralviColors.onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (onReadAloud != null)
                        ReadAloudButton(
                          onPressed: isSpeaking
                              ? (onStopReadAloud ?? onReadAloud)
                              : onReadAloud,
                          isSpeaking: isSpeaking,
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
