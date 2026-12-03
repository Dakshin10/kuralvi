import 'dart:convert';
import 'dart:io';

import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:test/test.dart';

Map<String, dynamic> _loadGolden(String filename) {
  final candidates = [
    File('../../shared/fixtures/golden/$filename'),
    File('shared/fixtures/golden/$filename'),
  ];
  for (final file in candidates) {
    if (file.existsSync()) {
      return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    }
  }
  throw StateError('Golden fixture not found: $filename');
}

void main() {
  group('Golden costing (T-COST-1..3)', () {
    for (final filename in ['cost_01.json', 'cost_02.json', 'cost_03.json']) {
      test(filename, () {
        final fx = _loadGolden(filename);
        final inp = fx['input'] as Map<String, dynamic>;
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

        final exp = fx['expected'] as Map<String, dynamic>;
        if (!(exp['ok'] as bool)) {
          expect(res, isA<Err<CostingResult>>());
          expect(
            (res as Err<CostingResult>).error.code.wireName,
            equals(exp['error_code']),
          );
          return;
        }

        expect(res, isA<Ok<CostingResult>>());
        final val = (res as Ok<CostingResult>).value;
        final ev = exp['value'] as Map<String, dynamic>;
        expect(val.unitMaterialPaise, equals(ev['unit_material_paise']));
        expect(val.labourPerUnitPaise, equals(ev['labour_per_unit_paise']));
        expect(val.overheadPerUnitPaise, equals(ev['overhead_per_unit_paise']));
        expect(
          val.groupFundPerUnitPaise,
          equals(ev['group_fund_per_unit_paise']),
        );
        expect(val.unitCostPaise, equals(ev['unit_cost_paise']));
        expect(val.offeredPerUnitPaise, equals(ev['offered_per_unit_paise']));
        expect(val.marginPerUnitPaise, equals(ev['margin_per_unit_paise']));
        expect(val.totalCostPaise, equals(ev['total_cost_paise']));
        expect(val.shortfallPaise, equals(ev['shortfall_paise']));
        expect(val.status.wireName, equals(ev['status']));
        expect(
          val.suggestedPricePerUnitPaise,
          equals(ev['suggested_price_per_unit_paise']),
        );
      });
    }
  });

  group('Golden allocation (T-ALLOC-1..5)', () {
    for (final filename in [
      'alloc_01.json',
      'alloc_02.json',
      'alloc_03.json',
      'alloc_04.json',
      'alloc_05.json',
    ]) {
      test(filename, () {
        final fx = _loadGolden(filename);
        final inp = fx['input'] as Map<String, dynamic>;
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

        final exp = fx['expected'] as Map<String, dynamic>;
        if (!(exp['ok'] as bool)) {
          expect(res, isA<Err<AllocationProposal>>());
          final err = (res as Err<AllocationProposal>).error;
          expect(err.code.wireName, equals(exp['error_code']));
          expect(err.details['shortfall'], equals(exp['shortfall']));
          return;
        }

        expect(res, isA<Ok<AllocationProposal>>());
        final prop = (res as Ok<AllocationProposal>).value;
        expect(prop.totalAllocated, equals(exp['total_allocated']));
        final actual = {for (final l in prop.lines) l.memberId: l.units};
        expect(actual, equals(exp['allocations']));
      });
    }
  });

  group('Golden forecast (T-FC-1..2)', () {
    for (final filename in ['forecast_01.json', 'forecast_02.json']) {
      test(filename, () {
        final fx = _loadGolden(filename);
        final inp = fx['input'] as Map<String, dynamic>;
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

        expect(res, isA<Ok<OrderForecast>>());
        final val = (res as Ok<OrderForecast>).value;
        final exp = fx['expected'] as Map<String, dynamic>;
        expect(val.orderDaysLate, equals(exp['order_days_late']));
        expect(val.alertRequired, equals(exp['alert_required']));

        final expMembers =
            (exp['members'] as List<dynamic>).cast<Map<String, dynamic>>();
        expect(val.members.length, equals(expMembers.length));
        for (var i = 0; i < val.members.length; i++) {
          final a = val.members[i];
          final e = expMembers[i];
          expect(a.memberId, equals(e['member_id']));
          expect(a.remainingUnits, equals(e['remaining_units']));
          expect(a.etaDays, equals(e['eta_days']));
          expect(a.daysLate, equals(e['days_late']));
          expect(a.noReportFlag, equals(e['no_report_flag']));
          expect(a.atRisk, equals(e['at_risk']));
        }
      });
    }
  });

  group('Golden reassignment (T-RE-1..3)', () {
    for (final filename in [
      'reassign_01.json',
      'reassign_02.json',
      'reassign_03.json',
    ]) {
      test(filename, () {
        final fx = _loadGolden(filename);
        final inp = fx['input'] as Map<String, dynamic>;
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

        expect(res, isA<Ok<ReassignmentProposal>>());
        final val = (res as Ok<ReassignmentProposal>).value;
        final exp = fx['expected'] as Map<String, dynamic>;
        expect(val.deficit, equals(exp['deficit']));
        expect(val.movedTotal, equals(exp['moved_total']));
        expect(val.unassignedDeficit, equals(exp['unassigned_deficit']));
        expect(val.partial, equals(exp['partial']));
        expect(
          val.suggestBuyerExtension,
          equals(exp['suggest_buyer_extension']),
        );
        expect(
          val.moves
              .map(
                (m) => {
                  'from_member_id': m.fromMemberId,
                  'to_member_id': m.toMemberId,
                  'units': m.units,
                },
              )
              .toList(),
          equals(exp['moves']),
        );
        expect(val.newAllocations, equals(exp['new_allocations']));
        final totalAfter = val.newAllocations.values.fold(0, (a, b) => a + b);
        expect(totalAfter, equals(exp['total_allocated_after']));
      });
    }
  });

  group('Golden quorum (T-Q-1..3)', () {
    for (final filename in [
      'quorum_01.json',
      'quorum_02.json',
      'quorum_03.json',
    ]) {
      test(filename, () {
        final fx = _loadGolden(filename);
        final inp = fx['input'] as Map<String, dynamic>;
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
        final exp = fx['expected'] as Map<String, dynamic>;
        expect(res.allowed, equals(exp['allowed']));
        expect(res.effectiveAcks, equals(exp['effective_acks']));
        expect(res.requiredAcks, equals(exp['required_acks']));
        expect(res.missing, equals(exp['missing']));
      });
    }
  });

  group('Golden ledger (T-LED-1..8)', () {
    for (var i = 1; i <= 8; i++) {
      final filename = 'ledger_0$i.json';
      test(filename, () {
        final fx = _loadGolden(filename);
        final inp = fx['input'] as Map<String, dynamic>;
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

        final exp = fx['expected'] as Map<String, dynamic>;
        expect(res, isA<Ok<LedgerResult>>());
        final val = (res as Ok<LedgerResult>).value;
        expect(val.poolPaise, equals(exp['pool_paise']));
        expect(val.groupFundPaise, equals(exp['group_fund_paise']));
        expect(val.leaderStipendPaise, equals(exp['leader_stipend_paise']));
        expect(val.totalGrossPaise, equals(exp['total_gross_paise']));
        expect(val.totalNetPaise, equals(exp['total_net_paise']));
        expect(val.residualToFundPaise, equals(exp['residual_to_fund_paise']));
        expect(val.roundingPaise, equals(exp['rounding_paise']));

        final actualLines = val.lines
            .map(
              (l) => {
                'member_id': l.memberId,
                'kind': l.kind,
                'units': l.units,
                'rate_paise': l.ratePaise,
                'amount_paise': l.amountPaise,
              },
            )
            .toList();
        expect(actualLines, equals(exp['lines']));

        final poolSide = val.lines
            .where((l) =>
                l.kind == 'earning' || l.kind == 'fund' || l.kind == 'rounding')
            .fold(0, (a, b) => a + b.amountPaise);
        expect(poolSide, equals(val.poolPaise));

        if (exp.containsKey('canonical_json')) {
          expect(canonicalLedgerJson(val), equals(exp['canonical_json']));
        }
        if (exp.containsKey('canonical_hash')) {
          expect(canonicalLedgerHash(val), equals(exp['canonical_hash']));
        }
      });
    }

    test('rejects deduction without approval_id', () {
      const rule = PayoutRule(
        ruleType: 'piece_rate',
        ruleVersion: 1,
        ratePaise: 7000,
      );
      const members = [
        LedgerMemberInput(
          memberId: 'mem_meena',
          name: 'Meena',
          acceptedUnits: 10,
          allocatedUnits: 10,
          deductions: [
            DeductionInput(
              type: 'advance',
              amountPaise: 10000,
              approvalId: null,
            ),
          ],
        ),
      ];
      final res = computeLedger(
        orderValuePaise: 100000,
        materialsPaise: 20000,
        otherExpensesPaise: 10000,
        leaderStipendPaise: 0,
        rule: rule,
        members: members,
      );
      expect(res, isA<Err<LedgerResult>>());
      expect(
        (res as Err<LedgerResult>).error.code,
        equals(DomainErrorCode.validation),
      );
    });
  });
}
