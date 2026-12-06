import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';

/// Full-screen green gradient info screen opened by tapping OfflineBanner.
class OfflineInfoScreen extends ConsumerWidget {
  const OfflineInfoScreen({super.key});

  static const List<String> _capabilitiesEn = [
    'Create and update orders',
    'Assign and track work',
    'Record production',
    'Calculate payments',
    'Use voice in Tamil (on-device)',
  ];

  static const List<String> _capabilitiesTa = [
    'ஆர்டர்களை உருவாக்கவும் புதுப்பிக்கவும்',
    'வேலை ஒதுக்கவும் கண்காணிக்கவும்',
    'உற்பத்தியைப் பதிவு செய்யவும்',
    'சம்பளம் கணக்கிடவும்',
    'தமிழில் குரலைப் பயன்படுத்தவும் (ஆஃப்லைன்)',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTa = ref.watch(localeProvider).languageCode == 'ta';
    final pendingAsync = ref.watch(pendingChangesCountProvider);
    final pendingCount = pendingAsync.valueOrNull ?? 0;
    final items = isTa ? _capabilitiesTa : _capabilitiesEn;

    final waitingText = pendingCount == 0
        ? (isTa ? 'மாற்றங்கள் காத்திருக்கவில்லை' : '0 changes waiting')
        : pendingCount == 1
        ? (isTa ? '1 மாற்றம் காத்திருக்கிறது' : '1 change waiting')
        : (isTa
              ? '$pendingCount மாற்றங்கள் காத்திருக்கின்றன'
              : '$pendingCount changes waiting');

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: KuralviColors.headerGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(KuralviSpacing.s24),
            child: Column(
              children: [
                const SizedBox(height: KuralviSpacing.s16),
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: KuralviColors.onPrimary.withValues(alpha: 0.14),
                    border: Border.all(
                      color: KuralviColors.onPrimary.withValues(alpha: 0.65),
                      width: 2.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.wifi_off_rounded,
                    size: 52,
                    color: KuralviColors.onPrimary,
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s24),
                Text(
                  isTa ? 'நீங்கள் ஆஃப்லைனில் உள்ளீர்கள்' : "You're offline",
                  style: KuralviTypography.display.copyWith(
                    color: KuralviColors.onPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: KuralviSpacing.s8),
                Text(
                  isTa
                      ? 'குரல்வி தொடர்ந்து வேலை செய்யும். நீங்களே செய்யலாம்:'
                      : 'Kuralvi keeps working. You can still:',
                  style: KuralviTypography.body.copyWith(
                    color: KuralviColors.primaryLight,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: KuralviSpacing.s20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(KuralviSpacing.s16),
                  decoration: BoxDecoration(
                    color: KuralviColors.onPrimary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(
                      KuralviSpacing.radiusCard,
                    ),
                    border: Border.all(
                      color: KuralviColors.onPrimary.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        if (i > 0) const SizedBox(height: KuralviSpacing.s12),
                        Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: const BoxDecoration(
                                color: KuralviColors.surface,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                size: 16,
                                color: KuralviColors.success,
                              ),
                            ),
                            const SizedBox(width: KuralviSpacing.s12),
                            Expanded(
                              child: Text(
                                items[i],
                                style: KuralviTypography.subtitle.copyWith(
                                  color: KuralviColors.onPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s20),
                Text(
                  isTa
                      ? 'இணையம் வந்ததும் உங்கள் தரவு தானாக ஒத்திசைக்கப்படும்.'
                      : 'Your data will sync automatically when '
                            'the internet is back.',
                  style: KuralviTypography.caption.copyWith(
                    color: KuralviColors.primaryLight,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: KuralviSpacing.s8),
                Container(
                  key: const Key('offline_info_waiting_count'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: KuralviSpacing.s12,
                    vertical: KuralviSpacing.s4,
                  ),
                  decoration: BoxDecoration(
                    color: KuralviColors.onPrimary.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(
                      KuralviSpacing.radiusPill,
                    ),
                  ),
                  child: Text(
                    waitingText,
                    style: KuralviTypography.label.copyWith(
                      color: KuralviColors.onPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s24),
                SizedBox(
                  width: double.infinity,
                  height: KuralviSpacing.primaryButtonHeight,
                  child: FilledButton(
                    key: const Key('offline_info_ok_btn'),
                    style: FilledButton.styleFrom(
                      backgroundColor: KuralviColors.surface,
                      foregroundColor: KuralviColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          KuralviSpacing.radiusButton,
                        ),
                      ),
                    ),
                    onPressed: () => context.pop(),
                    child: Text(isTa ? 'சரி' : 'OK'),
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
