import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// S01 — Language selection screen (`docs/12` S01).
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

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          Semantics(
            label: l10n.talkbackSyncStatus(l10n.syncSavedLocally),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: KuralviSpacing.s8,
              ),
              child: SyncStateIcon(state: syncState, showLabel: false),
            ),
          ),
          ReadAloudButton(
            semanticLabel: l10n.readAloud,
            onPressed: () {
              unawaited(speakUiSummary(ref, l10n.chooseLanguageTitle));
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(KuralviSpacing.s24),
          children: [
            const SizedBox(height: KuralviSpacing.s12),
            const Center(
              child: CircleAvatar(
                radius: 32,
                backgroundColor: KuralviColors.primary100,
                child: Icon(
                  Icons.graphic_eq_rounded,
                  color: KuralviColors.primary500,
                  size: 32,
                ),
              ),
            ),
            const SizedBox(height: KuralviSpacing.s12),
            Center(
              child: Text(
                l10n.appTitle,
                style: KuralviTypography.moneyLg.copyWith(
                  color: KuralviColors.primary500,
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
            FilledButton.icon(
              onPressed: _continueOnboarding,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(l10n.s01Continue),
            ),
            const SizedBox(height: KuralviSpacing.s12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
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
                    child: Text(l10n.roleMember),
                  ),
                ),
                const SizedBox(width: KuralviSpacing.s8),
                Expanded(
                  child: OutlinedButton(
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
                    child: Text(l10n.roleLeader),
                  ),
                ),
              ],
            ),
            if (kDebugMode) ...[
              const SizedBox(height: KuralviSpacing.s8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: KuralviSpacing.s8,
                children: [
                  TextButton(
                    onPressed: () => context.push('/debug/gallery'),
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
          constraints: const BoxConstraints(minHeight: 72),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: KuralviSpacing.s20,
              vertical: KuralviSpacing.s16,
            ),
            decoration: BoxDecoration(
              color: selected ? KuralviColors.primary50 : KuralviColors.surface,
              borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
              border: Border.all(
                color: selected
                    ? KuralviColors.primary500
                    : KuralviColors.border,
                width: selected ? 2.5 : 1,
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
                      ? KuralviColors.primary500
                      : KuralviColors.textSecondary,
                ),
                const SizedBox(width: KuralviSpacing.s16),
                Expanded(child: Text(label, style: KuralviTypography.headline)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
