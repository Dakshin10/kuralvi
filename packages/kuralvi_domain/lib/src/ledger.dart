import 'dart:convert';

import 'package:kuralvi_domain/src/money.dart';
import 'package:kuralvi_domain/src/sha256.dart';

final class DeductionInput {
  const DeductionInput({
    required this.type,
    required this.amountPaise,
    required this.approvalId,
  });

  final String type;
  final int amountPaise;
  final String? approvalId;
}

final class LedgerMemberInput {
  const LedgerMemberInput({
    required this.memberId,
    required this.name,
    required this.acceptedUnits,
    required this.allocatedUnits,
    this.deductions = const [],
    this.bonusPaise = 0,
  });

  final String memberId;
  final String name;
  final int acceptedUnits;
  final int allocatedUnits;
  final List<DeductionInput> deductions;
  final int bonusPaise;
}

final class PayoutRule {
  const PayoutRule({
    required this.ruleType,
    required this.ruleVersion,
    required this.ratePaise,
    this.groupFundPct = 0,
    this.deductionsAllowed = const ['advance'],
    this.includeZeroUnitMembers = false,
  });

  final String ruleType;
  final int ruleVersion;
  final int ratePaise;
  final int groupFundPct;
  final List<String> deductionsAllowed;
  final bool includeZeroUnitMembers;
}

final class LedgerLine {
  const LedgerLine({
    required this.memberId,
    required this.kind,
    required this.units,
    required this.ratePaise,
    required this.amountPaise,
    required this.explanationTa,
    required this.explanationEn,
  });

  final String? memberId;
  final String kind;
  final int? units;
  final int? ratePaise;
  final int amountPaise;
  final String explanationTa;
  final String explanationEn;
}

final class LedgerResult {
  const LedgerResult({
    required this.poolPaise,
    required this.groupFundPaise,
    required this.leaderStipendPaise,
    required this.totalGrossPaise,
    required this.totalNetPaise,
    required this.residualToFundPaise,
    required this.roundingPaise,
    required this.ruleVersion,
    required this.lines,
  });

  final int poolPaise;
  final int groupFundPaise;
  final int leaderStipendPaise;
  final int totalGrossPaise;
  final int totalNetPaise;
  final int residualToFundPaise;
  final int roundingPaise;
  final int ruleVersion;
  final List<LedgerLine> lines;
}

String _formatRupees(int paise) {
  final rupees = paise ~/ 100;
  final rem = paise % 100;
  if (rem == 0) return '$rupees';
  return '$rupees.${rem.toString().padLeft(2, '0')}';
}

