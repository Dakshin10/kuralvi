import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/data/repositories/repositories.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

/// First-launch onboarding: two-step PageView (Language -> Who are you?).
class S01LanguageScreen extends ConsumerStatefulWidget {
  const S01LanguageScreen({this.startAtRole = false, super.key});

  /// Skips the language step (used after log out).
  final bool startAtRole;

  @override
  ConsumerState<S01LanguageScreen> createState() => _S01LanguageScreenState();
}

class _S01LanguageScreenState extends ConsumerState<S01LanguageScreen> {
  late final PageController _pageController = PageController(
    initialPage: widget.startAtRole ? 1 : 0,
  );
  // Preselect from the phone's language so Continue works at once.
  late String? _selectedLanguage = widget.startAtRole
      ? ref.read(localeProvider).languageCode
      : (WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'ta'
            ? 'ta'
            : 'en');
  late bool _onRoleStep = widget.startAtRole;
  bool _openingPicker = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!widget.startAtRole && _selectedLanguage != null) {
        ref.read(localeProvider.notifier).state = Locale(_selectedLanguage!);
      }
      unawaited(
        speakUiSummary(ref, 'Choose your language. மொழியைத் தேர்ந்தெடுங்கள்'),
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
    setState(() => _onRoleStep = true);
    await _pageController.animateToPage(
      1,
      duration: KuralviSpacing.motionDuration,
      curve: KuralviSpacing.motionCurve,
    );
  }

  Future<void> _goToStep1() async {
    setState(() => _onRoleStep = false);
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

      final isTa =
          (_selectedLanguage ?? ref.read(localeProvider).languageCode) == 'ta';
      final picked = await showModalBottomSheet<Member>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (ctx) => _ProfileSheet(
          candidates: candidates,
          role: role,
          isTa: isTa,
          groupLine: '${shg.name}, ${shg.village}',
        ),
      );

      if (picked == null || !mounted) return;
      final langCode =
          _selectedLanguage ?? ref.read(localeProvider).languageCode;
      final domainRole = role == MemberRole.leader ? Role.leader : Role.member;

      await ref
          .read(launchPreferencesStoreProvider)
          .save(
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
    } on Object catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open profile picker: $err')),
      );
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
      appBar: _onRoleStep
          ? AppBar(
              backgroundColor: KuralviColors.background,
              foregroundColor: KuralviColors.textPrimary,
              leading: IconButton(
                key: const Key('s01_back_to_lang_btn'),
                onPressed: _goToStep1,
                tooltip: isTa ? 'பின்னால்' : 'Back',
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            )
          : null,
      body: DecoratedBox(
        decoration: const BoxDecoration(),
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
    final continueLabel = isTa ? l10n.s01Continue : 'Continue';

    return ListView(
      padding: const EdgeInsets.all(KuralviSpacing.screenPadding),
      children: [
        const SizedBox(height: KuralviSpacing.s8),
        Center(
          child: Semantics(
            button: true,
            label: 'Kuralvi',
            child: GestureDetector(
              key: const Key('s01_logo_mark'),
              onTap: () => unawaited(
                speakUiSummary(ref, 'Kuralvi. உங்கள் குழு, உங்கள் குரல்'),
              ),
              child: Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: KuralviColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.graphic_eq_rounded,
                  size: 36,
                  color: KuralviColors.onPrimary,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: KuralviSpacing.s8),
        Text(
          'Kuralvi',
          textAlign: TextAlign.center,
          style: KuralviTypography.subtitle.copyWith(
            color: KuralviColors.primary,
          ),
        ),
        const SizedBox(height: KuralviSpacing.s16),
        Text(
          'மொழியைத் தேர்ந்தெடுங்கள்',
          style: KuralviTypography.display,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: KuralviSpacing.s4),
        const Text(
          'Choose your language',
          style: KuralviTypography.bodyMd,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: KuralviSpacing.s24),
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
        const SizedBox(height: KuralviSpacing.s16),
        FilledButton(
          key: const Key('s01_continue_btn'),
          onPressed: _selectedLanguage == null ? null : _goToStep2,
          child: Text(continueLabel),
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
        const SizedBox(height: KuralviSpacing.s12),
        Text(
          title,
          style: KuralviTypography.display,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: KuralviSpacing.s24),
        _RoleCards(
          stacked:
              MediaQuery.sizeOf(context).width < 360 ||
              MediaQuery.textScalerOf(context).scale(1) > 1.3,
          children: [
            _RoleChoiceCard(
              key: const Key('s01_role_leader_card'),
              icon: Icons.groups_rounded,
              title: leaderTitle,
              hint: leaderHint,
              onTap: () => unawaited(_openMemberPicker(MemberRole.leader)),
            ),
            _RoleChoiceCard(
              key: const Key('s01_role_member_card'),
              icon: Icons.person_rounded,
              title: memberTitle,
              hint: memberHint,
              onTap: () => unawaited(_openMemberPicker(MemberRole.member)),
            ),
          ],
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
                  Expanded(child: Text(label, style: KuralviTypography.title)),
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

/// Two role cards side by side; stacked on narrow screens or large text.
class _RoleCards extends StatelessWidget {
  const _RoleCards({required this.stacked, required this.children});

  final bool stacked;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (stacked) {
      return Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: KuralviSpacing.cardGap),
            children[i],
          ],
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: KuralviSpacing.cardGap),
            Expanded(child: children[i]),
          ],
        ],
      ),
    );
  }
}

class _RoleChoiceCard extends StatelessWidget {
  const _RoleChoiceCard({
    required this.icon,
    required this.title,
    required this.hint,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title. $hint',
      excludeSemantics: true,
      child: Material(
        color: KuralviColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
          side: const BorderSide(color: KuralviColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 160),
            child: Padding(
              padding: const EdgeInsets.all(KuralviSpacing.s16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 40, color: KuralviColors.primary),
                  const SizedBox(height: KuralviSpacing.s12),
                  Text(
                    title,
                    style: KuralviTypography.subtitle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: KuralviSpacing.s4),
                  Text(
                    hint,
                    style: KuralviTypography.bodyMd,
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

/// "Choose your name" sheet. One match -> one large row plus an explicit
/// "Continue as ..." button. More than 8 people -> searchable.
class _ProfileSheet extends StatefulWidget {
  const _ProfileSheet({
    required this.candidates,
    required this.role,
    required this.isTa,
    required this.groupLine,
  });

  final List<Member> candidates;
  final MemberRole role;
  final bool isTa;
  final String groupLine;

  @override
  State<_ProfileSheet> createState() => _ProfileSheetState();
}

class _ProfileSheetState extends State<_ProfileSheet> {
  String _query = '';

  String _roleLine(Member m) {
    if (m.role == MemberRole.leader) {
      return widget.isTa ? 'குழு தலைவி' : 'Group leader';
    }
    final skills = m.skills.join(', ');
    final base = widget.isTa ? 'உறுப்பினர்' : 'Member';
    return skills.isEmpty ? base : '$base, $skills';
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isTa
        ? 'உங்கள் பெயரைத் தேர்ந்தெடுங்கள்'
        : 'Choose your name';
    final q = _query.trim().toLowerCase();
    final shown = q.isEmpty
        ? widget.candidates
        : widget.candidates
              .where((m) => m.name.toLowerCase().contains(q))
              .toList(growable: false);
    final single = widget.candidates.length == 1
        ? widget.candidates.first
        : null;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                KuralviSpacing.s24,
                0,
                KuralviSpacing.s24,
                KuralviSpacing.s8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: KuralviTypography.title),
                  Text(widget.groupLine, style: KuralviTypography.bodyMd),
                ],
              ),
            ),
            if (widget.candidates.length > 8)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: KuralviSpacing.s16,
                  vertical: KuralviSpacing.s8,
                ),
                child: SearchBar(
                  key: const Key('s01_pick_search'),
                  hintText: widget.isTa ? 'பெயர் தேடுங்கள்' : 'Search name',
                  leading: const Icon(Icons.search_rounded),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(
                  vertical: KuralviSpacing.s8,
                ),
                itemCount: shown.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, indent: 72),
                itemBuilder: (ctx, index) {
                  final member = shown[index];
                  return ListTile(
                    key: Key('s01_pick_${member.id}'),
                    minTileHeight: single != null ? 80 : 64,
                    leading: MemberAvatar(
                      name: member.name,
                      size: single != null ? 56 : 44,
                    ),
                    title: Text(member.name, style: KuralviTypography.subtitle),
                    subtitle: Text(
                      _roleLine(member),
                      style: KuralviTypography.bodyMd,
                    ),
                    onTap: () => Navigator.of(ctx).pop(member),
                  );
                },
              ),
            ),
            if (single != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  KuralviSpacing.s24,
                  KuralviSpacing.s8,
                  KuralviSpacing.s24,
                  KuralviSpacing.s16,
                ),
                child: FilledButton(
                  key: const Key('s01_pick_continue'),
                  onPressed: () => Navigator.of(context).pop(single),
                  child: Text(
                    widget.isTa
                        ? '${single.name} ஆக தொடரவும்'
                        : 'Continue as ${single.name}',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
