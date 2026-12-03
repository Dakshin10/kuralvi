import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/agent/proposals.dart' as prop;
import 'package:kuralvi_mobile/core/agent/tools.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

final class _BomDraftRow {
  _BomDraftRow({
    required this.item,
    required this.qtyPerUnitMilli,
    required this.unitPricePaise,
  });

  final String item;
  final int qtyPerUnitMilli;
  final int unitPricePaise;
}

/// L04 — Feasibility & Costing (`docs/13` L04, `docs/03` §4, `T-COST-1..3`).
class L04FeasibilityCostingScreen extends ConsumerStatefulWidget {
  const L04FeasibilityCostingScreen({required this.orderId, super.key});

  final String orderId;

  @override
  ConsumerState<L04FeasibilityCostingScreen> createState() =>
      _L04FeasibilityCostingScreenState();
}

class _L04FeasibilityCostingScreenState
    extends ConsumerState<L04FeasibilityCostingScreen> {
  final _rateCtrl = TextEditingController(text: '70');
  final _overheadCtrl = TextEditingController(text: '3000');
  final _fundPctCtrl = TextEditingController(text: '0');
  final _buyerPriceCtrl = TextEditingController();
  final _newItemNameCtrl = TextEditingController();
  final _newItemPriceCtrl = TextEditingController();

  final List<_BomDraftRow> _bom = <_BomDraftRow>[
    _BomDraftRow(
      item: 'Cloth+thread+label',
      qtyPerUnitMilli: 1000,
      unitPricePaise: 2400,
    ),
  ];

  OrderData? _order;
  FeasibilityOutput? _feasibility;
  CostingResult? _costing;
  String? _sandboxProposalMsg;
  bool _initialized = false;
  bool _showEditor = true;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    unawaited(_loadAndCompute());
  }

  @override
  void dispose() {
    _rateCtrl.dispose();
    _overheadCtrl.dispose();
    _fundPctCtrl.dispose();
    _buyerPriceCtrl.dispose();
    _newItemNameCtrl.dispose();
    _newItemPriceCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAndCompute() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final order = await db.getOrderById(widget.orderId);
    if (!mounted) return;
    if (order == null || order.groupId != profile.groupId) {
      setState(() => _errorText = 'Order not found in group.');
      return;
    }

    if (!_initialized) {
      _initialized = true;
      _buyerPriceCtrl.text =
          '${(order.orderValuePaise ~/ order.quantity) ~/ 100}';
      _rateCtrl.text = '${(order.ratePaisePerUnit ?? 7000) ~/ 100}';
      final dbBom = await db.getBomLinesForOrder(order.id);
      if (dbBom.isNotEmpty) {
        _bom
          ..clear()
          ..addAll(
            dbBom.map(
              (b) => _BomDraftRow(
                item: b.item,
                qtyPerUnitMilli: b.qtyPerUnitMilli,
                unitPricePaise: b.unitPricePaise,
              ),
            ),
          );
      }
    }

    final actor = ToolActor(
      profileId: profile.id,
      groupId: profile.groupId,
      role: profile.role,
      pinVerified: true,
    );
    final tools = ref.read(agentToolExecutorProvider);
    final feasRes = await tools.checkFeasibility(
      actor: actor,
      input: <String, Object?>{'order_id': order.id},
    );
    final feas = switch (feasRes) {
      Ok(:final value) => value.data,
      Err() => null,
    };

    // Apply any buyer-price edit inside L04 via OpWriter first
    final buyerRupees = int.tryParse(_buyerPriceCtrl.text.trim());
    if (buyerRupees != null && buyerRupees > 0) {
      final newOrderVal = buyerRupees * 100 * order.quantity;
      if (newOrderVal != order.orderValuePaise) {
        await ref
            .read(opWriterProvider)
            .updateOrderDetails(
              profileId: profile.id,
              groupId: profile.groupId,
              orderId: order.id,
              newOrderValuePaise: newOrderVal,
            );
      }
    }

    final rateRupees = int.tryParse(_rateCtrl.text.trim()) ?? 70;
    final overheadRupees = int.tryParse(_overheadCtrl.text.trim()) ?? 0;
    final fundPct = int.tryParse(_fundPctCtrl.text.trim()) ?? 0;

    final costRes = await tools.costOrderTool(
      actor: actor,
      input: <String, Object?>{
        'order_id': order.id,
        'bom': [
          for (final b in _bom)
            <String, Object?>{
              'item': b.item,
              'qty_per_unit': b.qtyPerUnitMilli / 1000.0,
              'unit_price_paise': b.unitPricePaise,
            },
        ],
      },
      otherFixedPaise: overheadRupees * 100,
      ratePaisePerUnit: rateRupees * 100,
      groupFundPct: fundPct,
    );

    final refreshedOrder = await db.getOrderById(order.id);
    if (!mounted) return;
    setState(() {
      _order = refreshedOrder ?? order;
      _feasibility = feas;
      switch (costRes) {
        case Ok(:final value):
          _costing = value.data.costing;
          _errorText = null;
        case Err(:final error):
          _errorText = error.message;
      }
    });
  }

  Future<void> _sendSuggestedPriceProposal() async {
    final order = _order;
    final costing = _costing;
    if (order == null || costing == null) return;
    final profile = ref.read(activeProfileProvider);
    final suggestedRupees = costing.suggestedPricePerUnitPaise ~/ 100;
    final totalRupees = suggestedRupees * order.quantity;
    final msgEn =
        '[SANDBOX] Buyer Quote Proposal: ₹$suggestedRupees/unit '
        '(Total ₹$totalRupees) for ${order.quantity} x ${order.productName}.';
    final msgTa =
        '[SANDBOX] வாங்குபவர் விலை முன்மொழிவு: பைக்கு ₹$suggestedRupees '
        '(மொத்தம் ₹$totalRupees).';

    await ref
        .read(opWriterProvider)
        .createProposal(
          profileId: profile.id,
          groupId: profile.groupId,
          orderId: order.id,
          kind: prop.ProposalKind.buyerExtension.name,
          payloadJson: jsonEncode(<String, Object?>{
            'days': 0,
            'message_ta': msgTa,
            'message_en': msgEn,
            'sandbox': true,
            'fingerprint': 'quote_${order.id}_$suggestedRupees',
          }),
          reasonsJson: jsonEncode(<String>[msgEn]),
          expiresAtMs: ref
              .read(nowProvider)()
              .toUtc()
              .add(const Duration(hours: 12))
              .millisecondsSinceEpoch,
        );

    unawaited(speakUiSummary(ref, msgTa));
    if (!mounted) return;
    setState(() => _sandboxProposalMsg = msgEn);
  }

  Future<void> _acceptAndConfirm() async {
    final order = _order;
    final costing = _costing;
    if (order == null || costing == null) return;
    final profile = ref.read(activeProfileProvider);

    if (costing.status == CostingStatus.loss) {
      final reasonCtrl = TextEditingController();
      final reason = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            'Loss warning: you will lose ₹${costing.shortfallPaise ~/ 100}',
          ),
          content: TextField(
            key: const Key('l04_loss_reason_field'),
            controller: reasonCtrl,
            decoration: const InputDecoration(
              labelText: 'Required reason to accept at a loss',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const Key('l04_loss_confirm_btn'),
              onPressed: () {
                final txt = reasonCtrl.text.trim();
                if (txt.isEmpty) return;
                Navigator.of(ctx).pop(txt);
              },
              child: const Text('Log Reason & Confirm'),
            ),
          ],
        ),
      );
      if (reason == null || reason.isEmpty || !mounted) return;

      await ref
          .read(opWriterProvider)
          .updateOrderDetails(
            profileId: profile.id,
            groupId: profile.groupId,
            orderId: order.id,
            costingSnapshotJson: jsonEncode(<String, Object?>{
              'status': 'LOSS',
              'shortfall_paise': costing.shortfallPaise,
              'loss_accept_reason': reason,
            }),
          );
    }

    if (!mounted) return;
    final pinOk = await showPinRepromptSheet(
      context,
      ref,
      verifyForMemberId: profile.id,
    );
    if (!pinOk || !mounted) return;

    if (order.status == OrderStatus.draft.name) {
      await ref
          .read(agentToolExecutorProvider)
          .confirmOrder(
            actor: ToolActor(
              profileId: profile.id,
              groupId: profile.groupId,
              role: profile.role,
              pinVerified: true,
            ),
            input: <String, Object?>{'order_id': order.id},
          );
    }
    if (!mounted) return;
    context.go('/l/orders/${order.id}/allocation');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final order = _order;
    final costing = _costing;
    final feas = _feasibility;
    final suggestedRupees = costing == null
        ? 110
        : costing.suggestedPricePerUnitPaise ~/ 100;
    final offeredRupees = costing == null
        ? 100
        : costing.offeredPerUnitPaise ~/ 100;

    return KuralviPageScaffold(
      title: 'L04 · ${l10n.l04Title}',
      spokenSummary: costing == null
          ? l10n.l04Title
          : 'Cost ₹${costing.unitCostPaise ~/ 100}, '
                'Status ${costing.status.wireName}',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_errorText != null)
              Card(
                color: KuralviColors.danger100,
                child: Padding(
                  padding: const EdgeInsets.all(KuralviSpacing.s12),
                  child: Text(_errorText!, style: KuralviTypography.body),
                ),
              ),
            if (feas != null)
              Card(
                color: feas.feasible
                    ? KuralviColors.success100
                    : KuralviColors.danger100,
                child: Padding(
                  padding: const EdgeInsets.all(KuralviSpacing.s12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('CAPACITY', style: KuralviTypography.caption),
                      const SizedBox(height: KuralviSpacing.s4),
                      Text(
                        feas.feasible
                            ? 'Group capacity ${feas.totalCapacity} ✓ '
                                  '(Order ${order?.quantity ?? 0})'
                            : 'Short by ${feas.shortfall} bags — extend '
                                  'deadline, add members, or share with '
                                  'another SHG',
                        style: KuralviTypography.body.copyWith(
                          fontWeight: FontWeight.w700,
                          color: feas.feasible
                              ? KuralviColors.success500
                              : KuralviColors.danger500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: KuralviSpacing.s12),
            if (costing != null) ...[
              Card(
                color: switch (costing.status) {
                  CostingStatus.loss => KuralviColors.danger100,
                  CostingStatus.thin => KuralviColors.warning100,
                  CostingStatus.ok => KuralviColors.success100,
                },
                child: Padding(
                  padding: const EdgeInsets.all(KuralviSpacing.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Materials: ₹${costing.unitMaterialPaise ~/ 100} · '
                        'Member rate: ₹${costing.labourPerUnitPaise ~/ 100} · '
                        'Overhead: ₹${costing.overheadPerUnitPaise ~/ 100}',
                        style: KuralviTypography.body,
                      ),
                      const Divider(),
                      Text(
                        'Unit Cost: ₹${costing.unitCostPaise ~/ 100} · '
                        'Buyer Pays: ₹$offeredRupees',
                        style: KuralviTypography.title,
                      ),
                      const SizedBox(height: KuralviSpacing.s4),
                      Text(
                        switch (costing.status) {
                          CostingStatus.loss =>
                            '🔴 LOSS — You will lose '
                                '₹${costing.shortfallPaise ~/ 100}',
                          CostingStatus.thin =>
                            '🟠 THIN — Low/zero profit for the group',
                          CostingStatus.ok =>
                            '🟢 OK — Margin '
                                '₹${costing.marginPerUnitPaise ~/ 100}',
                        },
                        style: KuralviTypography.title.copyWith(
                          color: switch (costing.status) {
                            CostingStatus.loss => KuralviColors.danger500,
                            CostingStatus.thin => KuralviColors.warning500,
                            CostingStatus.ok => KuralviColors.success500,
                          },
                        ),
                      ),
                      const SizedBox(height: KuralviSpacing.s8),
                      Text(
                        'Suggested price ₹$suggestedRupees/unit (10% margin) = '
                        '₹${suggestedRupees * (order?.quantity ?? 0)}',
                        style: KuralviTypography.body.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (_sandboxProposalMsg != null) ...[
              const SizedBox(height: KuralviSpacing.s8),
              Card(
                color: KuralviColors.info100,
                child: Padding(
                  padding: const EdgeInsets.all(KuralviSpacing.s12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SandboxBadge(),
                      const SizedBox(height: KuralviSpacing.s4),
                      Text(_sandboxProposalMsg!, style: KuralviTypography.body),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: KuralviSpacing.s12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(KuralviSpacing.s12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: KuralviSpacing.s8,
                      runSpacing: KuralviSpacing.s4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text(
                          'Editable BOM & Costs',
                          style: KuralviTypography.title,
                        ),
                        TextButton(
                          onPressed: () =>
                              setState(() => _showEditor = !_showEditor),
                          child: Text(_showEditor ? 'Hide' : 'Edit costs'),
                        ),
                      ],
                    ),
                    if (_showEditor) ...[
                      for (var i = 0; i < _bom.length; i += 1)
                        ListTile(
                          dense: true,
                          title: Text(_bom[i].item),
                          subtitle: Text(
                            '₹${_bom[i].unitPricePaise ~/ 100}/unit',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: _bom.length > 1
                                ? () => setState(() => _bom.removeAt(i))
                                : null,
                          ),
                        ),
                      Wrap(
                        spacing: KuralviSpacing.s8,
                        runSpacing: KuralviSpacing.s8,
                        children: [
                          SizedBox(
                            width: 150,
                            child: TextField(
                              controller: _newItemNameCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Material item',
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 100,
                            child: TextField(
                              controller: _newItemPriceCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: '₹/unit',
                              ),
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () {
                              final n = _newItemNameCtrl.text.trim();
                              final p = int.tryParse(
                                _newItemPriceCtrl.text.trim(),
                              );
                              if (n.isEmpty || p == null || p < 0) return;
                              setState(() {
                                _bom.add(
                                  _BomDraftRow(
                                    item: n,
                                    qtyPerUnitMilli: 1000,
                                    unitPricePaise: p * 100,
                                  ),
                                );
                                _newItemNameCtrl.clear();
                                _newItemPriceCtrl.clear();
                              });
                            },
                            child: const Text('+ Add BOM'),
                          ),
                        ],
                      ),
                      const SizedBox(height: KuralviSpacing.s12),
                      TextField(
                        key: const Key('l04_buyer_price_field'),
                        controller: _buyerPriceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Buyer price ₹ per unit',
                        ),
                      ),
                      const SizedBox(height: KuralviSpacing.s8),
                      TextField(
                        controller: _rateCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Member rate ₹ per unit',
                        ),
                      ),
                      const SizedBox(height: KuralviSpacing.s8),
                      TextField(
                        controller: _overheadCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Transport / fixed cost ₹',
                        ),
                      ),
                      const SizedBox(height: KuralviSpacing.s8),
                      TextField(
                        controller: _fundPctCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Group fund %',
                        ),
                      ),
                      const SizedBox(height: KuralviSpacing.s12),
                      OutlinedButton(
                        key: const Key('l04_recalc_btn'),
                        onPressed: _loadAndCompute,
                        child: const Text('Recalculate'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: KuralviSpacing.s16),
            Wrap(
              spacing: KuralviSpacing.s8,
              runSpacing: KuralviSpacing.s8,
              children: [
                OutlinedButton(
                  key: const Key('l04_ask_suggested_btn'),
                  onPressed: costing == null
                      ? null
                      : _sendSuggestedPriceProposal,
                  child: Text('Ask ₹$suggestedRupees (Sandbox)'),
                ),
                FilledButton(
                  key: const Key('l04_accept_order_btn'),
                  onPressed: order == null ? null : _acceptAndConfirm,
                  child: Text('Accept ₹$offeredRupees & Allocate'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
