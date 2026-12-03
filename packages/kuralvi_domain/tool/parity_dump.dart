import 'dart:convert';
import 'dart:io';

import 'package:kuralvi_domain/kuralvi_domain.dart';

void main() {
  final goldenDir = Directory('shared/fixtures/golden').existsSync()
      ? Directory('shared/fixtures/golden')
      : Directory('../../shared/fixtures/golden');

  final files = goldenDir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.json'))
      .toList()
    ..sort(
      (a, b) => a.uri.pathSegments.last.compareTo(b.uri.pathSegments.last),
    );

  final outputs = <String, Object?>{};

  for (final file in files) {
    final name = file.uri.pathSegments.last;
    final fx = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final inp = fx['input'] as Map<String, dynamic>;

    if (name.startsWith('cost_')) {
      final bom = (inp['bom_lines'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(
            (b) => BomLine(
              item: b['item'] as String,
              qtyPerUnitMilli: b['qty_per_unit_milli'] as int,
              unitPricePaise: b['unit_price_paise'] as int,
            ),
          )
          .toList();
      final res = costOrder(
        orderValuePaise: inp['order_value_paise'] as int,
        quantity: inp['quantity'] as int,
        bomLines: bom,
        ratePaisePerUnit: inp['rate_paise_per_unit'] as int,
        otherFixedPaise: inp['other_fixed_paise'] as int,
        groupFundPct: inp['group_fund_pct'] as int,
        minMarginPct: inp['min_margin_pct'] as int,
        targetMarginPct: inp['target_margin_pct'] as int,
      );
      outputs[name] = switch (res) {
        Err(:final error) => {'ok': false, 'error_code': error.code.wireName},
        Ok(:final value) => {
            'ok': true,
            'group_fund_per_unit_paise': value.groupFundPerUnitPaise,
            'labour_per_unit_paise': value.labourPerUnitPaise,
            'margin_per_unit_paise': value.marginPerUnitPaise,
            'offered_per_unit_paise': value.offeredPerUnitPaise,
            'overhead_per_unit_paise': value.overheadPerUnitPaise,
            'shortfall_paise': value.shortfallPaise,
            'status': value.status.wireName,
            'suggested_price_per_unit_paise': value.suggestedPricePerUnitPaise,
            'total_cost_paise': value.totalCostPaise,
            'unit_cost_paise': value.unitCostPaise,
            'unit_material_paise': value.unitMaterialPaise,
          },
      };
    } else if (name.startsWith('alloc_')) {
      final members = (inp['members'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(
            (m) => MemberCapacity(
              memberId: m['member_id'] as String,
              name: m['name'] as String,
              dailyRateUnits: m['daily_rate_units'] as int,
              availableDays: m['available_days'] as int,
              capacityUnits: m['capacity_units'] as int,
              recentUnits: m['recent_units'] as int,
              optedIn: m['opted_in'] as bool,
            ),
          )
          .toList();
      final res = proposeAllocation(
        members: members,
        quantity: inp['quantity'] as int,
        fairnessCapBps: inp['fairness_cap_bps'] as int,
      );
      outputs[name] = switch (res) {
        Err(:final error) => {
            'ok': false,
            'error_code': error.code.wireName,
            'shortfall': error.details['shortfall'],
          },
        Ok(:final value) => {
            'ok': true,
            'allocations': {
              for (final l in value.lines) l.memberId: l.units,
            },
            'total_allocated': value.totalAllocated,
          },
      };
    } else if (name.startsWith('forecast_')) {
      final members = (inp['members'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(
            (m) => MemberProgress(
              memberId: m['member_id'] as String,
              allocatedUnits: m['allocated_units'] as int,
              completedUnits: m['completed_units'] as int,
              daysSinceLastReport: m['days_since_last_report'] as int,
            ),
          )
          .toList();
      final res = forecastOrder(
        members: members,
        daysElapsed: inp['days_elapsed'] as int,
        daysRemaining: inp['days_remaining'] as int,
      );
      outputs[name] = switch (res) {
        Err(:final error) => {'ok': false, 'error_code': error.code.wireName},
        Ok(:final value) => {
            'ok': true,
            'alert_required': value.alertRequired,
            'members': [
              for (final m in value.members)
                {
                  'at_risk': m.atRisk,
                  'days_late': m.daysLate,
                  'eta_days': m.etaDays,
                  'member_id': m.memberId,
                  'no_report_flag': m.noReportFlag,
                  'remaining_units': m.remainingUnits,
                },
            ],
            'order_days_late': value.orderDaysLate,
          },
      };
    } else if (name.startsWith('reassign_')) {
      final b = inp['behind_member'] as Map<String, dynamic>;
      final behind = ReassignBehindMember(
        memberId: b['member_id'] as String,
        allocatedUnits: b['allocated_units'] as int,
        completedUnits: b['completed_units'] as int,
      );
      final donors = (inp['donors'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(
            (d) => ReassignDonor(
              memberId: d['member_id'] as String,
              allocatedUnits: d['allocated_units'] as int,
              completedUnits: d['completed_units'] as int,
              capacityLeft: d['capacity_left'] as int,
            ),
          )
          .toList();
      final res = proposeReassignment(
        behind: behind,
        donors: donors,
        daysElapsed: inp['days_elapsed'] as int,
        daysRemaining: inp['days_remaining'] as int,
      );
      outputs[name] = switch (res) {
        Err(:final error) => {'ok': false, 'error_code': error.code.wireName},
        Ok(:final value) => {
            'ok': true,
            'deficit': value.deficit,
            'moved_total': value.movedTotal,
            'moves': [
              for (final m in value.moves)
                {
                  'from_member_id': m.fromMemberId,
                  'to_member_id': m.toMemberId,
                  'units': m.units,
                },
            ],
            'new_allocations': value.newAllocations,
            'partial': value.partial,
            'suggest_buyer_extension': value.suggestBuyerExtension,
            'unassigned_deficit': value.unassignedDeficit,
          },
      };
    } else if (name.startsWith('quorum_')) {
      final res = checkQuorum(
        ledgerVerified: inp['ledger_verified'] as bool,
        openDisputes: inp['open_disputes'] as int,
        disputeWindowClosed: inp['dispute_window_closed'] as bool,
        leaderId: inp['leader_id'] as String,
        leaderApproved: inp['leader_approved'] as bool,
        secondApproverId: inp['second_approver_id'] as String?,
        secondApproverApproved: inp['second_approver_approved'] as bool,
        membersWithLines: inp['members_with_lines'] as int,
        ackedMemberIds:
            (inp['acked_member_ids'] as List<dynamic>).cast<String>(),
        disputingMemberIds:
            (inp['disputing_member_ids'] as List<dynamic>).cast<String>(),
      );
      outputs[name] = {
        'allowed': res.allowed,
        'effective_acks': res.effectiveAcks,
        'missing': res.missing,
        'required_acks': res.requiredAcks,
      };
    } else if (name.startsWith('ledger_')) {
      final r = inp['rule'] as Map<String, dynamic>;
      final rule = PayoutRule(
        ruleType: r['rule_type'] as String,
        ruleVersion: r['rule_version'] as int,
        ratePaise: r['rate_paise'] as int,
        groupFundPct: r['group_fund_pct'] as int,
        deductionsAllowed:
            (r['deductions_allowed'] as List<dynamic>).cast<String>(),
        includeZeroUnitMembers: r['include_zero_unit_members'] as bool,
      );
      final members = (inp['members'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(
            (m) => LedgerMemberInput(
              memberId: m['member_id'] as String,
              name: m['name'] as String,
              acceptedUnits: m['accepted_units'] as int,
              allocatedUnits: m['allocated_units'] as int,
              deductions: (m['deductions'] as List<dynamic>)
                  .cast<Map<String, dynamic>>()
                  .map(
                    (d) => DeductionInput(
                      type: d['type'] as String,
                      amountPaise: d['amount_paise'] as int,
                      approvalId: d['approval_id'] as String?,
                    ),
                  )
                  .toList(),
              bonusPaise: m['bonus_paise'] as int,
            ),
          )
          .toList();
      final res = computeLedger(
        orderValuePaise: inp['order_value_paise'] as int,
        materialsPaise: inp['materials_paise'] as int,
        otherExpensesPaise: inp['other_expenses_paise'] as int,
        leaderStipendPaise: inp['leader_stipend_paise'] as int,
        rule: rule,
        members: members,
      );
      outputs[name] = switch (res) {
        Err(:final error) => {'ok': false, 'error_code': error.code.wireName},
        Ok(:final value) => {
            'ok': true,
            'canonical_hash': canonicalLedgerHash(value),
            'canonical_json': canonicalLedgerJson(value),
            'group_fund_paise': value.groupFundPaise,
            'leader_stipend_paise': value.leaderStipendPaise,
            'pool_paise': value.poolPaise,
            'residual_to_fund_paise': value.residualToFundPaise,
            'rounding_paise': value.roundingPaise,
            'total_gross_paise': value.totalGrossPaise,
            'total_net_paise': value.totalNetPaise,
          },
      };
    }
  }

  stdout.writeln(jsonEncode(outputs));
}
