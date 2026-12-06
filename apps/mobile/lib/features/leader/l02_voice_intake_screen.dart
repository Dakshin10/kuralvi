import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/agent/tools.dart';
import 'package:kuralvi_mobile/core/voice/nlu/grammar.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// L02 — Voice Order Intake (`docs/13` L02, `docs/10` F1):
/// progressive fields, `voice`/`edited`/`cloud` badges, amber low-confidence
/// underline ("Did I hear right?"), and buyer price vs member piece-rate
/// disambiguation.
class L02VoiceIntakeScreen extends ConsumerStatefulWidget {
  const L02VoiceIntakeScreen({super.key});

  @override
  ConsumerState<L02VoiceIntakeScreen> createState() =>
      _L02VoiceIntakeScreenState();
}

class _L02VoiceIntakeScreenState extends ConsumerState<L02VoiceIntakeScreen> {
  final _transcriptCtrl = TextEditingController();
  final _productCtrl = TextEditingController(text: 'Cloth Bag');
  final _qtyCtrl = TextEditingController();
  final _daysCtrl = TextEditingController();
  final _rateCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _buyerCtrl = TextEditingController();

  final RulesNluGrammar _grammar = const RulesNluGrammar();
  MicButtonState _micState = MicButtonState.idle;
  String? _errorBanner;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(draftIntakeProvider);
    _productCtrl.text = draft.product;
    if (draft.quantity != null) _qtyCtrl.text = '${draft.quantity}';
    if (draft.deadlineDays != null) _daysCtrl.text = '${draft.deadlineDays}';
    if (draft.memberRatePaisePerUnit != null) {
      _rateCtrl.text = '${draft.memberRatePaisePerUnit! ~/ 100}';
    }
    if (draft.buyerPricePaisePerUnit != null) {
      _priceCtrl.text = '${draft.buyerPricePaisePerUnit! ~/ 100}';
    }
    if (draft.buyerName != null) _buyerCtrl.text = draft.buyerName!;
    _transcriptCtrl.text = draft.transcript;
  }

  @override
  void dispose() {
    _transcriptCtrl.dispose();
    _productCtrl.dispose();
    _qtyCtrl.dispose();
    _daysCtrl.dispose();
    _rateCtrl.dispose();
    _priceCtrl.dispose();
    _buyerCtrl.dispose();
    super.dispose();
  }

  Future<void> _parseTranscript({
    bool lowConfidence = false,
    bool fromCloud = false,
  }) async {
    final text = _transcriptCtrl.text.trim();
    if (text.isEmpty) {
      setState(() => _errorBanner = 'Speak or enter an order phrase first.');
      return;
    }

    var res = _grammar.parse(text);
    var usedCloud = fromCloud;
    final cloudHook = ref.read(cloudNluHookProvider);
    final online =
        ref.read(onlineConnectivityProvider) &&
        !ref.read(cloudAiBudgetExhaustedProvider);
    final consented = ref.read(appSettingsProvider).cloudAiConsented;
    if ((!res.isComplete || res.confidence < 0.8) &&
        cloudHook != null &&
        online &&
        consented) {
      final cloudRes = await cloudHook.extract(
        transcript: text,
        expectedIntentHint: 'create_order',
      );
      if (cloudRes != null && cloudRes.slots.isNotEmpty) {
        res = NluResult(
          intent: cloudRes.intent == VoiceIntent.unknown
              ? res.intent
              : cloudRes.intent,
          confidence: cloudRes.confidence,
          slots: <String, Object?>{...res.slots, ...cloudRes.slots},
          missingSlots: cloudRes.missingSlots,
          hasAmbiguity: res.hasAmbiguity,
          clarificationSlot: res.clarificationSlot,
          clarificationQuestionTa: res.clarificationQuestionTa,
          clarificationQuestionEn: res.clarificationQuestionEn,
        );
        usedCloud = true;
      }
    }
    if (!mounted) return;
    final slots = res.slots;
    final parsed = parseCodeMixedSlots(text);
    final source = usedCloud ? 'cloud' : 'voice';

    var draft = ref.read(draftIntakeProvider);
    final sources = Map<String, String>.from(draft.fieldSources);
    final lowFields = <String>{};

    final product = (slots['product'] as String?) ?? draft.product;
    if (slots.containsKey('product')) {
      sources['product'] = source;
      _productCtrl.text = product;
    }

    final qty = (slots['quantity'] as num?)?.toInt() ?? parsed.quantity;
    if (qty != null) {
      sources['quantity'] = source;
      _qtyCtrl.text = '$qty';
      if (lowConfidence || res.confidence < 0.72) {
        lowFields.add('quantity');
      }
    }

    final days =
        (slots['deadline_days'] as num?)?.toInt() ?? parsed.deadlineDays;
    if (days != null) {
      sources['deadline_days'] = source;
      _daysCtrl.text = '$days';
      if (lowConfidence || res.confidence < 0.72) {
        lowFields.add('deadline_days');
      }
    }

    final unitPaise =
        (slots['unit_price_paise'] as num?)?.toInt() ??
        (slots['price_paise'] as num?)?.toInt() ??
        (parsed.pricePerUnitRupees != null
            ? parsed.pricePerUnitRupees! * 100
            : null);

    var ambiguousAmount = res.hasAmbiguity
        ? ((slots['ambiguous_rupees'] as num?)?.toInt() ?? 100) * 100
        : null;

    if (unitPaise != null && ambiguousAmount == null) {
      // Single rupee amount per bag without explicit buyer/member distinction ->
      // disambiguate (`docs/13` L02, `T-NLU-5`)
      final lower = text.toLowerCase();
      final mentionsMember =
          lower.contains('கூலி') || lower.contains('member rate');
      final mentionsBuyer = lower.contains('வாங்கு') || lower.contains('buyer');
      if (!mentionsMember &&
          !mentionsBuyer &&
          draft.buyerPricePaisePerUnit == null &&
          draft.memberRatePaisePerUnit == null) {
        ambiguousAmount = unitPaise;
      } else if (mentionsBuyer) {
        sources['buyer_price'] = source;
        _priceCtrl.text = '${unitPaise ~/ 100}';
        draft = draft.copyWith(buyerPricePaisePerUnit: unitPaise);
      } else if (mentionsMember) {
        sources['member_rate'] = source;
        _rateCtrl.text = '${unitPaise ~/ 100}';
        draft = draft.copyWith(memberRatePaisePerUnit: unitPaise);
      }
    } else if (ambiguousAmount == null && res.hasAmbiguity) {
      final rupeeDigits = RegExp(r'(\d+)\s*(?:ரூபாய்|per bag|rupees?)')
          .allMatches(text)
          .map((m) => int.tryParse(m.group(1) ?? ''))
          .whereType<int>()
          .toList();
      if (rupeeDigits.isNotEmpty) {
        ambiguousAmount = rupeeDigits.first * 100;
      }
    }

    draft = draft.copyWith(
      product: product,
      quantity: qty,
      deadlineDays: days,
      transcript: text,
      ambiguousAmountPaise: ambiguousAmount,
      clearAmbiguous: ambiguousAmount == null,
      fieldSources: sources,
      lowConfidenceFields: lowFields,
    );
    ref.read(draftIntakeProvider.notifier).state = draft;

    setState(() => _errorBanner = null);

    if (ambiguousAmount != null) {
      unawaited(
        speakUiSummary(ref, KuralviLocalizations.of(context).l02Disambiguate),
      );
    } else if (res.clarificationQuestionTa != null) {
      unawaited(speakUiSummary(ref, res.clarificationQuestionTa!));
    }
  }

  void _syncFieldEdit(String fieldKey, String value) {
    final draft = ref.read(draftIntakeProvider);
    final sources = Map<String, String>.from(draft.fieldSources)
      ..[fieldKey] = 'edited';
    final lowFields = Set<String>.from(draft.lowConfidenceFields)
      ..remove(fieldKey);
    ref.read(draftIntakeProvider.notifier).state = draft.copyWith(
      product: _productCtrl.text.trim().isEmpty
          ? draft.product
          : _productCtrl.text.trim(),
      quantity: int.tryParse(_qtyCtrl.text.trim()),
      deadlineDays: int.tryParse(_daysCtrl.text.trim()),
      buyerPricePaisePerUnit: int.tryParse(_priceCtrl.text.trim()) == null
          ? null
          : int.parse(_priceCtrl.text.trim()) * 100,
      memberRatePaisePerUnit: int.tryParse(_rateCtrl.text.trim()) == null
          ? null
          : int.parse(_rateCtrl.text.trim()) * 100,
      buyerName: _buyerCtrl.text.trim().isEmpty ? null : _buyerCtrl.text.trim(),
      fieldSources: sources,
      lowConfidenceFields: lowFields,
    );
  }

  void _resolveAmbiguity({required bool asBuyerPrice}) {
    final draft = ref.read(draftIntakeProvider);
    final amt = draft.ambiguousAmountPaise ?? 10000;
    final sources = Map<String, String>.from(draft.fieldSources);
    if (asBuyerPrice) {
      sources['buyer_price'] = 'voice';
      _priceCtrl.text = '${amt ~/ 100}';
      if (_rateCtrl.text.trim().isEmpty) {
        _rateCtrl.text = '70';
        sources['member_rate'] = 'edited';
      }
      ref.read(draftIntakeProvider.notifier).state = draft.copyWith(
        buyerPricePaisePerUnit: amt,
        memberRatePaisePerUnit: int.tryParse(_rateCtrl.text.trim()) == null
            ? 7000
            : int.parse(_rateCtrl.text.trim()) * 100,
        clearAmbiguous: true,
        fieldSources: sources,
      );
    } else {
      sources['member_rate'] = 'voice';
      _rateCtrl.text = '${amt ~/ 100}';
      ref.read(draftIntakeProvider.notifier).state = draft.copyWith(
        memberRatePaisePerUnit: amt,
        clearAmbiguous: true,
        fieldSources: sources,
      );
    }
    setState(() {});
  }

  Future<void> _openConfirmSheet() async {
    final qty = int.tryParse(_qtyCtrl.text.trim());
    final days = int.tryParse(_daysCtrl.text.trim());
    final priceRupees = int.tryParse(_priceCtrl.text.trim());
    final rateRupees = int.tryParse(_rateCtrl.text.trim()) ?? 70;
    if (qty == null ||
        qty < 1 ||
        days == null ||
        days < 1 ||
        priceRupees == null ||
        priceRupees < 1) {
      setState(() {
        _errorBanner = 'Quantity, deadline days, and buyer price are required.';
      });
      return;
    }

    final draft = ref
        .read(draftIntakeProvider)
        .copyWith(
          product: _productCtrl.text.trim().isEmpty
              ? 'Cloth Bag'
              : _productCtrl.text.trim(),
          quantity: qty,
          deadlineDays: days,
          buyerPricePaisePerUnit: priceRupees * 100,
          memberRatePaisePerUnit: rateRupees * 100,
          buyerName: _buyerCtrl.text.trim().isEmpty
              ? null
              : _buyerCtrl.text.trim(),
        );
    ref.read(draftIntakeProvider.notifier).state = draft;

    final l10n = KuralviLocalizations.of(context);
    final summary =
        '${draft.product}, $qty, $days days, ₹$priceRupees per unit';
    unawaited(speakUiSummary(ref, summary));

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(KuralviSpacing.radiusSheet),
        ),
      ),
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(KuralviSpacing.s16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.l03Title, style: KuralviTypography.title),
                const SizedBox(height: KuralviSpacing.s8),
                ConfirmCard(
                  transcript: draft.transcript.isEmpty
                      ? null
                      : draft.transcript,
                  fields: [
                    ConfirmField(
                      label: 'Product',
                      value: draft.product,
                      source: _badgeKind(draft.fieldSources['product']),
                    ),
                    ConfirmField(
                      label: 'Quantity',
                      value: '$qty',
                      source: _badgeKind(draft.fieldSources['quantity']),
                      lowConfidence: draft.lowConfidenceFields.contains(
                        'quantity',
                      ),
                    ),
                    ConfirmField(
                      label: 'Deadline',
                      value: '$days days',
                      source: _badgeKind(draft.fieldSources['deadline_days']),
                      lowConfidence: draft.lowConfidenceFields.contains(
                        'deadline_days',
                      ),
                    ),
                    ConfirmField(
                      label: 'Member rate',
                      value: '₹$rateRupees / unit',
                      source: _badgeKind(draft.fieldSources['member_rate']),
                    ),
                    ConfirmField(
                      label: 'Buyer price',
                      value: '₹$priceRupees / unit',
                      source: _badgeKind(draft.fieldSources['buyer_price']),
                    ),
                  ],
                  onConfirm: () => Navigator.of(ctx).pop(true),
                  onEdit: () => Navigator.of(ctx).pop(false),
                  onCancel: () => Navigator.of(ctx).pop(false),
                ),
              ],
            ),
          ),
        );
      },
    );

    if ((confirmed ?? false) && mounted) {
      await _commitDraftAndGoCosting(draft);
    }
  }

  Future<void> _commitDraftAndGoCosting(OrderIntakeDraft draft) async {
    final profile = ref.read(activeProfileProvider);
    final now = ref.read(nowProvider)().toUtc();
    final deadline = now
        .add(Duration(days: draft.deadlineDays ?? 20))
        .toIso8601String()
        .split('T')
        .first;
    final actor = ToolActor(
      profileId: profile.id,
      groupId: profile.groupId,
      role: profile.role,
      pinVerified: true,
    );
    final qty = draft.quantity ?? 500;
    final totalPaise = qty * (draft.buyerPricePaisePerUnit ?? 10000);
    final res = await ref
        .read(agentToolExecutorProvider)
        .createOrderDraft(
          actor: actor,
          input: <String, Object?>{
            'product': draft.product,
            'quantity': qty,
            'deadline': deadline,
            'price_paise': totalPaise,
            'rate_paise_per_unit': draft.memberRatePaisePerUnit ?? 7000,
            if (draft.buyerName != null) 'buyer': draft.buyerName,
          },
        );
    if (!mounted) return;
    switch (res) {
      case Ok(:final value):
        context.go('/l/orders/${value.data.orderId}/costing');
      case Err(:final error):
        setState(() => _errorBanner = error.message);
    }
  }

  FieldSource _badgeKind(String? source) => switch (source) {
    'cloud' => FieldSource.ai,
    'edited' => FieldSource.typed,
    _ => FieldSource.voice,
  };

  String _sourceLabel(String? source) => switch (source) {
    'cloud' => '🤖 cloud',
    'edited' => '✎ edited',
    _ => '🎙️ voice',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final draft = ref.watch(draftIntakeProvider);
    final cloudOnline =
        (ref.watch(cloudAiAvailableProvider) ||
            ref.watch(aiGatewayProvider) != null) &&
        ref.watch(onlineConnectivityProvider) &&
        !ref.watch(cloudAiBudgetExhaustedProvider) &&
        ref.watch(appSettingsProvider).cloudAiConsented;

    return KuralviPageScaffold(
      title: l10n.l02Title,
      spokenSummary: l10n.l02Prompt,
      body: SingleChildScrollView(
        padding: kuralviScreenPadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!cloudOnline)
              Padding(
                padding: const EdgeInsets.only(bottom: KuralviSpacing.s12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: StatusPill(
                    variant: StatusPillVariant.pending,
                    label: l10n.offlineVoiceChip,
                  ),
                ),
              ),
            Center(
              child: VoiceOrb(
                state: switch (_micState) {
                  MicButtonState.listening => VoiceOrbState.listening,
                  MicButtonState.processing => VoiceOrbState.processing,
                  _ => VoiceOrbState.idle,
                },
                semanticLabel: l10n.micTapToSpeak,
                onPressed: () {
                  setState(() {
                    _micState = _micState == MicButtonState.listening
                        ? MicButtonState.idle
                        : MicButtonState.listening;
                  });
                  if (_micState == MicButtonState.idle) {
                    unawaited(_parseTranscript());
                  } else if (_transcriptCtrl.text.trim().isEmpty) {
                    _transcriptCtrl.text =
                        '500 பை ஆர்டர், 20 நாள், பைக்கு 100 ரூபாய்';
                  }
                },
              ),
            ),
            const SizedBox(height: KuralviSpacing.s8),
            Center(
              child: WaveformBar(
                isListening: _micState == MicButtonState.listening,
              ),
            ),
            const SizedBox(height: KuralviSpacing.s12),
            Text(
              l10n.l02Prompt,
              style: KuralviTypography.subtitle,
              textAlign: TextAlign.center,
            ),
            Text(
              l10n.l02Example,
              style: KuralviTypography.caption,
              textAlign: TextAlign.center,
            ),
            if (_transcriptCtrl.text.trim().isNotEmpty) ...[
              const SizedBox(height: KuralviSpacing.s12),
              TranscriptBubble(text: _transcriptCtrl.text),
            ],
            const SizedBox(height: KuralviSpacing.s12),
            TextField(
              key: const Key('l02_transcript_field'),
              controller: _transcriptCtrl,
              decoration: const InputDecoration(
                labelText: 'Voice transcript (Tamil / English)',
              ),
            ),
            const SizedBox(height: KuralviSpacing.s8),
            Wrap(
              spacing: KuralviSpacing.s8,
              runSpacing: KuralviSpacing.s8,
              children: [
                FilledButton.icon(
                  key: const Key('l02_parse_btn'),
                  onPressed: () => unawaited(_parseTranscript()),
                  icon: const Icon(Icons.auto_fix_high_rounded),
                  label: const Text('Extract Fields'),
                ),
                OutlinedButton(
                  key: const Key('l02_simulate_low_conf_btn'),
                  onPressed: () =>
                      unawaited(_parseTranscript(lowConfidence: true)),
                  child: const Text('Simulate Low Confidence'),
                ),
              ],
            ),
            if (draft.ambiguousAmountPaise != null) ...[
              const SizedBox(height: KuralviSpacing.s12),
              Card(
                key: const Key('l02_disambiguate_banner'),
                color: KuralviColors.warning100,
                child: Padding(
                  padding: const EdgeInsets.all(KuralviSpacing.s12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.l02Disambiguate,
                        style: KuralviTypography.body.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: KuralviSpacing.s8),
                      Wrap(
                        spacing: KuralviSpacing.s8,
                        runSpacing: KuralviSpacing.s8,
                        children: [
                          FilledButton(
                            key: const Key('l02_set_buyer_price_btn'),
                            onPressed: () =>
                                _resolveAmbiguity(asBuyerPrice: true),
                            child: Text(
                              'Buyer pays '
                              '₹${draft.ambiguousAmountPaise! ~/ 100}',
                            ),
                          ),
                          OutlinedButton(
                            key: const Key('l02_set_member_rate_btn'),
                            onPressed: () =>
                                _resolveAmbiguity(asBuyerPrice: false),
                            child: Text(
                              'Member rate '
                              '₹${draft.ambiguousAmountPaise! ~/ 100}',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: KuralviSpacing.s12),
            _IntakeFieldCard(
              label: 'Product',
              badge: _sourceLabel(draft.fieldSources['product']),
              controller: _productCtrl,
              lowConfidence: draft.lowConfidenceFields.contains('product'),
              lowConfHint: l10n.l02LowConfHint,
              onChanged: (v) => _syncFieldEdit('product', v),
            ),
            _IntakeFieldCard(
              label: 'Quantity',
              badge: _sourceLabel(draft.fieldSources['quantity']),
              controller: _qtyCtrl,
              keyboardType: TextInputType.number,
              lowConfidence: draft.lowConfidenceFields.contains('quantity'),
              lowConfHint: l10n.l02LowConfHint,
              missing: _qtyCtrl.text.trim().isEmpty,
              onChanged: (v) => _syncFieldEdit('quantity', v),
            ),
            _IntakeFieldCard(
              label: 'Deadline (days)',
              badge: _sourceLabel(draft.fieldSources['deadline_days']),
              controller: _daysCtrl,
              keyboardType: TextInputType.number,
              lowConfidence: draft.lowConfidenceFields.contains(
                'deadline_days',
              ),
              lowConfHint: l10n.l02LowConfHint,
              missing: _daysCtrl.text.trim().isEmpty,
              onChanged: (v) => _syncFieldEdit('deadline_days', v),
            ),
            _IntakeFieldCard(
              label: 'Member piece-rate (₹)',
              badge: _sourceLabel(draft.fieldSources['member_rate']),
              controller: _rateCtrl,
              keyboardType: TextInputType.number,
              lowConfidence: draft.lowConfidenceFields.contains('member_rate'),
              lowConfHint: l10n.l02LowConfHint,
              onChanged: (v) => _syncFieldEdit('member_rate', v),
            ),
            _IntakeFieldCard(
              label: 'Buyer price per unit (₹)',
              badge: _sourceLabel(draft.fieldSources['buyer_price']),
              controller: _priceCtrl,
              keyboardType: TextInputType.number,
              lowConfidence: draft.lowConfidenceFields.contains('buyer_price'),
              lowConfHint: l10n.l02LowConfHint,
              missing: _priceCtrl.text.trim().isEmpty,
              onChanged: (v) => _syncFieldEdit('buyer_price', v),
            ),
            _IntakeFieldCard(
              label: 'Buyer (optional)',
              badge: _sourceLabel(draft.fieldSources['buyer']),
              controller: _buyerCtrl,
              lowConfidence: false,
              lowConfHint: l10n.l02LowConfHint,
              onChanged: (v) => _syncFieldEdit('buyer', v),
            ),
            if (_errorBanner != null) ...[
              const SizedBox(height: KuralviSpacing.s8),
              Text(
                _errorBanner!,
                style: KuralviTypography.body.copyWith(
                  color: KuralviColors.danger500,
                ),
              ),
            ],
            const SizedBox(height: KuralviSpacing.s16),
            PrimaryButton(
              key: const Key('l02_create_order_btn'),
              onPressed: _openConfirmSheet,
              label: 'Create Order',
            ),
          ],
        ),
      ),
    );
  }
}

class _IntakeFieldCard extends StatelessWidget {
  const _IntakeFieldCard({
    required this.label,
    required this.badge,
    required this.controller,
    required this.lowConfidence,
    required this.lowConfHint,
    required this.onChanged,
    this.missing = false,
    this.keyboardType,
  });

  final String label;
  final String badge;
  final TextEditingController controller;
  final bool lowConfidence;
  final String lowConfHint;
  final ValueChanged<String> onChanged;
  final bool missing;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: KuralviSpacing.s8),
      padding: const EdgeInsets.all(KuralviSpacing.s12),
      decoration: BoxDecoration(
        color: KuralviColors.surface,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusChip),
        border: Border(
          bottom: BorderSide(
            color: lowConfidence
                ? KuralviColors.warning500
                : KuralviColors.border,
            width: lowConfidence ? 3 : 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: KuralviSpacing.s8,
            runSpacing: KuralviSpacing.s4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                missing ? '⚠ $label' : label,
                style: KuralviTypography.caption.copyWith(
                  color: missing ? KuralviColors.warning500 : null,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(badge, style: KuralviTypography.caption),
              if (lowConfidence)
                Text(
                  lowConfHint,
                  style: KuralviTypography.caption.copyWith(
                    color: KuralviColors.warning500,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            onChanged: onChanged,
            decoration: const InputDecoration(isDense: true),
          ),
        ],
      ),
    );
  }
}
