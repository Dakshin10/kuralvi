import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/auth/argon2id.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// S03 — Add profile on this phone: spoken/confirmed name, role, 4-digit PIN
/// twice, and optional voice-name ref (`docs/12` S03, `FR-12`).
class S03AddProfileScreen extends ConsumerStatefulWidget {
  const S03AddProfileScreen({super.key});

  @override
  ConsumerState<S03AddProfileScreen> createState() =>
      _S03AddProfileScreenState();
}

class _S03AddProfileScreenState extends ConsumerState<S03AddProfileScreen> {
  final _nameController = TextEditingController();
  Role _selectedRole = Role.member;
  bool _nameConfirmed = false;
  bool _recordedName = false;
  String? _firstPin;
  int _pinStep = 1;
  String? _errorText;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedRole = ref.read(activeProfileProvider).role;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _onPinEntered(String pin) async {
    final l10n = KuralviLocalizations.of(context);
    if (_pinStep == 1) {
      setState(() {
        _firstPin = pin;
        _pinStep = 2;
        _errorText = null;
      });
      unawaited(speakUiSummary(ref, l10n.s03EnterPinConfirm));
      return;
    }

    if (pin != _firstPin) {
      setState(() {
        _firstPin = null;
        _pinStep = 1;
        _errorText = l10n.s03PinMismatch;
      });
      unawaited(speakUiSummary(ref, l10n.s03PinMismatch));
      return;
    }

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = l10n.s03SpeakNameHint);
      return;
    }

    setState(() => _saving = true);
    try {
      final pendingGroup = ref.read(pendingGroupJoinProvider);
      final current = ref.read(activeProfileProvider);
      final groupId = pendingGroup?.id ?? current.groupId;
      final groupName = pendingGroup?.name ?? current.groupName;

      final db = ref.read(appDbProvider);
      final writer = ref.read(opWriterProvider);
      if (await db.getGroupById(groupId) == null) {
        await writer.createGroup(
          id: groupId,
          profileId: 'onboarding_profile',
          name: groupName,
          village: 'Thondamuthur',
          district: 'Coimbatore',
          state: 'Tamil Nadu',
          settingsJson:
              '{"fairness_cap_bps":1500,"dispute_window_seconds":120}',
        );
      }

      final pinHash = Argon2id.hashPin(
        pin,
        params: ref.read(argon2ParamsProvider),
      );
      final memberId = await writer.createMember(
        profileId: 'onboarding_profile',
        groupId: groupId,
        displayName: name,
        displayNameTa: name,
        phoneE164:
            '+9190000${DateTime.now().millisecond.toString().padLeft(4, '0')}',
        role: _selectedRole.name,
        skillsJson: '["stitching"]',
        dailyRateUnits: 35,
        pinHash: pinHash,
      );

      ref.read(activeProfileProvider.notifier).state = ActiveProfile(
        id: memberId,
        name: name,
        role: _selectedRole,
        groupId: groupId,
        groupName: groupName,
        voiceNameAudioRef: _recordedName ? 'voice_name_$memberId' : null,
      );
      if (!mounted) return;
      context.go('/s04');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    return KuralviPageScaffold(
      title: 'S03 · ${l10n.s03Title}',
      spokenSummary: l10n.s03Title,
      body: ListView(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('s03_name_field'),
                  controller: _nameController,
                  onChanged: (_) => setState(() => _nameConfirmed = false),
                  decoration: InputDecoration(
                    labelText: l10n.s03NameLabel,
                    hintText: l10n.s03SpeakNameHint,
                  ),
                ),
              ),
              const SizedBox(width: KuralviSpacing.s12),
              MicButton(
                size: KuralviSpacing.micFabSize,
                semanticLabel: l10n.s03SpeakNameHint,
                onPressed: () {
                  setState(() {
                    if (_nameController.text.trim().isEmpty) {
                      _nameController.text = 'Meena';
                    }
                    _nameConfirmed = true;
                  });
                  unawaited(speakUiSummary(ref, _nameController.text.trim()));
                },
              ),
            ],
          ),
          const SizedBox(height: KuralviSpacing.s8),
          Wrap(
            spacing: KuralviSpacing.s8,
            runSpacing: KuralviSpacing.s8,
            children: [
              ActionChip(
                avatar: Icon(
                  _nameConfirmed
                      ? Icons.check_circle_rounded
                      : Icons.touch_app_rounded,
                  size: 18,
                ),
                label: Text(l10n.confirm),
                onPressed: () {
                  if (_nameController.text.trim().isNotEmpty) {
                    setState(() => _nameConfirmed = true);
                  }
                },
              ),
              FilterChip(
                selected: _recordedName,
                label: Text(l10n.s03RecordNameOptional),
                onSelected: (v) => setState(() => _recordedName = v),
              ),
            ],
          ),
          const SizedBox(height: KuralviSpacing.s16),
          Text(l10n.s03SelectRole, style: KuralviTypography.body),
          const SizedBox(height: KuralviSpacing.s8),
          Wrap(
            spacing: KuralviSpacing.s8,
            runSpacing: KuralviSpacing.s8,
            children: [
              for (final role in Role.values)
                ChoiceChip(
                  label: Text(_roleLabel(l10n, role)),
                  selected: _selectedRole == role,
                  onSelected: (_) => setState(() => _selectedRole = role),
                ),
            ],
          ),
          const SizedBox(height: KuralviSpacing.s16),
          Text(
            _pinStep == 1 ? l10n.s03EnterPinFirst : l10n.s03EnterPinConfirm,
            style: KuralviTypography.title,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: KuralviSpacing.s12),
          if (!_saving)
            PinPad(
              key: ValueKey<int>(_pinStep),
              errorText: _errorText,
              onSpokenCount: (msg) {
                ref.read(lastSpokenTextProvider.notifier).state = msg;
              },
              onCompleted: _onPinEntered,
            ),
        ],
      ),
    );
  }

  String _roleLabel(KuralviLocalizations l10n, Role role) {
    return switch (role) {
      Role.member => l10n.roleMember,
      Role.leader => l10n.roleLeader,
      Role.approver => l10n.roleApprover,
      Role.operator => l10n.roleOperator,
    };
  }
}
