import 'package:flutter/material.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_spacing.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

enum FieldSource { voice, typed, ai }

final class ConfirmField {
  const ConfirmField({
    required this.label,
    required this.value,
    this.source = FieldSource.voice,
    this.lowConfidence = false,
  });

  final String label;
  final String value;
  final FieldSource source;
  final bool lowConfidence;
}

/// Read-back confirmation card with per-field source badges & auto-TTS hook (`docs/15` §5).
class ConfirmCard extends StatefulWidget {
  const ConfirmCard({
    required this.fields,
    required this.onConfirm,
    required this.onEdit,
    required this.onCancel,
    this.transcript,
    this.onShowAutoTts,
    super.key,
  });

  final List<ConfirmField> fields;
  final String? transcript;
  final VoidCallback onConfirm;
  final VoidCallback onEdit;
  final VoidCallback onCancel;
  final VoidCallback? onShowAutoTts;

  @override
  State<ConfirmCard> createState() => _ConfirmCardState();
}

class _ConfirmCardState extends State<ConfirmCard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onShowAutoTts?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(KuralviSpacing.s16),
      decoration: BoxDecoration(
        color: KuralviColors.surface,
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        border: Border.all(color: KuralviColors.border),
        boxShadow: KuralviSpacing.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.transcript != null && widget.transcript!.isNotEmpty) ...[
            Text(
              '"${widget.transcript!}"',
              style: KuralviTypography.caption.copyWith(
                color: KuralviColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: KuralviSpacing.s12),
          ],
          for (var i = 0; i < widget.fields.length; i++) ...[
            _ConfirmFieldRow(field: widget.fields[i]),
            if (i < widget.fields.length - 1)
              const Divider(
                height: KuralviSpacing.s16,
                color: KuralviColors.border,
              ),
          ],
          const SizedBox(height: KuralviSpacing.s16),
          Wrap(
            spacing: KuralviSpacing.s8,
            runSpacing: KuralviSpacing.s8,
            alignment: WrapAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed: widget.onCancel,
                icon: const Icon(Icons.close_rounded),
                label: Text(l10n.cancel),
              ),
              OutlinedButton.icon(
                onPressed: widget.onEdit,
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.edit),
              ),
              FilledButton.icon(
                key: const Key('confirm_ok_btn'),
                onPressed: widget.onConfirm,
                icon: const Icon(Icons.check_rounded),
                label: Text(l10n.confirm),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ConfirmFieldRow extends StatelessWidget {
  const _ConfirmFieldRow({required this.field});

  final ConfirmField field;

  @override
  Widget build(BuildContext context) {
    final (
      String badgeEmoji,
      IconData badgeIcon,
      String sourceLabel,
    ) = switch (field.source) {
      FieldSource.voice => ('🎙️', Icons.mic_none_rounded, 'Voice'),
      FieldSource.typed => ('✎', Icons.keyboard_outlined, 'Typed'),
      FieldSource.ai => ('🤖', Icons.auto_awesome_outlined, 'AI'),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(field.label, style: KuralviTypography.caption),
              const SizedBox(height: KuralviSpacing.s4),
              Container(
                decoration: field.lowConfidence
                    ? const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: KuralviColors.warning500,
                            width: 3,
                          ),
                        ),
                      )
                    : null,
                padding: const EdgeInsets.only(bottom: KuralviSpacing.s4),
                child: Text(
                  field.value,
                  style: KuralviTypography.headline.copyWith(
                    color: field.lowConfidence
                        ? KuralviColors.warning500
                        : KuralviColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: KuralviSpacing.s8),
        Semantics(
          label: sourceLabel,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: KuralviSpacing.s8,
              vertical: KuralviSpacing.s4,
            ),
            decoration: BoxDecoration(
              color: KuralviColors.primary50,
              borderRadius: BorderRadius.circular(KuralviSpacing.radiusChip),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(badgeIcon, size: 16, color: KuralviColors.primary700),
                const SizedBox(width: KuralviSpacing.s4),
                Text(
                  badgeEmoji,
                  style: KuralviTypography.caption.copyWith(
                    color: KuralviColors.primary700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
