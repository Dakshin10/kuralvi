import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart' as dom;
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/agent/tools.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/features/member/member_comfort.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// M08 — Raise a Problem / Dispute (`docs/12` M08, `FR-09`, `T-Q-2`).
class M08DisputeScreen extends ConsumerStatefulWidget {
  const M08DisputeScreen({required this.lineId, super.key});

  final String? lineId;

  @override
  ConsumerState<M08DisputeScreen> createState() => _M08DisputeScreenState();
}

class _M08DisputeScreenState extends ConsumerState<M08DisputeScreen> {
  final _claimCtrl = TextEditingController();
  final _unitsCtrl = TextEditingController();
  String _reasonCode = 'units_wrong';
  String? _statusMsg;
  String? _errorMsg;

  @override
  void dispose() {
    _claimCtrl.dispose();
    _unitsCtrl.dispose();
    super.dispose();
  }

  void _parseVoiceClaim() {
    final text = _claimCtrl.text.trim();
    if (text.isEmpty) return;
    final parsed = parseCodeMixedSlots(text);
    final match = RegExp(r'(\d+)').firstMatch(text);
    final claimNum = parsed.quantity ?? int.tryParse(match?.group(1) ?? '');
    if (claimNum != null && claimNum > 0) {
      setState(() => _unitsCtrl.text = '$claimNum');
    }
  }

  Future<void> _submitDispute() async {
    final lid = widget.lineId;
    if (lid == null) return;
    final profile = ref.read(activeProfileProvider);
    final pinOk = await showPinRepromptSheet(
      context,
      ref,
      verifyForMemberId: profile.id,
    );
    if (!pinOk || !mounted) return;

    final claimed = int.tryParse(_unitsCtrl.text.trim());
    final res = await ref
        .read(agentToolExecutorProvider)
        .openDisputeTool(
          actor: ToolActor(
            profileId: profile.id,
            groupId: profile.groupId,
            role: profile.role,
            pinVerified: true,
          ),
          input: <String, Object?>{
            'ledger_line_id': lid,
            'reason': _reasonCode,
            if (claimed != null) 'claimed_units': claimed,
            if (_claimCtrl.text.trim().isNotEmpty)
              'voice_transcript': _claimCtrl.text.trim(),
          },
        );
    if (!mounted) return;
    setState(() {
      switch (res) {
        case dom.Ok(:final value):
          _statusMsg = value.spokenEn;
          _errorMsg = null;
          unawaited(speakUiSummary(ref, value.spokenTa));
        case dom.Err(:final error):
          _errorMsg = error.message;
      }
    });
  }

  Future<List<DisputeData>> _loadDisputes() async {
    final lid = widget.lineId;
    if (lid == null) return const <DisputeData>[];
    return ref.read(appDbProvider).getDisputesForLedgerLines([lid]);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(dataRevisionProvider);

    return FutureBuilder<List<DisputeData>>(
      future: _loadDisputes(),
      builder: (context, snapshot) {
        final disputes = snapshot.data ?? const <DisputeData>[];
        return KuralviPageScaffold(
          title: 'Raise a problem',
          spokenSummary: 'Select reason and describe your claim',
          body: SingleChildScrollView(
            padding: kuralviScreenPadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_errorMsg != null) ...[
                  Container(
                    padding: const EdgeInsets.all(KuralviSpacing.s12),
                    decoration: BoxDecoration(
                      color: KuralviStatus.of(context).warnContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _errorMsg!,
                      style: memberBody16.copyWith(
                        color: KuralviStatus.of(context).warnText,
                      ),
                    ),
                  ),
                  const SizedBox(height: KuralviSpacing.s8),
                ],
                if (_statusMsg != null) ...[
                  Card(
                    color: KuralviColors.success100,
                    child: Padding(
                      padding: const EdgeInsets.all(KuralviSpacing.s12),
                      child: Text(_statusMsg!, style: KuralviTypography.body),
                    ),
                  ),
                  const SizedBox(height: KuralviSpacing.s12),
                ],
                Wrap(
                  spacing: KuralviSpacing.s8,
                  runSpacing: KuralviSpacing.s8,
                  children: [
                    for (final item in const [
                      (
                        'units_wrong',
                        'Count is wrong',
                        Icons.format_list_numbered,
                      ),
                      ('rate_wrong', 'Rate is wrong', Icons.currency_rupee),
                      (
                        'deduction_wrong',
                        'Deduction is wrong',
                        Icons.remove_circle_outline,
                      ),
                      ('other', 'Other', Icons.help_outline),
                    ])
                      ChoiceChip(
                        key: ValueKey<String>('m08_reason_${item.$1}'),
                        avatar: Icon(item.$3, size: 18),
                        label: Text(item.$2),
                        selected: _reasonCode == item.$1,
                        onSelected: (_) =>
                            setState(() => _reasonCode = item.$1),
                      ),
                  ],
                ),
                const SizedBox(height: KuralviSpacing.s12),
                TextField(
                  key: const Key('m08_claim_field'),
                  controller: _claimCtrl,
                  onChanged: (_) => _parseVoiceClaim(),
                  decoration: const InputDecoration(
                    labelText: 'Say or type claim (e.g. "I made 125, not 120")',
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s8),
                TextField(
                  key: const Key('m08_units_field'),
                  controller: _unitsCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Claimed units'),
                ),
                const SizedBox(height: KuralviSpacing.s16),
                FilledButton(
                  key: const Key('m08_submit_btn'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 56),
                  ),
                  onPressed: _submitDispute,
                  child: memberButtonChild(
                    icon: Icons.verified_user_outlined,
                    label: 'Submit Dispute (PIN)',
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s16),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 56),
                  ),
                  onPressed: () => context.go('/m/earnings'),
                  child: const Text('Back to My money'),
                ),
                if (disputes.isNotEmpty) ...[
                  const SizedBox(height: KuralviSpacing.s16),
                  const Text(
                    'Dispute Timeline',
                    style: KuralviTypography.title,
                  ),
                  const SizedBox(height: KuralviSpacing.s8),
                  for (final d in disputes)
                    Card(
                      child: ListTile(
                        title: Text('${d.reasonCode} · ${d.status}'),
                        subtitle: Text(
                          d.resolutionNote ?? d.voiceTranscript ?? 'Raised',
                        ),
                        trailing: d.resolutionNote == null
                            ? null
                            : ReadAloudButton(
                                onPressed: () => unawaited(
                                  speakUiSummary(ref, d.resolutionNote!),
                                ),
                              ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
