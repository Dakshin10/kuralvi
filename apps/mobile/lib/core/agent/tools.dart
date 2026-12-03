import 'dart:convert';
import 'dart:math' as math;

import 'package:kuralvi_domain/kuralvi_domain.dart' as dom;
import 'package:kuralvi_mobile/core/agent/proposals.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/oplog/op_writer.dart';

final class ToolActor {
  const ToolActor({
    required this.profileId,
    required this.groupId,
    required this.role,
    this.pinVerified = false,
    this.fromLlm = false,
  });

  final String profileId;
  final String groupId;
  final dom.Role role;
  final bool pinVerified;
  final bool fromLlm;
}

final class ToolResult<T> {
  const ToolResult({
    required this.data,
    required this.spokenTa,
    required this.spokenEn,
    this.proposal,
  });

  final T data;
  final Proposal<Object?>? proposal;
  final String spokenTa;
  final String spokenEn;

  bool get isProposal => proposal != null;
}

final class OrderDraftOutput {
  const OrderDraftOutput({required this.orderId});
  final String orderId;
}

final class FeasibilityOutput {
  const FeasibilityOutput({
    required this.feasible,
    required this.totalCapacity,
    required this.shortfall,
  });

  final bool feasible;
  final int totalCapacity;
  final int shortfall;
}

final class CostingToolOutput {
  const CostingToolOutput({required this.costing});
  final dom.CostingResult costing;
}

final class MonitorOutput {
  const MonitorOutput({
    required this.forecast,
    required this.openAlertsCreated,
    required this.orderDaysLate,
  });

  final dom.OrderForecast forecast;
  final int openAlertsCreated;
  final int? orderDaysLate;
}

final class LedgerToolOutput {
  const LedgerToolOutput({
    required this.ledgerId,
    required this.deviceResultHash,
    required this.lines,
  });

  final String ledgerId;
  final String deviceResultHash;
  final List<dom.LedgerLine> lines;
}

final class ExplainLineOutput {
  const ExplainLineOutput({required this.textTa, required this.textEn});
  final String textTa;
  final String textEn;
}

final class _ToolMeta {
  const _ToolMeta({
    required this.name,
    required this.allowedRoles,
    required this.isMoneyTool,
    required this.cloudAllowed,
    required this.description,
    required this.parametersSchema,
  });

  final String name;
  final Set<dom.Role> allowedRoles;
  final bool isMoneyTool;
  final bool cloudAllowed;
  final String description;
  final Map<String, Object?> parametersSchema;
}

/// Deterministic executor for all 16 typed Kuralvi tools (`docs/07` §3,
/// `shared/schemas/tools/*.json`). Writes exclusively via [OpWriter].
final class AgentToolExecutor {
  AgentToolExecutor({
    required KuralviDatabase db,
    required OpWriter opWriter,
    DateTime Function()? nowProvider,
  }) : _db = db,
       _opWriter = opWriter,
       _nowProvider = nowProvider ?? DateTime.now {
    _gate = ApprovalGate(
      db: _db,
      opWriter: _opWriter,
      nowProvider: _nowProvider,
    );
  }

  final KuralviDatabase _db;
  final OpWriter _opWriter;
  final DateTime Function() _nowProvider;
  late final ApprovalGate _gate;

  static const Map<String, _ToolMeta> _registry = <String, _ToolMeta>{
    'create_order_draft': _ToolMeta(
      name: 'create_order_draft',
      allowedRoles: <dom.Role>{dom.Role.leader},
      isMoneyTool: false,
      cloudAllowed: false,
      description: 'Create a draft SHG order without committing.',
      parametersSchema: <String, Object?>{
        'type': 'object',
        'required': ['product', 'quantity', 'deadline', 'price_paise'],
      },
    ),
    'check_feasibility': _ToolMeta(
      name: 'check_feasibility',
      allowedRoles: <dom.Role>{
        dom.Role.leader,
        dom.Role.approver,
        dom.Role.operator,
      },
      isMoneyTool: false,
      cloudAllowed: true,
      description: 'Check group capacity feasibility against deadline.',
      parametersSchema: <String, Object?>{
        'type': 'object',
        'required': ['order_id'],
      },
    ),
    'cost_order': _ToolMeta(
      name: 'cost_order',
      allowedRoles: <dom.Role>{dom.Role.leader},
      isMoneyTool: true,
      cloudAllowed: false,
      description: 'Compute unit cost and margin from BOM in integer paise.',
      parametersSchema: <String, Object?>{
        'type': 'object',
        'required': ['order_id', 'bom'],
      },
    ),
    'confirm_order': _ToolMeta(
      name: 'confirm_order',
      allowedRoles: <dom.Role>{dom.Role.leader},
      isMoneyTool: false,
      cloudAllowed: false,
      description: 'Confirm a draft order.',
      parametersSchema: <String, Object?>{
        'type': 'object',
        'required': ['order_id'],
      },
    ),
    'propose_allocation': _ToolMeta(
      name: 'propose_allocation',
      allowedRoles: <dom.Role>{dom.Role.leader},
      isMoneyTool: false,
      cloudAllowed: true,
      description: 'Propose capacity-weighted allocation with 24h expiry.',
      parametersSchema: <String, Object?>{
        'type': 'object',
        'required': ['order_id'],
      },
    ),
    'record_progress': _ToolMeta(
      name: 'record_progress',
      allowedRoles: <dom.Role>{
        dom.Role.member,
        dom.Role.leader,
        dom.Role.approver,
        dom.Role.operator,
      },
      isMoneyTool: false,
      cloudAllowed: false,
      description: 'Append an immutable member production progress entry.',
      parametersSchema: <String, Object?>{
        'type': 'object',
        'required': ['order_id', 'member_id', 'units', 'date'],
      },
    ),
    'monitor_order': _ToolMeta(
      name: 'monitor_order',
      allowedRoles: <dom.Role>{
        dom.Role.leader,
        dom.Role.approver,
        dom.Role.operator,
      },
      isMoneyTool: false,
      cloudAllowed: true,
      description: 'Run deterministic forecast and open delay alerts.',
      parametersSchema: <String, Object?>{
        'type': 'object',
        'required': ['order_id'],
      },
    ),
    'propose_reassignment': _ToolMeta(
      name: 'propose_reassignment',
      allowedRoles: <dom.Role>{dom.Role.leader},
      isMoneyTool: false,
      cloudAllowed: false,
      description: 'Propose load reassignment within donors spare capacity.',
      parametersSchema: <String, Object?>{
        'type': 'object',
        'required': ['order_id'],
      },
    ),
    'draft_buyer_extension': _ToolMeta(
      name: 'draft_buyer_extension',
      allowedRoles: <dom.Role>{dom.Role.leader},
      isMoneyTool: false,
      cloudAllowed: false,
      description: 'Draft sandbox buyer deadline extension request.',
      parametersSchema: <String, Object?>{
        'type': 'object',
        'required': ['order_id'],
      },
    ),
    'compute_ledger': _ToolMeta(
      name: 'compute_ledger',
      allowedRoles: <dom.Role>{dom.Role.leader},
      isMoneyTool: true,
      cloudAllowed: false,
      description: 'Compute deterministic payout ledger in integer paise.',
      parametersSchema: <String, Object?>{
        'type': 'object',
        'required': ['order_id'],
      },
    ),
    'publish_ledger': _ToolMeta(
      name: 'publish_ledger',
      allowedRoles: <dom.Role>{dom.Role.leader},
      isMoneyTool: true,
      cloudAllowed: false,
      description: 'Publish draft ledger and open member dispute window.',
      parametersSchema: <String, Object?>{
        'type': 'object',
        'required': ['ledger_id'],
      },
    ),
    'explain_line': _ToolMeta(
      name: 'explain_line',
      allowedRoles: <dom.Role>{
        dom.Role.member,
        dom.Role.leader,
        dom.Role.approver,
        dom.Role.operator,
      },
      isMoneyTool: false,
      cloudAllowed: true,
      description: 'Explain a ledger line breakdown in Tamil and English.',
      parametersSchema: <String, Object?>{
        'type': 'object',
        'required': ['ledger_line_id'],
      },
    ),
    'open_dispute': _ToolMeta(
      name: 'open_dispute',
      allowedRoles: <dom.Role>{
        dom.Role.member,
        dom.Role.leader,
        dom.Role.approver,
      },
      isMoneyTool: true,
      cloudAllowed: false,
      description: 'Open a member count/rate dispute on a ledger line.',
      parametersSchema: <String, Object?>{
        'type': 'object',
        'required': ['ledger_line_id', 'reason'],
      },
    ),
    'resolve_dispute': _ToolMeta(
      name: 'resolve_dispute',
      allowedRoles: <dom.Role>{dom.Role.leader, dom.Role.approver},
      isMoneyTool: true,
      cloudAllowed: false,
      description: 'Resolve an open dispute with audited compensating line.',
      parametersSchema: <String, Object?>{
        'type': 'object',
        'required': ['dispute_id', 'resolution', 'note'],
      },
    ),
    'record_approval': _ToolMeta(
      name: 'record_approval',
      allowedRoles: <dom.Role>{
        dom.Role.leader,
        dom.Role.approver,
        dom.Role.member,
      },
      isMoneyTool: true,
      cloudAllowed: false,
      description: 'Record a PIN-verified two-person quorum approval.',
      parametersSchema: <String, Object?>{
        'type': 'object',
        'required': ['ledger_id', 'decision', 'pin_verified'],
      },
    ),
    'request_release': _ToolMeta(
      name: 'request_release',
      allowedRoles: <dom.Role>{dom.Role.leader},
      isMoneyTool: true,
      cloudAllowed: false,
      description: 'Server-only payout release initiation.',
      parametersSchema: <String, Object?>{
        'type': 'object',
        'required': ['ledger_id'],
      },
    ),
  };

