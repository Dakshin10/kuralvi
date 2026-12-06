import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/demo_config.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

/// Language selection screen.
class S01LanguageScreen extends ConsumerStatefulWidget {
  const S01LanguageScreen({super.key});

  @override
  ConsumerState<S01LanguageScreen> createState() => _S01LanguageScreenState();
}

class _S01LanguageScreenState extends ConsumerState<S01LanguageScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final l10n = KuralviLocalizations.of(context);
      unawaited(speakUiSummary(ref, l10n.chooseLanguageTitle));
    });
  }

  Future<void> _continueOnboarding() async {
    final groups = await ref.read(appDbProvider).getAllGroups();
    if (!mounted) return;
    if (groups.isNotEmpty) {
      context.go('/m01');
    } else {
      context.go('/s02');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final currentLocale = ref.watch(localeProvider);
    final syncState = ref.watch(syncStateProvider);
    final demoMode = ref.watch(demoModeProvider);

    return Scaffold(
      appBar: KuralviHeader(
        title: l10n.appTitle,
        roundedBottom: true,
        onTitleLongPress: () => showKuralviDemoSheet(context, ref),
        onReadAloud: () => unawaited(speakUiSummary(ref, l10n.chooseLanguageTitle)),
        readAloudSemanticLabel: l10n.readAloud,
        extraActions: [
          Semantics(
            label: l10n.talkbackSyncStatus(l10n.syncSavedLocally),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: KuralviSpacing.s4),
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
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(KuralviSpacing.s24),
          children: [
            const SizedBox(height: KuralviSpacing.s12),
            Center(
              child: GestureDetector(
                onLongPress: () => showKuralviDemoSheet(context, ref),
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: KuralviColors.primaryLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.graphic_eq_rounded,
                    color: KuralviColors.primary,
                    size: 36,
                  ),
                ),
              ),
            ),
            const SizedBox(height: KuralviSpacing.s12),
            Center(
              child: GestureDetector(
                onLongPress: () => showKuralviDemoSheet(context, ref),
                child: Text(
                  l10n.appTitle,
                  style: KuralviTypography.display.copyWith(
                    color: KuralviColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: KuralviSpacing.s12),
            Text(
              l10n.chooseLanguageTitle,
              style: KuralviTypography.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: KuralviSpacing.s20),
            _LanguageCard(
              label: l10n.languageTamil,
              selected: currentLocale.languageCode == 'ta',
              onTap: () {
                ref.read(localeProvider.notifier).state = const Locale('ta');
                unawaited(speakUiSummary(ref, 'தமிழ் தேர்வு செய்யப்பட்டது'));
              },
            ),
            const SizedBox(height: KuralviSpacing.s12),
            _LanguageCard(
              label: l10n.languageEnglish,
              selected: currentLocale.languageCode == 'en',
              onTap: () {
                ref.read(localeProvider.notifier).state = const Locale('en');
                unawaited(speakUiSummary(ref, 'English selected'));
              },
            ),
            const SizedBox(height: KuralviSpacing.s12),
            Text(
              l10n.s01MoreLanguagesComing,
              style: KuralviTypography.caption,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: KuralviSpacing.s24),
            PrimaryButton(
              onPressed: _continueOnboarding,
              icon: Icons.arrow_forward_rounded,
              label: l10n.s01Continue,
            ),
            const SizedBox(height: KuralviSpacing.s12),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    onPressed: () {
                      ref
                          .read(activeProfileProvider.notifier)
                          .state = const ActiveProfile(
                        id: 'mem_meena',
                        name: 'Meena',
                        role: Role.member,
                      );
                      context.go('/m/home');
                    },
                    label: l10n.roleMember,
                  ),
                ),
                const SizedBox(width: KuralviSpacing.s12),
                Expanded(
                  child: SecondaryButton(
                    onPressed: () {
                      ref
                          .read(activeProfileProvider.notifier)
                          .state = const ActiveProfile(
                        id: 'mem_kavitha',
                        name: 'Kavitha',
                        role: Role.leader,
                      );
                      context.go('/l/home');
                    },
                    label: l10n.roleLeader,
                  ),
                ),
              ],
            ),
            if (demoMode) ...[
              const SizedBox(height: KuralviSpacing.s12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: KuralviSpacing.s8,
                children: [
                  TextButton(
                    onPressed: () => context.push('/gallery'),
                    child: Text(l10n.componentGalleryTitle),
                  ),
                  TextButton(
                    onPressed: () => context.push('/debug/sim'),
                    child: const Text('Demo Sim'),
                  ),
                ],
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
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: KuralviSpacing.languageCardHeight,
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: KuralviSpacing.s20,
              vertical: KuralviSpacing.s16,
            ),
            decoration: BoxDecoration(
              color: selected
                  ? KuralviColors.primaryLight
                  : KuralviColors.surface,
              borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
              border: Border.all(
                color: selected ? KuralviColors.primary : KuralviColors.border,
                width: selected ? 2 : 1,
              ),
              boxShadow: KuralviSpacing.cardShadow,
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected
                      ? KuralviColors.primary
                      : KuralviColors.textSecondary,
                ),
                const SizedBox(width: KuralviSpacing.s16),
                Expanded(child: Text(label, style: KuralviTypography.title)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
