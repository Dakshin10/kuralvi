import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// Placeholder screen for M2 route validation (`docs/11` §2-3).
class PlaceholderScreen extends ConsumerWidget {
  const PlaceholderScreen({
    required this.screenId,
    required this.title,
    this.subtitle,
    this.isTabRoot = false,
    this.isHomeTab = false,
    this.extraActions = const [],
    super.key,
  });

  final String screenId;
  final String title;
  final String? subtitle;
  final bool isTabRoot;
  final bool isHomeTab;
  final List<Widget> extraActions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(activeProfileProvider);

    return KuralviPageScaffold(
      title: '$screenId · $title',
      spokenSummary: '$title. ${subtitle ?? ''}',
      isTabRoot: isTabRoot,
      isHomeTab: isHomeTab,
      body: ListView(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        children: [
          Text(
            title,
            style: KuralviTypography.headline,
          ),
          const SizedBox(height: KuralviSpacing.s8),
          Text(
            'Screen $screenId · ${profile.name} (${profile.role.name})',
            style: KuralviTypography.body.copyWith(
              color: KuralviColors.textSecondary,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: KuralviSpacing.s12),
            Text(subtitle!, style: KuralviTypography.body),
          ],
          if (extraActions.isNotEmpty) ...[
            const SizedBox(height: KuralviSpacing.s20),
            ...extraActions,
          ],
        ],
      ),
    );
  }
}