  /// Pace anomaly guard (`docs/16` §1 threat #4): flags progress entries that
  /// exceed 2x the member's usual daily rate or push cumulative progress past
  /// allocated capacity.
  static bool isPaceAnomaly({
    required int entryUnits,
    required int memberDailyRate,
    required int allocatedUnits,
    required int cumulativeUnits,
  }) {
    final usual = math.max(1, memberDailyRate);
    return entryUnits > 2 * usual ||
        (allocatedUnits > 0 && cumulativeUnits > allocatedUnits);
  }

  /// Exposes ONLY non-money, device-safe read/proposal tools to cloud LLMs.
  static List<Map<String, Object?>> cloudToolSchemaManifest() {
    return [
      for (final meta in _registry.values)
        if (meta.cloudAllowed && !meta.isMoneyTool)
          <String, Object?>{
            'name': meta.name,
            'description': meta.description,
            'parameters': meta.parametersSchema,
          },
    ];
  }

  dom.DomainError? _authorize(String toolName, ToolActor actor) {
    final meta = _registry[toolName];
    if (meta == null) {
      return dom.DomainError(
        code: dom.DomainErrorCode.validation,
        message: 'Unknown tool: $toolName',
      );
    }
    if (actor.fromLlm && meta.isMoneyTool) {
      return dom.DomainError(
        code: dom.DomainErrorCode.notAuthorised,
        message: 'Money tool $toolName cannot be invoked from an LLM call.',
      );
    }
    if (!meta.allowedRoles.contains(actor.role)) {
      return dom.DomainError(
        code: dom.DomainErrorCode.notAuthorised,
        message: '${actor.role.name} cannot run $toolName.',
      );
    }
    return null;
  }

