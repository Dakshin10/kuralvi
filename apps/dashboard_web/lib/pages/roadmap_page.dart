import 'package:flutter/material.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// Labelled "Coming soon — shown for vision" placeholder (`docs/11` §6).
class RoadmapModulePage extends StatelessWidget {
  const RoadmapModulePage({
    required this.title,
    required this.description,
    super.key,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(KuralviSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: KuralviTypography.headline),
          const SizedBox(height: KuralviSpacing.s16),
          RoadmapBanner(
            title: '$title — Coming soon (shown for vision)',
            subtitle: description,
          ),
        ],
      ),
    );
  }
}
