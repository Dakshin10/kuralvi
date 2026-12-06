import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/demo_config.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/data/repositories/repositories.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

/// First-launch onboarding: two-step PageView (Language -> Who are you?).
class S01LanguageScreen extends ConsumerStatefulWidget {
  const S01LanguageScreen({super.key});

  @override
  ConsumerState<S01LanguageScreen> createState() => _S01LanguageScreenState();
}

class _S01LanguageScreenState extends ConsumerState<S01LanguageScreen> {
  final PageController _pageController = PageController();
  String? _selectedLanguage;
  bool _openingPicker = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        speakUiSummary(
          ref,
          'Choose your language. மொழியைத் தேர்ந்தெடுங்கள்',
        ),
      );
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _speakLanguageName(String code) async {
    final text = code == 'ta' ? 'தமிழ்' : 'English';
    final locale = code == 'ta' ? 'ta-IN' : 'en-IN';
    ref.read(lastSpokenTextProvider.notifier).state = text;
    final slow = ref.read(appSettingsProvider).slowSpeech;
    await ref
        .read(ttsEngineProvider)
        .speak(text, locale: locale, speechRate: slow ? 0.35 : 0.5);
  }

  void _selectLanguage(String code) {
    setState(() => _selectedLanguage = code);
    ref.read(localeProvider.notifier).state = Locale(code);
    unawaited(_speakLanguageName(code));
  }

  Future<void> _goToStep2() async {
    if (_selectedLanguage == null) return;
    await _pageController.animateToPage(
      1,
      duration: KuralviSpacing.motionDuration,
      curve: KuralviSpacing.motionCurve,
    );
  }

  Future<void> _goToStep1() async {
    await _pageController.animateToPage(
      0,
      duration: KuralviSpacing.motionDuration,
      curve: KuralviSpacing.motionCurve,
    );
  }

  Future<void> _openMemberPicker(MemberRole role) async {
    if (_openingPicker) return;
    setState(() => _openingPicker = true);
    try {
      final repo = ref.read(kuralviRepositoryProvider);
      final shg = await repo.getShg();
      final members = await repo.getMembers();
      final candidates = members
          .where((m) => m.role == role)
          .toList(growable: false);
      if (!mounted) return;

      final isTa = (_selectedLanguage ??
              ref.read(localeProvider).languageCode) ==
          'ta';
      final sheetTitle = role == MemberRole.leader
          ? (isTa ? 'தலைவியைத் தேர்ந்தெடுக்கவும்' : 'Select Group Leader')
          : (isTa ? 'உங்கள் பெயரைத் தேர்ந்தெடுக்கவும்' : 'Select your profile');

      final picked = await showModalBottomSheet<Member>(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(KuralviSpacing.radiusSheet),
          ),
        ),
        builder: (ctx) {
          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(ctx).height * 0.68,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      KuralviSpacing.s20,
                      KuralviSpacing.s20,
                      KuralviSpacing.s20,
                      KuralviSpacing.s8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(sheetTitle, style: KuralviTypography.title),
                        const SizedBox(height: KuralviSpacing.s4),
                        Text(
                          '${shg.name} · ${shg.village}',
                          style: KuralviTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(
                        vertical: KuralviSpacing.s8,
                      ),
                      itemCount: candidates.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, index) {
                        final member = candidates[index];
                        return ListTile(
                          key: Key('s01_pick_${member.id}'),
                          minTileHeight: KuralviSpacing.minTouchTarget,
                          leading: MemberAvatar(name: member.name),
                          title: Text(
                            member.name,
                            style: KuralviTypography.subtitle,
                          ),
                          subtitle: Text(
                            member.skills.join(' · '),
                            style: KuralviTypography.caption,
                          ),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            color: KuralviColors.textSecondary,
                          ),
                          onTap: () => Navigator.of(ctx).pop(member),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );

      if (picked == null || !mounted) return;
      final langCode =
          _selectedLanguage ?? ref.read(localeProvider).languageCode;
      final domainRole = role == MemberRole.leader ? Role.leader : Role.member;

      await ref.read(launchPreferencesStoreProvider).save(
        LaunchPreferences(
          languageCode: langCode,
          role: domainRole,
          memberId: picked.id,
          memberName: picked.name,
          groupId: shg.id,
          groupName: shg.name,
        ),
      );
      if (!mounted) return;

      ref.read(localeProvider.notifier).state = Locale(langCode);
      ref.read(activeProfileProvider.notifier).state = ActiveProfile(
        id: picked.id,
        name: picked.name,
        role: domainRole,
        groupId: shg.id,
        groupName: shg.name,
      );
      context.go(role == MemberRole.leader ? '/l/home' : '/m/home');
    } finally {
      if (mounted) {
        setState(() => _openingPicker = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final isTa = _selectedLanguage == 'ta';

    return Scaffold(
      backgroundColor: KuralviColors.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.42],
            colors: [
              KuralviColors.primaryLight,
              KuralviColors.background,
            ],
          ),
        ),
        child: SafeArea(
          child: PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildLanguageStep(context, l10n, isTa: isTa),
              _buildRoleStep(context, isTa: isTa),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageStep(
    BuildContext context,
    KuralviLocalizations l10n, {
    required bool isTa,
  }) {
    final moreCaption = isTa
        ? 'மேலும் மொழிகள் விரைவில் (இந்தி, தெலுங்கு)'
        : 'More languages coming soon (Hindi, Telugu)';
    final continueLabel = isTa ? l10n.s01Continue : 'Continue';

    return ListView(
      padding: const EdgeInsets.all(KuralviSpacing.screenPadding),
      children: [
        const SizedBox(height: KuralviSpacing.s16),
        Center(
          child: GestureDetector(
            key: const Key('s01_logo_mark'),
            onLongPress: () => showKuralviDemoSheet(context, ref),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                VoiceOrb(
                  size: 76,
                  showLabel: false,
                  semanticLabel: 'Kuralvi',
                  onPressed: () => unawaited(
                    speakUiSummary(
                      ref,
                      'Kuralvi. உங்கள் குழு, உங்கள் குரல்',
                    ),
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s12),
                Text(
                  'Kuralvi',
                  style: KuralviTypography.display.copyWith(
                    color: KuralviColors.primary,
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s4),
                const Text(
                  'உங்கள் குழு, உங்கள் குரல் / Your group, your voice',
                  style: KuralviTypography.caption,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: KuralviSpacing.s24),
        const Text(
          'Choose your language / மொழியைத் தேர்ந்தெடுங்கள்',
          style: KuralviTypography.title,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: KuralviSpacing.s20),
        _LanguageCard(
          key: const Key('s01_lang_ta'),
          speakerKey: const Key('s01_speak_ta'),
          label: 'தமிழ்',
          selected: _selectedLanguage == 'ta',
          speakTooltip: 'தமிழ்',
          onTap: () => _selectLanguage('ta'),
          onSpeakTap: () => unawaited(_speakLanguageName('ta')),
        ),
        const SizedBox(height: KuralviSpacing.cardGap),
        _LanguageCard(
          key: const Key('s01_lang_en'),
          speakerKey: const Key('s01_speak_en'),
          label: 'English',
          selected: _selectedLanguage == 'en',
          speakTooltip: 'English',
          onTap: () => _selectLanguage('en'),
          onSpeakTap: () => unawaited(_speakLanguageName('en')),
        ),
        const SizedBox(height: KuralviSpacing.s12),
        Text(
          moreCaption,
          style: KuralviTypography.caption,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: KuralviSpacing.s24),
        PrimaryButton(
          key: const Key('s01_continue_btn'),
          label: continueLabel,
          icon: Icons.arrow_forward_rounded,
          onPressed: _selectedLanguage == null ? null : _goToStep2,
        ),
      ],
    );
  }

  Widget _buildRoleStep(BuildContext context, {required bool isTa}) {
    final title = isTa
        ? 'இந்த ஃபோனை யார் பயன்படுத்துகிறார்கள்?'
        : 'Who is using this phone?';
    final leaderTitle = isTa ? 'குழு தலைவி' : 'Group Leader';
    final leaderHint = isTa
        ? 'ஆர்டர் எடுத்து, வேலை பிரித்து, சம்பளம் கொடுங்கள்'
        : 'Take orders, assign work, pay members';
    final memberTitle = isTa ? 'உறுப்பினர்' : 'Member';
    final memberHint = isTa
        ? 'என் வேலை, முன்னேற்றம், சம்பளம் பாருங்கள்'
        : 'See my work, report progress, check earnings';

    return ListView(
      padding: const EdgeInsets.all(KuralviSpacing.screenPadding),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            key: const Key('s01_back_to_lang_btn'),
            onPressed: _goToStep1,
            tooltip: isTa ? 'பின்னால்' : 'Back',
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: KuralviColors.textPrimary,
            ),
            constraints: const BoxConstraints(
              minWidth: KuralviSpacing.minTouchTarget,
              minHeight: KuralviSpacing.minTouchTarget,
            ),
          ),
        ),
        const SizedBox(height: KuralviSpacing.s12),
        Text(
          title,
          style: KuralviTypography.title,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: KuralviSpacing.s24),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _RoleChoiceCard(
                  key: const Key('s01_role_leader_card'),
                  backgroundColor: KuralviColors.tintMint,
                  icon: Icons.groups_rounded,
                  title: leaderTitle,
                  hint: leaderHint,
                  onTap: () => unawaited(_openMemberPicker(MemberRole.leader)),
                ),
              ),
              const SizedBox(width: KuralviSpacing.cardGap),
              Expanded(
                child: _RoleChoiceCard(
                  key: const Key('s01_role_member_card'),
                  backgroundColor: KuralviColors.tintPeach,
                  icon: Icons.person_rounded,
                  title: memberTitle,
                  hint: memberHint,
                  onTap: () => unawaited(_openMemberPicker(MemberRole.member)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.speakerKey,
    required this.label,
    required this.selected,
    required this.speakTooltip,
    required this.onTap,
    required this.onSpeakTap,
    super.key,
  });

  final Key speakerKey;
  final String label;
  final bool selected;
  final String speakTooltip;
  final VoidCallback onTap;
  final VoidCallback onSpeakTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        boxShadow: KuralviSpacing.cardShadow,
      ),
      child: Material(
        color: selected ? KuralviColors.primaryLight : KuralviColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
          side: BorderSide(
            color: selected ? KuralviColors.primary : KuralviColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: KuralviSpacing.languageCardHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: KuralviSpacing.s16,
                vertical: KuralviSpacing.s12,
              ),
              child: Row(
                children: [
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: selected
                        ? KuralviColors.primary
                        : KuralviColors.textSecondary,
                  ),
                  const SizedBox(width: KuralviSpacing.s16),
                  Expanded(
                    child: Text(label, style: KuralviTypography.title),
                  ),
                  IconButton(
                    key: speakerKey,
                    onPressed: onSpeakTap,
                    tooltip: speakTooltip,
                    constraints: const BoxConstraints(
                      minWidth: KuralviSpacing.minTouchTarget,
                      minHeight: KuralviSpacing.minTouchTarget,
                    ),
                    icon: const Icon(
                      Icons.volume_up_rounded,
                      color: KuralviColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleChoiceCard extends StatelessWidget {
  const _RoleChoiceCard({
    required this.backgroundColor,
    required this.icon,
    required this.title,
    required this.hint,
    required this.onTap,
    super.key,
  });

  final Color backgroundColor;
  final IconData icon;
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        boxShadow: KuralviSpacing.cardShadow,
      ),
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
          side: const BorderSide(color: KuralviColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 196),
            child: Padding(
              padding: const EdgeInsets.all(KuralviSpacing.s16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: KuralviColors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: 30,
                      color: KuralviColors.primary,
                    ),
                  ),
                  const SizedBox(height: KuralviSpacing.s16),
                  Text(
                    title,
                    style: KuralviTypography.subtitle.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: KuralviSpacing.s8),
                  Text(
                    hint,
                    style: KuralviTypography.caption,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