  dom.DomainError? _checkKeys(
    Map<String, Object?> input, {
    required Set<String> requiredKeys,
    required Set<String> allowedKeys,
  }) {
    for (final req in requiredKeys) {
      if (!input.containsKey(req) || input[req] == null) {
        return dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Missing required field: $req',
        );
      }
    }
    for (final k in input.keys) {
      if (!allowedKeys.contains(k)) {
        return dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Unexpected field: $k',
        );
      }
    }
    return null;
  }

  Future<dom.Result<ToolResult<OrderDraftOutput>>> createOrderDraft({
    required ToolActor actor,
    required Map<String, Object?> input,
  }) async {
    final authErr = _authorize('create_order_draft', actor);
    if (authErr != null) return dom.Err(authErr);
    final keyErr = _checkKeys(
      input,
      requiredKeys: const {'product', 'quantity', 'deadline', 'price_paise'},
      allowedKeys: const {
        'product',
        'quantity',
        'deadline',
        'price_paise',
        'buyer',
        'rate_paise_per_unit',
      },
    );
    if (keyErr != null) return dom.Err(keyErr);

    final product = (input['product']! as String).trim();
    final qty = (input['quantity']! as num).toInt();
    final deadline = (input['deadline']! as String).trim();
    final pricePaise = (input['price_paise']! as num).toInt();
    final buyer = input['buyer'] as String?;
    final ratePaise = (input['rate_paise_per_unit'] as num?)?.toInt();

    if (product.isEmpty || product.length > 80 || qty < 1 || pricePaise < 1) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Invalid product, quantity, or price.',
        ),
      );
    }

    final id = await _opWriter.createOrder(
      profileId: actor.profileId,
      groupId: actor.groupId,
      productName: product,
      productNameTa: product,
      quantity: qty,
      orderValuePaise: pricePaise,
      deadline: deadline,
      status: dom.OrderStatus.draft.name,
      intakeChannel: 'voice',
      ratePaisePerUnit: ratePaise ?? (pricePaise ~/ qty),
      buyerName: buyer,
    );
    return dom.Ok(
      ToolResult(
        data: OrderDraftOutput(orderId: id),
        spokenTa:
            '$product ஆர்டர் $qty எண்ணிக்கையில் வரைவாகச் சேமிக்கப்பட்டது.',
        spokenEn: 'Saved draft order for $qty x $product.',
      ),
    );
  }

  Future<dom.Result<ToolResult<FeasibilityOutput>>> checkFeasibility({
    required ToolActor actor,
    required Map<String, Object?> input,
  }) async {
    final authErr = _authorize('check_feasibility', actor);
    if (authErr != null) return dom.Err(authErr);
    final keyErr = _checkKeys(
      input,
      requiredKeys: const {'order_id'},
      allowedKeys: const {'order_id', 'available_days'},
    );
    if (keyErr != null) return dom.Err(keyErr);

    final order = await _db.getOrderById(input['order_id']! as String);
    if (order == null || order.groupId != actor.groupId) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Order not found in group.',
        ),
      );
    }
    final members = await _db.getMembersForGroup(actor.groupId);
    final now = _nowProvider().toUtc();
    final rawDeadline = DateTime.parse(order.deadline);
    final deadlineUtc = DateTime.utc(
      rawDeadline.year,
      rawDeadline.month,
      rawDeadline.day,
    );
    final availDays =
        (input['available_days'] as num?)?.toInt() ??
        math.max(
          1,
          deadlineUtc
              .difference(DateTime.utc(now.year, now.month, now.day))
              .inDays,
        );
    final caps = [
      for (final m in members)
        dom.MemberCapacity(
          memberId: m.id,
          name: m.displayName,
          dailyRateUnits: m.dailyRateUnits,
          availableDays: availDays,
          capacityUnits: m.dailyRateUnits * availDays,
        ),
    ];
    final totalCap = caps.fold<int>(0, (s, c) => s + c.capacityUnits);
    final feasible = dom.checkCapacityFeasible(
      members: caps,
      quantity: order.quantity,
    );
    final shortfall = math.max(0, order.quantity - totalCap);

    return dom.Ok(
      ToolResult(
        data: FeasibilityOutput(
          feasible: feasible,
          totalCapacity: totalCap,
          shortfall: shortfall,
        ),
        spokenTa: feasible
            ? 'குழு திறன் $totalCap உள்ளதால் ஆர்டர் சாத்தியம்.'
            : 'திறன் $shortfall குறைகிறது.',
        spokenEn: feasible
            ? 'Order is feasible (capacity $totalCap).'
            : 'Capacity short by $shortfall units.',
      ),
    );
  }

  Future<dom.Result<ToolResult<CostingToolOutput>>> costOrderTool({
    required ToolActor actor,
    required Map<String, Object?> input,
    int otherFixedPaise = 0,
    int? ratePaisePerUnit,
    int groupFundPct = 0,
  }) async {
    final authErr = _authorize('cost_order', actor);
    if (authErr != null) return dom.Err(authErr);
    final keyErr = _checkKeys(
      input,
      requiredKeys: const {'order_id', 'bom'},
      allowedKeys: const {
        'order_id',
        'bom',
        'other_fixed_paise',
        'rate_paise_per_unit',
        'group_fund_pct',
      },
    );
    if (keyErr != null) return dom.Err(keyErr);

    final order = await _db.getOrderById(input['order_id']! as String);
    if (order == null || order.groupId != actor.groupId) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Order not found in group.',
        ),
      );
    }

    final rawBom = input['bom']! as List<Object?>;
    final bomItems = <dom.BomLine>[];
    for (final entry in rawBom) {
      final m = (entry! as Map).map((k, v) => MapEntry(k.toString(), v));
      final qtyNum = m['qty_per_unit']! as num;
      bomItems.add(
        dom.BomLine(
          item: (m['item']! as String).trim(),
          qtyPerUnitMilli: (qtyNum * 1000).round(),
          unitPricePaise: (m['unit_price_paise']! as num).toInt(),
        ),
      );
    }

    final resolvedFixed =
        (input['other_fixed_paise'] as num?)?.toInt() ?? otherFixedPaise;
    final resolvedRate =
        (input['rate_paise_per_unit'] as num?)?.toInt() ??
        ratePaisePerUnit ??
        order.ratePaisePerUnit ??
        (order.orderValuePaise ~/ order.quantity);
    final resolvedFundPct =
        (input['group_fund_pct'] as num?)?.toInt() ?? groupFundPct;

    final costRes = dom.costOrder(
      orderValuePaise: order.orderValuePaise,
      quantity: order.quantity,
      bomLines: bomItems,
      ratePaisePerUnit: resolvedRate,
      otherFixedPaise: resolvedFixed,
      groupFundPct: resolvedFundPct,
    );

    return switch (costRes) {
      dom.Err(:final error) => dom.Err(error),
      dom.Ok(:final value) => () async {
        final snapshot = jsonEncode(<String, Object?>{
          'unit_cost_paise': value.unitCostPaise,
          'offered_per_unit_paise': value.offeredPerUnitPaise,
          'status': value.status.wireName,
          'suggested_price_per_unit_paise': value.suggestedPricePerUnitPaise,
        });
        await _opWriter.updateOrderDetails(
          profileId: actor.profileId,
          groupId: actor.groupId,
          orderId: order.id,
          costingSnapshotJson: snapshot,
          newRatePaisePerUnit: resolvedRate,
        );
        await _opWriter.createPayoutRule(
          profileId: actor.profileId,
          groupId: actor.groupId,
          orderId: order.id,
          ruleJson: jsonEncode(<String, Object?>{
            'mode': 'piece_rate',
            'rate_paise': resolvedRate,
            'group_fund_pct': resolvedFundPct,
            'unit_material_paise': value.unitMaterialPaise,
            'overhead_paise': resolvedFixed,
          }),
          ruleVersion: 1,
        );
        return dom.Ok(
          ToolResult(
            data: CostingToolOutput(costing: value),
            spokenTa:
                'ஒரு அலகுக்கு செலவு ${value.unitCostPaise ~/ 100} ரூபாய்.',
            spokenEn:
                'Unit cost ${(value.unitCostPaise / 100).toStringAsFixed(0)} '
                'INR (${value.status.wireName}).',
          ),
        );
      }(),
    };
  }

  Future<dom.Result<ToolResult<String>>> confirmOrder({
    required ToolActor actor,
    required Map<String, Object?> input,
  }) async {
    final authErr = _authorize('confirm_order', actor);
    if (authErr != null) return dom.Err(authErr);
    if (!actor.pinVerified) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.notAuthorised,
          message: 'PIN verification required to confirm order.',
        ),
      );
    }
    final keyErr = _checkKeys(
      input,
      requiredKeys: const {'order_id'},
      allowedKeys: const {'order_id'},
    );
    if (keyErr != null) return dom.Err(keyErr);

    final order = await _db.getOrderById(input['order_id']! as String);
    if (order == null || order.groupId != actor.groupId) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Order not found.',
        ),
      );
    }
    final fromStatus = dom.OrderStatus.values.firstWhere(
      (s) => s.name == order.status,
      orElse: () => dom.OrderStatus.draft,
    );
    final tr = dom.OrderStateMachine.transition(
      fromStatus,
      dom.OrderStatus.confirmed,
      const dom.OrderTransitionContext(),
    );
    if (tr is dom.Err<dom.OrderStatus>) return dom.Err(tr.error);

    await _opWriter.updateOrderStatus(
      profileId: actor.profileId,
      groupId: actor.groupId,
      orderId: order.id,
      newStatus: dom.OrderStatus.confirmed.name,
    );
    return dom.Ok(
      ToolResult(
        data: order.id,
        spokenTa: 'ஆர்டர் உறுதிப்படுத்தப்பட்டது.',
        spokenEn: 'Order confirmed.',
      ),
    );
  }

  Future<dom.Result<ToolResult<AllocationProposalPayload>>>
  proposeAllocationTool({
    required ToolActor actor,
    required Map<String, Object?> input,
  }) async {
    final authErr = _authorize('propose_allocation', actor);
    if (authErr != null) return dom.Err(authErr);
    final keyErr = _checkKeys(
      input,
      requiredKeys: const {'order_id'},
      allowedKeys: const {'order_id', 'available_days', 'fairness_cap_bps'},
    );
    if (keyErr != null) return dom.Err(keyErr);

    final res = await _gate.regenerateProposalForOrder(
      orderId: input['order_id']! as String,
      groupId: actor.groupId,
      actorProfileId: actor.profileId,
      kind: ProposalKind.allocation.name,
      availableDaysOverride: (input['available_days'] as num?)?.toInt(),
      fairnessCapBpsOverride: (input['fairness_cap_bps'] as num?)?.toInt(),
    );
    return switch (res) {
      dom.Err(:final error) => dom.Err(error),
      dom.Ok(:final value) => () {
        final rec = value as AllocationProposalRecord;
        return dom.Ok(
          ToolResult(
            data: rec.payload,
            proposal: rec,
            spokenTa:
                '${rec.payload.totalAllocated} அலகுகள் ஒதுக்கீட்டு '
                'பரிந்துரை தயாராக உள்ளது.',
            spokenEn:
                'Allocation proposal for ${rec.payload.totalAllocated} '
                'units ready.',
          ),
        );
      }(),
    };
  }

  Future<dom.Result<ToolResult<String>>> recordProgress({
    required ToolActor actor,
    required Map<String, Object?> input,
    String channel = 'voice',
    String? witnessConsentId,
  }) async {
    final authErr = _authorize('record_progress', actor);
    if (authErr != null) return dom.Err(authErr);
    final keyErr = _checkKeys(
      input,
      requiredKeys: const {'order_id', 'member_id', 'units', 'date'},
      allowedKeys: const {'order_id', 'member_id', 'units', 'date', 'note'},
    );
    if (keyErr != null) return dom.Err(keyErr);

    final orderId = input['order_id']! as String;
    final memberId = input['member_id']! as String;
    final units = (input['units']! as num).toInt();
    final date = input['date']! as String;

    if (units < 1 || units > 5000) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Progress units must be between 1 and 5000.',
        ),
      );
    }

    final isSelf = actor.profileId == memberId;
    final isOperatorWitnessed =
        (actor.role == dom.Role.leader ||
            actor.role == dom.Role.approver ||
            actor.role == dom.Role.operator) &&
        (witnessConsentId != null && witnessConsentId.isNotEmpty);
    if (!isSelf && !isOperatorWitnessed) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.notAuthorised,
          message:
              'Member self-report or assisted report with witness consent '
              'required.',
        ),
      );
    }

    final order = await _db.getOrderById(orderId);
    if (order == null || order.groupId != actor.groupId) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Order not found.',
        ),
      );
    }

    final entryId = await _opWriter.appendProgressEntry(
      profileId: actor.profileId,
      groupId: actor.groupId,
      orderId: orderId,
      memberId: memberId,
      workDate: date,
      units: units,
      channel: channel,
      reportedByProfileId: actor.profileId,
      transcript: input['note'] as String?,
    );

    if (order.status == dom.OrderStatus.allocated.name) {
      await _opWriter.updateOrderStatus(
        profileId: actor.profileId,
        groupId: actor.groupId,
        orderId: orderId,
        newStatus: dom.OrderStatus.inProgress.name,
        actorKind: 'system',
      );
    }

    return dom.Ok(
      ToolResult(
        data: entryId,
        spokenTa: '$units அலகுகள் பதிவு செய்யப்பட்டது.',
        spokenEn: 'Recorded $units units for $memberId.',
      ),
    );
  }

  Future<dom.Result<ToolResult<MonitorOutput>>> monitorOrder({
    required ToolActor actor,
    required Map<String, Object?> input,
  }) async {
    final authErr = _authorize('monitor_order', actor);
    if (authErr != null) return dom.Err(authErr);
    final keyErr = _checkKeys(
      input,
      requiredKeys: const {'order_id'},
      allowedKeys: const {'order_id'},
    );
    if (keyErr != null) return dom.Err(keyErr);

    final orderId = input['order_id']! as String;
    final order = await _db.getOrderById(orderId);
    if (order == null || order.groupId != actor.groupId) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Order not found.',
        ),
      );
    }

    final allocs = await _db.getAllocationLinesForOrder(orderId);
    if (allocs.isEmpty) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Cannot monitor order without allocations.',
        ),
      );
    }
    final maxVer = allocs.map((a) => a.allocationVersion).reduce(math.max);
    final activeAllocs = allocs
        .where((a) => a.allocationVersion == maxVer)
        .toList();
    final progress = await _db.getProgressEntriesForOrder(orderId);
    final now = _nowProvider().toUtc();

    final inputs = buildForecastInputs(
      order: order,
      activeAllocs: activeAllocs,
      progress: progress,
      nowUtc: now,
    );

    final fcRes = dom.forecastOrder(
      members: inputs.memberProgress,
      daysElapsed: inputs.elapsedDays,
      daysRemaining: inputs.remainingDays,
    );
    if (fcRes is dom.Err<dom.OrderForecast>) return dom.Err(fcRes.error);
    final fc = (fcRes as dom.Ok<dom.OrderForecast>).value;

    var createdAlerts = 0;
    if (fc.alertRequired) {
      final existingAlerts = await _db.getDelayAlertsForOrder(orderId);
      final openMemberIds = {
        for (final a in existingAlerts)
          if (a.status == 'open') a.memberId,
      };
      for (final m in fc.members) {
        if (m.atRisk && !openMemberIds.contains(m.memberId)) {
          final daysLate = m.daysLate ?? inputs.remainingDays;
          final etaDate = now.add(
            Duration(days: inputs.remainingDays + daysLate),
          );
          await _opWriter.createDelayAlert(
            profileId: actor.profileId,
            groupId: actor.groupId,
            orderId: orderId,
            memberId: m.memberId,
            forecastFinish: _fmtDate(etaDate),
            daysLate: daysLate,
            severity: daysLate >= 3 ? 'high' : 'medium',
          );
          createdAlerts += 1;
        }
      }
    }

    return dom.Ok(
      ToolResult(
        data: MonitorOutput(
          forecast: fc,
          openAlertsCreated: createdAlerts,
          orderDaysLate: fc.orderDaysLate,
        ),
        spokenTa: fc.alertRequired
            ? 'ஆர்டர் ${fc.orderDaysLate} நாட்கள் தாமதமாக வாய்ப்புள்ளது.'
            : 'ஆர்டர் நேரப்படி நடக்கிறது.',
        spokenEn: fc.alertRequired
            ? 'Order risks ${fc.orderDaysLate} days delay.'
            : 'Order is on track.',
      ),
    );
  }

  Future<dom.Result<ToolResult<ReassignmentProposalPayload>>>
  proposeReassignmentTool({
    required ToolActor actor,
    required Map<String, Object?> input,
  }) async {
    final authErr = _authorize('propose_reassignment', actor);
    if (authErr != null) return dom.Err(authErr);
    final keyErr = _checkKeys(
      input,
      requiredKeys: const {'order_id'},
      allowedKeys: const {'order_id', 'behind_member_id', 'reason'},
    );
    if (keyErr != null) return dom.Err(keyErr);

    final orderId = input['order_id']! as String;
    final propRes = await _gate.regenerateProposalForOrder(
      orderId: orderId,
      groupId: actor.groupId,
      actorProfileId: actor.profileId,
      kind: ProposalKind.reassignment.name,
      behindMemberId: input['behind_member_id'] as String?,
      noteEn: input['reason'] as String?,
    );
    return switch (propRes) {
      dom.Err(:final error) => dom.Err(error),
      dom.Ok(:final value) => () {
        final rec = value as ReassignmentProposalRecord;
        return dom.Ok(
          ToolResult(
            data: rec.payload,
            proposal: rec,
            spokenTa: rec.payload.reassignment.suggestBuyerExtension
                ? 'உறுப்பினர் திறன் போதாது; வாங்குபவரிடம் அவகாசம் '
                      'கேட்கப் பரிந்துரைக்கிறேன்.'
                : '${rec.payload.reassignment.moves.length} மாற்றங்களுடன் '
                      'மறு ஒதுக்கீடு தயாராக உள்ளது.',
            spokenEn: rec.payload.reassignment.suggestBuyerExtension
                ? 'Capacity short after donors; suggest buyer extension.'
                : 'Reassignment ready '
                      '(${rec.payload.reassignment.moves.length} moves).',
          ),
        );
      }(),
    };
  }

  Future<dom.Result<ToolResult<BuyerExtensionPayload>>>
  draftBuyerExtensionTool({
    required ToolActor actor,
    required Map<String, Object?> input,
  }) async {
    final authErr = _authorize('draft_buyer_extension', actor);
    if (authErr != null) return dom.Err(authErr);
    final keyErr = _checkKeys(
      input,
      requiredKeys: const {'order_id'},
      allowedKeys: const {'order_id', 'days', 'reason'},
    );
    if (keyErr != null) return dom.Err(keyErr);

    final orderId = input['order_id']! as String;
    final days = (input['days'] as num?)?.toInt() ?? 3;
    final reason = input['reason'] as String? ?? 'Production pace adjustment';
    final res = await _gate.regenerateProposalForOrder(
      orderId: orderId,
      groupId: actor.groupId,
      actorProfileId: actor.profileId,
      kind: ProposalKind.buyerExtension.name,
      extensionDays: days,
      noteEn: '[SANDBOX] Requesting $days-day extension: $reason',
      noteTa: '[SANDBOX] $days நாள் அவகாசம் கோரும் வரைவு: $reason',
    );
    return switch (res) {
      dom.Err(:final error) => dom.Err(error),
      dom.Ok(:final value) => () {
        final rec = value as BuyerExtensionProposalRecord;
        return dom.Ok(
          ToolResult(
            data: rec.payload,
            proposal: rec,
            spokenTa: rec.payload.messageTa,
            spokenEn: rec.payload.messageEn,
          ),
        );
      }(),
    };
  }

  Future<dom.Result<ToolResult<LedgerToolOutput>>> computeLedgerTool({
    required ToolActor actor,
    required Map<String, Object?> input,
  }) async {
    final authErr = _authorize('compute_ledger', actor);
    if (authErr != null) return dom.Err(authErr);
    if (!actor.pinVerified) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.notAuthorised,
          message: 'PIN verification required to compute ledger.',
        ),
      );
    }
    final keyErr = _checkKeys(
      input,
      requiredKeys: const {'order_id'},
      allowedKeys: const {'order_id'},
    );
    if (keyErr != null) return dom.Err(keyErr);

    final orderId = input['order_id']! as String;
    final order = await _db.getOrderById(orderId);
    final ruleRow = await _db.getPayoutRuleForOrder(orderId);
    if (order == null || ruleRow == null || order.groupId != actor.groupId) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Order or payout rule not found.',
        ),
      );
    }

    final ruleMap = (jsonDecode(ruleRow.ruleJson) as Map).map(
      (k, v) => MapEntry(k.toString(), v),
    );
    final Map<String, Object?> costingSnap;
    if (order.costingSnapshotJson != null &&
        order.costingSnapshotJson!.trim().isNotEmpty) {
      var parsedSnap = const <String, Object?>{};
      try {
        final decoded = jsonDecode(order.costingSnapshotJson!);
        if (decoded is Map) {
          parsedSnap = decoded.map((k, v) => MapEntry(k.toString(), v));
        }
      } on FormatException catch (_) {}
      costingSnap = parsedSnap;
    } else {
      costingSnap = const <String, Object?>{};
    }

    final bomRows = await _db.getBomLinesForOrder(orderId);
    final bomMaterials = bomRows.fold<int>(
      0,
      (sum, b) =>
          sum +
          (((b.qtyPerUnitMilli * b.unitPricePaise) ~/ 1000) * order.quantity),
    );
    final unitMatPaise = (ruleMap['unit_material_paise'] as num?)?.toInt() ?? 0;
    final materialsCost =
        (ruleMap['materials_paise'] as num?)?.toInt() ??
        (costingSnap['materials_paise'] as num?)?.toInt() ??
        (bomMaterials > 0 ? bomMaterials : unitMatPaise * order.quantity);
    final overheadPaise =
        (ruleMap['other_expenses_paise'] as num?)?.toInt() ??
        (ruleMap['overhead_paise'] as num?)?.toInt() ??
        (costingSnap['other_expenses_paise'] as num?)?.toInt() ??
        0;
    final leaderStipendPaise =
        (ruleMap['leader_stipend_paise'] as num?)?.toInt() ??
        (costingSnap['leader_stipend_paise'] as num?)?.toInt() ??
        0;
    final groupFundPct = (ruleMap['group_fund_pct'] as num?)?.toInt() ?? 0;
    final ratePaise =
        (ruleMap['rate_paise'] as num?)?.toInt() ?? order.ratePaisePerUnit ?? 0;
    final ruleType =
        (ruleMap['rule_type'] as String?) ??
        (ruleMap['mode'] as String?) ??
        'piece_rate';
    final deductionsAllowed =
        (ruleMap['deductions_allowed'] as List<Object?>?)
            ?.map((e) => e.toString())
            .toList() ??
        const <String>['advance'];
    final includeZero =
        (ruleMap['include_zero_unit_members'] as bool?) ?? false;
    final rawAdj = ruleMap['member_adjustments'];
    final adjMap = rawAdj is Map
        ? rawAdj.map((k, v) => MapEntry(k.toString(), v))
        : const <String, Object?>{};

    final members = await _db.getMembersForGroup(actor.groupId);
    final nameMap = {for (final m in members) m.id: m.displayName};
    final allocs = await _db.getAllocationLinesForOrder(orderId);
    final maxVer = allocs.isEmpty
        ? 0
        : allocs.map((a) => a.allocationVersion).reduce(math.max);
    final allocMap = {
      for (final a in allocs)
        if (a.allocationVersion == maxVer) a.memberId: a.units,
    };

    final progress = await _db.getProgressEntriesForOrder(orderId);
    final unitsByMember = <String, int>{};
    for (final p in progress) {
      final accepted = p.acceptedUnits ?? p.units;
      unitsByMember[p.memberId] = (unitsByMember[p.memberId] ?? 0) + accepted;
    }

    final seenIds = <String>{
      ...unitsByMember.keys,
      ...adjMap.keys,
      if (includeZero)
        for (final m in members)
          if (m.role != dom.Role.operator.name) m.id,
    }.toList()..sort();

    final ledgerMembers = <dom.LedgerMemberInput>[];
    for (final mid in seenIds) {
      final rawMemberAdj = adjMap[mid];
      final memberAdj = rawMemberAdj is Map
          ? rawMemberAdj.map((k, v) => MapEntry(k.toString(), v))
          : const <String, Object?>{};
      final rawDeds =
          memberAdj['deductions'] as List<Object?>? ?? const <Object?>[];
      final deds = <dom.DeductionInput>[
        for (final d in rawDeds)
          if (d is Map)
            dom.DeductionInput(
              type: (d['type'] as String?) ?? '',
              amountPaise: (d['amount_paise'] as num?)?.toInt() ?? 0,
              approvalId: d['approval_id'] as String?,
            ),
      ];
      final bonus = (memberAdj['bonus_paise'] as num?)?.toInt() ?? 0;
      ledgerMembers.add(
        dom.LedgerMemberInput(
          memberId: mid,
          name: nameMap[mid] ?? mid,
          acceptedUnits: unitsByMember[mid] ?? 0,
          allocatedUnits: allocMap[mid] ?? (unitsByMember[mid] ?? 0),
          deductions: deds,
          bonusPaise: bonus,
        ),
      );
    }

    final ledgerRes = dom.computeLedger(
      orderValuePaise: order.orderValuePaise,
      materialsPaise: materialsCost,
      otherExpensesPaise: overheadPaise,
      leaderStipendPaise: leaderStipendPaise,
      rule: dom.PayoutRule(
        ruleType: ruleType,
        ruleVersion: ruleRow.ruleVersion,
        ratePaise: ratePaise,
        groupFundPct: groupFundPct,
        deductionsAllowed: deductionsAllowed,
        includeZeroUnitMembers: includeZero,
      ),
      members: ledgerMembers,
    );

    return switch (ledgerRes) {
      dom.Err(:final error) => dom.Err(error),
      dom.Ok(:final value) => () async {
        final hash = dom.canonicalLedgerHash(value);
        final existingLedger = await _db.getLedgerForOrder(orderId);
        final String ledgerId;
        if (existingLedger == null) {
          ledgerId = await _opWriter.createLedger(
            profileId: actor.profileId,
            groupId: actor.groupId,
            orderId: orderId,
            ruleVersion: ruleRow.ruleVersion,
            poolPaise: value.poolPaise,
            totalGrossPaise: value.totalGrossPaise,
            totalNetPaise: value.totalNetPaise,
            residualToFundPaise: value.residualToFundPaise,
            inputHash: 'v${ruleRow.ruleVersion}:${order.quantity}',
            deviceResultHash: hash,
            status: 'draft',
          );
          for (final line in value.lines) {
            await _opWriter.appendLedgerLine(
              profileId: actor.profileId,
              groupId: actor.groupId,
              ledgerId: ledgerId,
              memberId: line.memberId,
              kind: line.kind,
              units: line.units,
              ratePaise: line.ratePaise,
              amountPaise: line.amountPaise,
              explanationTa: line.explanationTa,
              explanationEn: line.explanationEn,
            );
          }
        } else {
          ledgerId = existingLedger.id;
          await _reconcileLedgerRows(
            actor: actor,
            ledgerId: ledgerId,
            computed: value,
            hash: hash,
          );
        }
        return dom.Ok(
          ToolResult(
            data: LedgerToolOutput(
              ledgerId: ledgerId,
              deviceResultHash: hash,
              lines: value.lines,
            ),
            spokenTa: 'பட்டுவாடா கணக்கு தயாரிக்கப்பட்டது.',
            spokenEn: 'Ledger computed (${value.lines.length} lines).',
          ),
        );
      }(),
    };
  }

  Future<dom.Result<ToolResult<String>>> publishLedgerTool({
    required ToolActor actor,
    required Map<String, Object?> input,
  }) async {
    final authErr = _authorize('publish_ledger', actor);
    if (authErr != null) return dom.Err(authErr);
    if (!actor.pinVerified) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.notAuthorised,
          message: 'PIN verification required to publish ledger.',
        ),
      );
    }
    final keyErr = _checkKeys(
      input,
      requiredKeys: const {'ledger_id'},
      allowedKeys: const {'ledger_id', 'dispute_window_seconds'},
    );
    if (keyErr != null) return dom.Err(keyErr);

    final ledgerId = input['ledger_id']! as String;
    final group = await _db.getGroupById(actor.groupId);
    var defaultWindow = 120;
    if (group != null) {
      try {
        final sMap = jsonDecode(group.settingsJson) as Map<String, dynamic>;
        defaultWindow =
            (sMap['dispute_window_seconds'] as num?)?.toInt() ?? 120;
      } on FormatException catch (_) {}
    }
    final windowSec =
        (input['dispute_window_seconds'] as num?)?.toInt() ?? defaultWindow;
    if (windowSec < 60) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Dispute window must be at least 60 seconds.',
        ),
      );
    }
    final ledger = await _db.getLedgerById(ledgerId);
    if (ledger == null || ledger.groupId != actor.groupId) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Ledger not found.',
        ),
      );
    }
    final nowMs = _nowProvider().toUtc().millisecondsSinceEpoch;
    final windowEndsMs = nowMs + windowSec * 1000;
    await _opWriter.updateLedgerState(
      profileId: actor.profileId,
      groupId: actor.groupId,
      ledgerId: ledgerId,
      newStatus: 'published',
      publishedAtMs: nowMs,
      disputeWindowEndsAtMs: windowEndsMs,
    );
    return dom.Ok(
      ToolResult(
        data: ledgerId,
        spokenTa:
            'பட்டுவாடா வெளியிடப்பட்டது. சரிபார்ப்பு நேரம் தொடங்கியுள்ளது.',
        spokenEn: 'Ledger published with ${windowSec}s dispute window.',
      ),
    );
  }

  Future<dom.Result<ToolResult<ExplainLineOutput>>> explainLineTool({
    required ToolActor actor,
    required Map<String, Object?> input,
  }) async {
    final authErr = _authorize('explain_line', actor);
    if (authErr != null) return dom.Err(authErr);
    final keyErr = _checkKeys(
      input,
      requiredKeys: const {'ledger_line_id'},
      allowedKeys: const {'ledger_line_id'},
    );
    if (keyErr != null) return dom.Err(keyErr);

    final line = await _db.getLedgerLineById(
      input['ledger_line_id']! as String,
    );
    if (line == null || line.groupId != actor.groupId) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Ledger line not found.',
        ),
      );
    }
    if (actor.role == dom.Role.member && line.memberId != actor.profileId) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.notAuthorised,
          message: 'Members can explain only their own ledger lines.',
        ),
      );
    }
    return dom.Ok(
      ToolResult(
        data: ExplainLineOutput(
          textTa: line.explanationTa,
          textEn: line.explanationEn,
        ),
        spokenTa: line.explanationTa,
        spokenEn: line.explanationEn,
      ),
    );
  }

  Future<dom.Result<ToolResult<String>>> openDisputeTool({
    required ToolActor actor,
    required Map<String, Object?> input,
  }) async {
    final authErr = _authorize('open_dispute', actor);
    if (authErr != null) return dom.Err(authErr);
    if (!actor.pinVerified) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.notAuthorised,
          message: 'PIN verification required to open dispute.',
        ),
      );
    }
    final keyErr = _checkKeys(
      input,
      requiredKeys: const {'ledger_line_id', 'reason'},
      allowedKeys: const {
        'ledger_line_id',
        'reason',
        'claimed_units',
        'voice_transcript',
      },
    );
    if (keyErr != null) return dom.Err(keyErr);

    final line = await _db.getLedgerLineById(
      input['ledger_line_id']! as String,
    );
    if (line == null || line.groupId != actor.groupId) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Ledger line not found.',
        ),
      );
    }
    if (actor.role == dom.Role.member && line.memberId != actor.profileId) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.notAuthorised,
          message: 'Members can dispute only their own ledger lines.',
        ),
      );
    }
    final raisedBy = line.memberId ?? actor.profileId;
    final disputeId = await _opWriter.createDispute(
      profileId: actor.profileId,
      groupId: actor.groupId,
      ledgerLineId: line.id,
      raisedByMemberId: raisedBy,
      reasonCode: input['reason']! as String,
      voiceTranscript: input['voice_transcript'] as String?,
      claimedUnits: (input['claimed_units'] as num?)?.toInt(),
    );
    // Opening a dispute automatically withdraws her prior ack (T-Q-2)
    await _opWriter.withdrawMemberAckForDispute(
      profileId: raisedBy,
      groupId: actor.groupId,
      ledgerId: line.ledgerId,
    );
    return dom.Ok(
      ToolResult(
        data: disputeId,
        spokenTa: 'உங்கள் கணக்கு சர்ச்சை பதிவு செய்யப்பட்டது.',
        spokenEn: 'Dispute recorded.',
      ),
    );
  }

  Future<dom.Result<ToolResult<String>>> resolveDisputeTool({
    required ToolActor actor,
    required Map<String, Object?> input,
  }) async {
    final authErr = _authorize('resolve_dispute', actor);
    if (authErr != null) return dom.Err(authErr);
    if (!actor.pinVerified) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.notAuthorised,
          message: 'PIN verification required to resolve dispute.',
        ),
      );
    }
    final keyErr = _checkKeys(
      input,
      requiredKeys: const {'dispute_id', 'resolution', 'note'},
      allowedKeys: const {
        'dispute_id',
        'resolution',
        'note',
        'adjustment_paise',
      },
    );
    if (keyErr != null) return dom.Err(keyErr);

    final dispute = await _db.getDisputeById(input['dispute_id']! as String);
    if (dispute == null || dispute.groupId != actor.groupId) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Dispute not found.',
        ),
      );
    }
    final resolution = input['resolution']! as String;
    final note = (input['note']! as String).trim();
    if (resolution == 'rejected' && note.isEmpty) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Rejection requires a note spoken to the member.',
        ),
      );
    }
    final adj = (input['adjustment_paise'] as num?)?.toInt() ?? 0;

    await _opWriter.resolveDisputeRecord(
      profileId: actor.profileId,
      groupId: actor.groupId,
      disputeId: dispute.id,
      newStatus: resolution,
      note: note,
    );

    final line = await _db.getLedgerLineById(dispute.ledgerLineId);
    if (resolution == 'accepted' && line != null) {
      final ledger = await _db.getLedgerById(line.ledgerId);
      if (ledger != null) {
        if (dispute.claimedUnits != null) {
          final currentProgress = await _db.getProgressEntriesForOrder(
            ledger.orderId,
          );
          final currentAccepted = currentProgress
              .where((p) => p.memberId == dispute.raisedByMemberId)
              .fold<int>(0, (s, p) => s + (p.acceptedUnits ?? p.units));
          final delta = dispute.claimedUnits! - currentAccepted;
          if (delta != 0) {
            await _opWriter.appendProgressAdjustment(
              profileId: actor.profileId,
              groupId: actor.groupId,
              orderId: ledger.orderId,
              memberId: dispute.raisedByMemberId,
              workDate: _fmtDate(_nowProvider().toUtc()),
              unitsDelta: delta,
              targetEntryId: line.id,
              reason: note.isEmpty ? 'Dispute accepted' : note,
            );
          }
        }
        await computeLedgerTool(
          actor: actor,
          input: <String, Object?>{'order_id': ledger.orderId},
        );
      }
    } else if (adj != 0 && line != null) {
      await _opWriter.appendLedgerLine(
        profileId: actor.profileId,
        groupId: actor.groupId,
        ledgerId: line.ledgerId,
        memberId: line.memberId,
        kind: 'adjustment',
        units: null,
        ratePaise: null,
        amountPaise: adj,
        explanationTa: 'சர்ச்சை தீர்வு: $note',
        explanationEn: 'Dispute adjustment: $note',
      );
    }
    return dom.Ok(
      ToolResult(
        data: dispute.id,
        spokenTa: resolution == 'rejected'
            ? 'சர்ச்சை நிராகரிக்கப்பட்டது: $note'
            : 'சர்ச்சை ஏற்கப்பட்டு கணக்கு புதுப்பிக்கப்பட்டது.',
        spokenEn: resolution == 'rejected'
            ? 'Dispute rejected: $note'
            : 'Dispute accepted and ledger recomputed.',
      ),
    );
  }

  Future<dom.Result<ToolResult<dom.QuorumResult>>> recordApprovalTool({
    required ToolActor actor,
    required Map<String, Object?> input,
  }) async {
    final authErr = _authorize('record_approval', actor);
    if (authErr != null) return dom.Err(authErr);
    if (!actor.pinVerified || !(input['pin_verified']! as bool)) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.notAuthorised,
          message: 'PIN verification required for payout approval.',
        ),
      );
    }
    final keyErr = _checkKeys(
      input,
      requiredKeys: const {'ledger_id', 'decision', 'pin_verified'},
      allowedKeys: const {'ledger_id', 'decision', 'pin_verified'},
    );
    if (keyErr != null) return dom.Err(keyErr);

    final ledgerId = input['ledger_id']! as String;
    final ledger = await _db.getLedgerById(ledgerId);
    if (ledger == null || ledger.groupId != actor.groupId) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.validation,
          message: 'Ledger not found.',
        ),
      );
    }
    final decision = input['decision']! as String;
    final roleAtApproval = actor.role == dom.Role.member
        ? 'member_ack'
        : actor.role.name;
    final existingApprovals = await _db.getApprovalsForLedger(ledgerId);
    if (roleAtApproval != 'member_ack' &&
        existingApprovals.any(
          (a) =>
              a.profileId == actor.profileId &&
              a.roleAtApproval != roleAtApproval,
        )) {
      return const dom.Err(
        dom.DomainError(
          code: dom.DomainErrorCode.quorumNotMet,
          message: 'Approvals must come from distinct profiles.',
        ),
      );
    }

    await _opWriter.createApproval(
      profileId: actor.profileId,
      groupId: actor.groupId,
      ledgerId: ledgerId,
      roleAtApproval: roleAtApproval,
      decision: decision,
      pinVerified: true,
    );

    final lines = await _db.getLedgerLinesForLedger(ledgerId);
    final disputes = await _db.getDisputesForLedgerLines(
      lines.map((l) => l.id).toList(),
    );
    final openDisputes = disputes.where((d) => d.status == 'open').length;
    final disputingMemberIds = [
      for (final d in disputes)
        if (d.status == 'open') d.raisedByMemberId,
    ];
    final windowClosed =
        ledger.disputeWindowEndsAt == null ||
        _nowProvider().toUtc().millisecondsSinceEpoch >=
            ledger.disputeWindowEndsAt!;

    final updatedApprovals = await _db.getApprovalsForLedger(ledgerId);
    final leaderApproval = updatedApprovals
        .where(
          (a) =>
              a.roleAtApproval == dom.Role.leader.name &&
              a.decision == 'approve' &&
              a.pinVerified,
        )
        .firstOrNull;
    final secondApproval = updatedApprovals
        .where(
          (a) =>
              a.roleAtApproval == dom.Role.approver.name &&
              a.profileId != leaderApproval?.profileId &&
              a.decision == 'approve' &&
              a.pinVerified,
        )
        .firstOrNull;

    final memberIdsWithLines = {
      for (final l in lines)
        if (l.memberId != null && l.kind == 'earning') l.memberId!,
    };
    final ackedMemberIds = [
      for (final a in updatedApprovals)
        if (a.roleAtApproval == 'member_ack' &&
            a.decision == 'ack' &&
            a.pinVerified)
          a.profileId,
    ];

    final quorum = dom.checkQuorum(
      ledgerVerified: ledger.verified,
      openDisputes: openDisputes,
      disputeWindowClosed: windowClosed,
      leaderId: leaderApproval?.profileId ?? '',
      leaderApproved: leaderApproval != null,
      secondApproverId: secondApproval?.profileId,
      secondApproverApproved: secondApproval != null,
      membersWithLines: memberIdsWithLines.length,
      ackedMemberIds: ackedMemberIds,
      disputingMemberIds: disputingMemberIds,
    );

    if (quorum.allowed) {
      await _opWriter.updateLedgerState(
        profileId: actor.profileId,
        groupId: actor.groupId,
        ledgerId: ledgerId,
        newStatus: 'approved',
      );
    }

    return dom.Ok(
      ToolResult(
        data: quorum,
        spokenTa: quorum.allowed
            ? 'இருவர் ஒப்புதல் முடிந்தது.'
            : 'முதல் ஒப்புதல் பதிவானது. இரண்டாவது ஒப்புதல் தேவை.',
        spokenEn: quorum.allowed
            ? 'Two-person quorum met.'
            : 'Approval recorded; missing ${quorum.missing.join(', ')}.',
      ),
    );
  }

  /// `request_release` is strictly server-only (`docs/07` §3, `16` §2).
  Future<dom.Result<ToolResult<void>>> requestRelease({
    required ToolActor actor,
    required Map<String, Object?> input,
  }) async {
    return const dom.Err(
      dom.DomainError(
        code: dom.DomainErrorCode.notAuthorised,
        message: 'request_release is server-only and cannot run on device.',
      ),
    );
  }

  Future<void> _reconcileLedgerRows({
    required ToolActor actor,
    required String ledgerId,
    required dom.LedgerResult computed,
    required String hash,
  }) async {
    await _opWriter.updateLedgerTotals(
      profileId: actor.profileId,
      groupId: actor.groupId,
      ledgerId: ledgerId,
      poolPaise: computed.poolPaise,
      totalGrossPaise: computed.totalGrossPaise,
      totalNetPaise: computed.totalNetPaise,
      residualToFundPaise: computed.residualToFundPaise,
      deviceResultHash: hash,
    );
    final existingLines = await _db.getLedgerLinesForLedger(ledgerId);
    final byKey = <(String?, String), LedgerLineData>{
      for (final l in existingLines) (l.memberId, l.kind): l,
    };
    for (final line in computed.lines) {
      final old = byKey[(line.memberId, line.kind)];
      if (old == null) {
        await _opWriter.appendLedgerLine(
          profileId: actor.profileId,
          groupId: actor.groupId,
          ledgerId: ledgerId,
          memberId: line.memberId,
          kind: line.kind,
          units: line.units,
          ratePaise: line.ratePaise,
          amountPaise: line.amountPaise,
          explanationTa: line.explanationTa,
          explanationEn: line.explanationEn,
        );
      } else if (old.units != line.units ||
          old.ratePaise != line.ratePaise ||
          old.amountPaise != line.amountPaise ||
          old.explanationTa != line.explanationTa) {
        await _opWriter.updateLedgerLineRecompute(
          profileId: actor.profileId,
          groupId: actor.groupId,
          ledgerLineId: old.id,
          units: line.units,
          ratePaise: line.ratePaise,
          amountPaise: line.amountPaise,
          explanationTa: line.explanationTa,
          explanationEn: line.explanationEn,
        );
      }
    }
  }

  static String _fmtDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }
}
