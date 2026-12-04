import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_dashboard_web/app/state.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// W09 — Right AI Coordinator rail (and collapsible sheet on `< 1024 px`).
class W09AiCoordinatorRail extends ConsumerStatefulWidget {
  const W09AiCoordinatorRail({super.key});

  static const List<String> quickChips = <String>[
    'How is our current order progressing?',
    'Suggest a plan to meet the deadline.',
    "Summarize this month's earnings.",
  ];

  @override
  ConsumerState<W09AiCoordinatorRail> createState() =>
      _W09AiCoordinatorRailState();
}

class _W09AiCoordinatorRailState extends ConsumerState<W09AiCoordinatorRail> {
  final _inputCtrl = TextEditingController();
  bool _sending = false;
  String? _errorText;

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  Future<void> _send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || _sending) return;

    final isOnline = ref.read(webOnlineProvider);
    final summary = ref.read(dashboardSummaryProvider).summary;
    final consented = summary?.group.cloudAiConsented ?? false;
    if (!isOnline || !consented) return;

    final now = DateTime.now();
    final current = ref.read(w09MessagesProvider);
    ref.read(w09MessagesProvider.notifier).state = <W09ChatMessage>[
      ...current,
      W09ChatMessage(isUser: true, textTa: text, textEn: text, timestamp: now),
    ];
    _inputCtrl.clear();

    setState(() {
      _sending = true;
      _errorText = null;
    });
    try {
      final res = await ref.read(aiGatewayProvider).chat(message: text);
      if (!mounted) return;
      ref.read(w09LastProviderProvider.notifier).state = res.provider;
      final msgs = ref.read(w09MessagesProvider);
      ref.read(w09MessagesProvider.notifier).state = <W09ChatMessage>[
        ...msgs,
        W09ChatMessage(
          isUser: false,
          textTa: res.answerTa,
          textEn: res.answerEn,
          timestamp: DateTime.now(),
          citations: res.citations,
          suggestPlan: res.suggestPlan,
          proposalId: res.proposalId,
          provider: res.provider,
        ),
      ];
      if (res.proposalId != null) {
        unawaited(ref.read(dashboardSummaryProvider.notifier).refresh());
      }
    } on ApiError catch (err) {
      if (!mounted) return;
      setState(() => _errorText = err.message);
    } on Object catch (err) {
      if (!mounted) return;
      setState(() => _errorText = '$err');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _markSentToPhone(int index) {
    final list = List<W09ChatMessage>.from(ref.read(w09MessagesProvider));
    if (index < 0 || index >= list.length) return;
    list[index] = list[index].copyWith(sentToPhone: true);
    ref.read(w09MessagesProvider.notifier).state = list;
  }

  String? _providerFooterLabel(String? provider) => switch (provider) {
    'lyzr' => 'Kuralvi AI - Lyzr',
    'groq' => 'Groq (fallback)',
    'static' => 'Static fallback (AI unreachable)',
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final isTa = ref.watch(webLocaleProvider).languageCode == 'ta';
    final isOnline = ref.watch(webOnlineProvider);
    final summary = ref.watch(dashboardSummaryProvider).summary;
    final consented = summary?.group.cloudAiConsented ?? false;
    final canQueryAi = isOnline && consented && !_sending;
    final messages = ref.watch(w09MessagesProvider);
    final lastProvider = ref.watch(w09LastProviderProvider);
    final footer = _providerFooterLabel(lastProvider);

    return Container(
      width: 340,
      decoration: const BoxDecoration(
        color: KuralviColors.surface,
        border: Border(left: BorderSide(color: KuralviColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(KuralviSpacing.s16),
            decoration: const BoxDecoration(
              color: KuralviColors.primary50,
              border: Border(bottom: BorderSide(color: KuralviColors.border)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  color: KuralviColors.primary700,
                ),
                const SizedBox(width: KuralviSpacing.s8),
                Expanded(
                  child: Text(
                    isTa ? 'W09 · AI ஒருங்கிணைப்பாளர்' : 'W09 · AI Coordinator',
                    style: KuralviTypography.title,
                  ),
                ),
              ],
            ),
          ),
          if (!isOnline || !consented)
            Container(
              key: const Key('w09_disabled_banner'),
              margin: const EdgeInsets.all(KuralviSpacing.s12),
              padding: const EdgeInsets.all(KuralviSpacing.s12),
              decoration: BoxDecoration(
                color: KuralviColors.warning100,
                borderRadius: BorderRadius.circular(KuralviSpacing.radiusChip),
              ),
              child: Text(
                !isOnline
                    ? 'AI Coordinator disabled while offline.'
                    : 'AI Coordinator disabled: Cloud AI consent required '
                          '(Settings).',
                style: KuralviTypography.caption.copyWith(
                  color: KuralviColors.warning500,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              KuralviSpacing.s12,
              KuralviSpacing.s8,
              KuralviSpacing.s12,
              KuralviSpacing.s4,
            ),
            child: Wrap(
              spacing: KuralviSpacing.s8,
              runSpacing: KuralviSpacing.s8,
              children: [
                for (final chip in W09AiCoordinatorRail.quickChips)
                  ActionChip(
                    label: Text(chip, style: KuralviTypography.caption),
                    onPressed: canQueryAi ? () => unawaited(_send(chip)) : null,
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(KuralviSpacing.s12),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final m = messages[index];
                final hhmm =
                    '${m.timestamp.hour.toString().padLeft(2, '0')}:'
                    '${m.timestamp.minute.toString().padLeft(2, '0')}';
                final body = isTa ? m.textTa : m.textEn;

                return Container(
                  margin: const EdgeInsets.only(bottom: KuralviSpacing.s12),
                  padding: const EdgeInsets.all(KuralviSpacing.s12),
                  decoration: BoxDecoration(
                    color: m.isUser
                        ? KuralviColors.primary50
                        : KuralviColors.bg,
                    borderRadius: BorderRadius.circular(
                      KuralviSpacing.radiusChip,
                    ),
                    border: Border.all(color: KuralviColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(body, style: KuralviTypography.body),
                      const SizedBox(height: KuralviSpacing.s4),
                      Text(
                        m.citations.isEmpty
                            ? hhmm
                            : 'Data cited: ${m.citations.join(', ')} · $hhmm',
                        style: KuralviTypography.caption,
                      ),
                      if (m.suggestPlan != null) ...[
                        const SizedBox(height: KuralviSpacing.s8),
                        Container(
                          padding: const EdgeInsets.all(KuralviSpacing.s8),
                          decoration: BoxDecoration(
                            color: KuralviColors.surface,
                            borderRadius: BorderRadius.circular(
                              KuralviSpacing.radiusChip,
                            ),
                            border: Border.all(color: KuralviColors.primary200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Proposal ${m.proposalId ?? ''}'.trim(),
                                style: KuralviTypography.caption.copyWith(
                                  color: KuralviColors.primary700,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: KuralviSpacing.s4),
                              FilledButton.tonalIcon(
                                key: Key('w09_send_phone_btn_$index'),
                                onPressed: m.sentToPhone
                                    ? null
                                    : () => _markSentToPhone(index),
                                icon: const Icon(Icons.send_to_mobile_rounded),
                                label: Text(
                                  m.sentToPhone
                                      ? "Sent to Kavitha's phone"
                                      : "Send to Kavitha's phone for approval",
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
          if (_errorText != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: KuralviSpacing.s12,
                vertical: KuralviSpacing.s4,
              ),
              child: Text(
                _errorText!,
                style: KuralviTypography.caption.copyWith(
                  color: KuralviColors.danger500,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(KuralviSpacing.s12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('w09_input_field'),
                    controller: _inputCtrl,
                    enabled: canQueryAi,
                    decoration: InputDecoration(
                      hintText: isTa
                          ? 'தமிழ் / English கேள்வி...'
                          : 'Ask in Tamil or English...',
                      isDense: true,
                    ),
                    onSubmitted: canQueryAi ? _send : null,
                  ),
                ),
                const SizedBox(width: KuralviSpacing.s8),
                IconButton.filled(
                  key: const Key('w09_send_btn'),
                  onPressed: canQueryAi
                      ? () => unawaited(_send(_inputCtrl.text))
                      : null,
                  icon: _sending
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
          if (footer != null)
            Container(
              key: const Key('w09_provider_footer'),
              padding: const EdgeInsets.fromLTRB(
                KuralviSpacing.s12,
                0,
                KuralviSpacing.s12,
                KuralviSpacing.s12,
              ),
              child: Text(footer, style: KuralviTypography.caption),
            ),
        ],
      ),
    );
  }
}
