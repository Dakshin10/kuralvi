import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// S01 — Language selection screen (`docs/12` S01).
class S01LanguageScreen extends ConsumerWidget {
  const S01LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    final currentLocale = ref.watch(localeProvider);
    final syncState = ref.watch(syncStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: KuralviSpacing.s8),
            child: SyncStateIcon(state: syncState, showLabel: false),
          ),
          ReadAloudButton(
            onPressed: () {
              ref.read(lastSpokenTextProvider.notifier).state =
                  l10n.chooseLanguageTitle;
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(KuralviSpacing.s24),
          children: [
            const SizedBox(height: KuralviSpacing.s16),
            Center(
              child: Text(
                l10n.appTitle,
                style: KuralviTypography.moneyLg.copyWith(
                  color: KuralviColors.primary500,
                ),
              ),
            ),
            const SizedBox(height: KuralviSpacing.s16),
            Text(
              l10n.chooseLanguageTitle,
              style: KuralviTypography.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: KuralviSpacing.s24),
            _LanguageCard(
              label: l10n.languageTamil,
              selected: currentLocale.languageCode == 'ta',
              onTap: () {
                ref.read(localeProvider.notifier).state = const Locale('ta');
              },
            ),
            const SizedBox(height: KuralviSpacing.s16),
            _LanguageCard(
              label: l10n.languageEnglish,
              selected: currentLocale.languageCode == 'en',
              onTap: () {
                ref.read(localeProvider.notifier).state = const Locale('en');
              },
            ),
            const SizedBox(height: KuralviSpacing.s24),
            FilledButton(
              onPressed: () {
                ref.read(activeProfileProvider.notifier).state =
                    const ActiveProfile(
                  id: 'mem_meena',
                  name: 'Meena',
                  role: Role.member,
                );
                context.go('/m/home');
              },
              child: Text('${l10n.roleMember} →'),
            ),
            const SizedBox(height: KuralviSpacing.s12),
            OutlinedButton(
              onPressed: () {
                ref.read(activeProfileProvider.notifier).state =
                    const ActiveProfile(
                  id: 'mem_kavitha',
                  name: 'Kavitha',
                  role: Role.leader,
                );
                context.go('/l/home');
              },
              child: Text('${l10n.roleLeader} →'),
            ),
            if (kDebugMode) ...[
              const SizedBox(height: KuralviSpacing.s12),
              TextButton(
                onPressed: () => context.push('/debug/gallery'),
                child: Text(l10n.componentGalleryTitle),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: KuralviSpacing.languageCardHeight,
      ),
      child: Material(
        color: selected ? KuralviColors.primary50 : KuralviColors.surface,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        child: InkWell(
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: KuralviSpacing.s20,
              vertical: KuralviSpacing.s16,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
              border: Border.all(
                color: selected
                    ? KuralviColors.primary500
                    : KuralviColors.border,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: KuralviTypography.headline.copyWith(
                      color: selected
                          ? KuralviColors.primary700
                          : KuralviColors.textPrimary,
                    ),
                  ),
                ),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected
                      ? KuralviColors.primary500
                      : KuralviColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
