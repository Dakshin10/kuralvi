import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/agent/tools.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// L03 — Understood Order Confirmation route (`docs/13` L03, `docs/11` §3).
class L03UnderstoodOrderScreen extends ConsumerWidget {
  const L03UnderstoodOrderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    final draft = ref.watch(draftIntakeProvider);
    final qty = draft.quantity ?? 500;
    final days = draft.deadlineDays ?? 20;
    final buyerRupees = (draft.buyerPricePaisePerUnit ?? 10000) ~/ 100;
    final memberRupees = (draft.memberRatePaisePerUnit ?? 7000) ~/ 100;

    return KuralviPageScaffold(
      title: 'L03 · ${l10n.l03Title}',
      spokenSummary: '${draft.product}, $qty, $days days, ₹$buyerRupees',
      body: ListView(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        children: [
          ConfirmCard(
            transcript: draft.transcript.isEmpty ? null : draft.transcript,
            fields: [
              ConfirmField(label: 'Product', value: draft.product),
              ConfirmField(label: 'Quantity', value: '$qty'),
              ConfirmField(label: 'Deadline', value: '$days days'),
              ConfirmField(
                label: 'Member rate',
                value: '₹$memberRupees / unit',
              ),
              ConfirmField(label: 'Buyer price', value: '₹$buyerRupees / unit'),
            ],
            onConfirm: () async {
              final profile = ref.read(activeProfileProvider);
              final deadline = ref
                  .read(nowProvider)()
                  .toUtc()
                  .add(Duration(days: days))
                  .toIso8601String()
                  .split('T')
                  .first;
              final res = await ref
                  .read(agentToolExecutorProvider)
                  .createOrderDraft(
                    actor: ToolActor(
                      profileId: profile.id,
                      groupId: profile.groupId,
                      role: profile.role,
                      pinVerified: true,
                    ),
                    input: <String, Object?>{
                      'product': draft.product,
                      'quantity': qty,
                      'deadline': deadline,
                      'price_paise': qty * buyerRupees * 100,
                      'rate_paise_per_unit': memberRupees * 100,
                    },
                  );
              if (!context.mounted) return;
              if (res is Ok<ToolResult<OrderDraftOutput>>) {
                unawaited(speakUiSummary(ref, 'Saved draft'));
                context.go('/l/orders/${res.value.data.orderId}/costing');
              }
            },
            onEdit: () => context.go('/l/intake'),
            onCancel: () => context.go('/l/home'),
          ),
        ],
      ),
    );
  }
}