Result<LedgerResult> computeLedger({
  required int orderValuePaise,
  required int materialsPaise,
  required int otherExpensesPaise,
  required int leaderStipendPaise,
  required PayoutRule rule,
  required List<LedgerMemberInput> members,
}) {
  if (orderValuePaise < 0 ||
      materialsPaise < 0 ||
      otherExpensesPaise < 0 ||
      leaderStipendPaise < 0 ||
      rule.ratePaise < 0 ||
      rule.groupFundPct < 0 ||
      rule.groupFundPct >= 100) {
    return const Err(
      DomainError(
        code: DomainErrorCode.validation,
        message: 'Ledger monetary inputs must be non-negative.',
      ),
    );
  }

  if (rule.ruleType != 'piece_rate' && rule.ruleType != 'pool_proportional') {
    return Err(
      DomainError(
        code: DomainErrorCode.validation,
        message: 'Unsupported rule_type: ${rule.ruleType}',
      ),
    );
  }

  final groupFundPaise = (orderValuePaise * rule.groupFundPct) ~/ 100;
  final poolPaise = orderValuePaise -
      materialsPaise -
      otherExpensesPaise -
      groupFundPaise -
      leaderStipendPaise;
  if (poolPaise < 0) {
    return const Err(
      DomainError(
        code: DomainErrorCode.validation,
        message: 'Distributable pool cannot be negative.',
      ),
    );
  }

  final totalAccepted =
      members.fold<int>(0, (sum, m) => sum + m.acceptedUnits);
  final allowedDeductions = rule.deductionsAllowed.toSet();
  final lines = <LedgerLine>[];
  var totalGrossPaise = 0;
  var totalNetPaise = 0;

  for (final m in members) {
    if (m.acceptedUnits < 0 || m.bonusPaise < 0) {
      return const Err(
        DomainError(
          code: DomainErrorCode.validation,
          message: 'Accepted units and bonus must be non-negative.',
        ),
      );
    }

    var requestedDed = 0;
    for (final ded in m.deductions) {
      if (ded.amountPaise < 0) {
        return const Err(
          DomainError(
            code: DomainErrorCode.validation,
            message: 'Deduction amount must be non-negative.',
          ),
        );
      }
      if (!allowedDeductions.contains(ded.type) ||
          ded.approvalId == null ||
          ded.approvalId!.isEmpty) {
        return const Err(
          DomainError(
            code: DomainErrorCode.validation,
            message:
                'Deduction must be an allowed type with a valid approval_id.',
          ),
        );
      }
      requestedDed += ded.amountPaise;
    }

    final int grossI;
    final int? rateField;
    if (rule.ruleType == 'piece_rate') {
      grossI = m.acceptedUnits * rule.ratePaise;
      rateField = rule.ratePaise;
    } else {
      if (totalAccepted == 0) {
        grossI = 0;
      } else {
        final exactI = (poolPaise * m.acceptedUnits) ~/ totalAccepted;
        grossI = floorToRupee(exactI);
      }
      rateField = null;
    }

    final availableForDed = grossI + m.bonusPaise;
    final appliedDed =
        requestedDed < availableForDed ? requestedDed : availableForDed;
    final rawNet = grossI - requestedDed + m.bonusPaise;
    final netI = rawNet > 0 ? rawNet : 0;

    totalGrossPaise += grossI;
    totalNetPaise += netI;

    final includeMember = m.acceptedUnits > 0 ||
        m.bonusPaise > 0 ||
        appliedDed > 0 ||
        rule.includeZeroUnitMembers;
    if (!includeMember) continue;

    final rateStr = rateField != null ? _formatRupees(rule.ratePaise) : '-';
    final grossStr = _formatRupees(grossI);
    final dedStr = _formatRupees(appliedDed);
    final netStr = _formatRupees(netI);

    final expTa = 'நீங்கள் ${m.acceptedUnits} பைகள் செய்தீர்கள். '
        'ஒரு பைக்கு ₹$rateStr. '
        'மொத்தம் ₹$grossStr. முன்பணம் ₹$dedStr கழிக்கப்பட்டது. '
        'உங்களுக்கு ₹$netStr.';
    final expEn =
        'You made ${m.acceptedUnits} bags. ₹$rateStr per bag. '
        'Total ₹$grossStr. Advance ₹$dedStr deducted. You get ₹$netStr.';

    lines.add(
      LedgerLine(
        memberId: m.memberId,
        kind: 'earning',
        units: m.acceptedUnits,
        ratePaise: rateField,
        amountPaise: grossI,
        explanationTa: expTa,
        explanationEn: expEn,
      ),
    );
    if (appliedDed > 0) {
      lines.add(
        LedgerLine(
          memberId: m.memberId,
          kind: 'deduction',
          units: null,
          ratePaise: null,
          amountPaise: -appliedDed,
          explanationTa: 'அனுமதிக்கப்பட்ட கழிவு ₹$dedStr.',
          explanationEn: 'Approved deduction ₹$dedStr.',
        ),
      );
    }
    if (m.bonusPaise > 0) {
      final bonusStr = _formatRupees(m.bonusPaise);
      lines.add(
        LedgerLine(
          memberId: m.memberId,
          kind: 'bonus',
          units: null,
          ratePaise: null,
          amountPaise: m.bonusPaise,
          explanationTa: 'ஊக்கத்தொகை ₹$bonusStr.',
          explanationEn: 'Bonus ₹$bonusStr.',
        ),
      );
    }
  }

  if (totalGrossPaise > poolPaise) {
    return const Err(
      DomainError(
        code: DomainErrorCode.validation,
        message: 'Total member gross exceeds distributable pool.',
      ),
    );
  }

  final int roundingPaise;
  final int residualToFundPaise;
  if (rule.ruleType == 'pool_proportional' && totalAccepted > 0) {
    roundingPaise = poolPaise - totalGrossPaise;
    residualToFundPaise = 0;
    if (roundingPaise > 0) {
      final rndStr = _formatRupees(roundingPaise);
      lines.add(
        LedgerLine(
          memberId: null,
          kind: 'rounding',
          units: null,
          ratePaise: null,
          amountPaise: roundingPaise,
          explanationTa: 'குழு நிதிக்கு முழுமையாக்கல் மீதி ₹$rndStr.',
          explanationEn: 'Rounding to group fund ₹$rndStr.',
        ),
      );
    }
  } else {
    roundingPaise = 0;
    residualToFundPaise = poolPaise - totalGrossPaise;
    if (residualToFundPaise > 0) {
      final resStr = _formatRupees(residualToFundPaise);
      lines.add(
        LedgerLine(
          memberId: null,
          kind: 'fund',
          units: null,
          ratePaise: null,
          amountPaise: residualToFundPaise,
          explanationTa: 'குழு நிதி மீதி ₹$resStr.',
          explanationEn: 'Residual to group fund ₹$resStr.',
        ),
      );
    }
  }

  lines.sort((a, b) {
    final aNull = a.memberId == null ? 1 : 0;
    final bNull = b.memberId == null ? 1 : 0;
    if (aNull != bNull) return aNull.compareTo(bNull);
    final idCmp = (a.memberId ?? '').compareTo(b.memberId ?? '');
    if (idCmp != 0) return idCmp;
    return a.kind.compareTo(b.kind);
  });

  return Ok(
    LedgerResult(
      poolPaise: poolPaise,
      groupFundPaise: groupFundPaise,
      leaderStipendPaise: leaderStipendPaise,
      totalGrossPaise: totalGrossPaise,
      totalNetPaise: totalNetPaise,
      residualToFundPaise: residualToFundPaise,
      roundingPaise: roundingPaise,
      ruleVersion: rule.ruleVersion,
      lines: lines,
    ),
  );
}

String canonicalLedgerJson(LedgerResult ledger) {
  final lineMaps = [
    for (final line in ledger.lines)
      {
        'amount_paise': line.amountPaise,
        'kind': line.kind,
        'member_id': line.memberId,
        'rate_paise': line.ratePaise,
        'units': line.units,
      },
  ];
  final root = <String, Object?>{
    'group_fund_paise': ledger.groupFundPaise,
    'leader_stipend_paise': ledger.leaderStipendPaise,
    'lines': lineMaps,
    'pool_paise': ledger.poolPaise,
    'residual_to_fund_paise': ledger.residualToFundPaise,
    'rounding_paise': ledger.roundingPaise,
    'rule_version': ledger.ruleVersion,
    'total_gross_paise': ledger.totalGrossPaise,
    'total_net_paise': ledger.totalNetPaise,
  };
  return jsonEncode(root);
}

String canonicalLedgerHash(LedgerResult ledger) {
  return sha256Hex(utf8.encode(canonicalLedgerJson(ledger)));
}
