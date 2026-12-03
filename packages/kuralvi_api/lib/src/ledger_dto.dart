final class LedgerLineDto {
  const LedgerLineDto({
    required this.id,
    required this.memberId,
    required this.kind,
    required this.units,
    required this.ratePaise,
    required this.amountPaise,
    required this.explanationTa,
    required this.explanationEn,
  });

  factory LedgerLineDto.fromJson(Map<String, dynamic> json) => LedgerLineDto(
    id: json['id'] as String,
    memberId: json['member_id'] as String?,
    kind: json['kind'] as String,
    units: (json['units'] as num?)?.toInt(),
    ratePaise: (json['rate_paise'] as num?)?.toInt(),
    amountPaise: (json['amount_paise'] as num).toInt(),
    explanationTa: (json['explanation_ta'] as String?) ?? '',
    explanationEn: (json['explanation_en'] as String?) ?? '',
  );

  final String id;
  final String? memberId;
  final String kind;
  final int? units;
  final int? ratePaise;
  final int amountPaise;
  final String explanationTa;
  final String explanationEn;
}

final class QuorumStatusDto {
  const QuorumStatusDto({
    required this.allowed,
    required this.effectiveAcks,
    required this.requiredAcks,
    required this.membersWithLines,
    required this.leaderApproved,
    required this.secondApproverApproved,
    required this.disputeWindowClosed,
    required this.openDisputes,
    required this.missing,
  });

  factory QuorumStatusDto.fromJson(Map<String, dynamic> json) =>
      QuorumStatusDto(
        allowed: json['allowed'] as bool,
        effectiveAcks: (json['effective_acks'] as num).toInt(),
        requiredAcks: (json['required_acks'] as num).toInt(),
        membersWithLines: (json['members_with_lines'] as num).toInt(),
        leaderApproved: json['leader_approved'] as bool,
        secondApproverApproved: json['second_approver_approved'] as bool,
        disputeWindowClosed: json['dispute_window_closed'] as bool,
        openDisputes: (json['open_disputes'] as num).toInt(),
        missing: (json['missing'] as List<dynamic>? ?? const <dynamic>[])
            .cast<String>(),
      );

  final bool allowed;
  final int effectiveAcks;
  final int requiredAcks;
  final int membersWithLines;
  final bool leaderApproved;
  final bool secondApproverApproved;
  final bool disputeWindowClosed;
  final int openDisputes;
  final List<String> missing;
}

final class LedgerVerifyDto {
  const LedgerVerifyDto({
    required this.ledgerId,
    required this.orderId,
    required this.verified,
    required this.status,
    required this.ruleVersion,
    required this.poolPaise,
    required this.totalGrossPaise,
    required this.totalNetPaise,
    required this.residualToFundPaise,
    required this.deviceResultHash,
    required this.serverResultHash,
  });

  factory LedgerVerifyDto.fromJson(Map<String, dynamic> json) =>
      LedgerVerifyDto(
        ledgerId: json['ledger_id'] as String,
        orderId: json['order_id'] as String,
        verified: json['verified'] as bool,
        status: json['status'] as String,
        ruleVersion: (json['rule_version'] as num).toInt(),
        poolPaise: (json['pool_paise'] as num).toInt(),
        totalGrossPaise: (json['total_gross_paise'] as num).toInt(),
        totalNetPaise: (json['total_net_paise'] as num).toInt(),
        residualToFundPaise: (json['residual_to_fund_paise'] as num).toInt(),
        deviceResultHash: json['device_result_hash'] as String,
        serverResultHash: json['server_result_hash'] as String,
      );

  final String ledgerId;
  final String orderId;
  final bool verified;
  final String status;
  final int ruleVersion;
  final int poolPaise;
  final int totalGrossPaise;
  final int totalNetPaise;
  final int residualToFundPaise;
  final String deviceResultHash;
  final String serverResultHash;
}

final class OrderLedgerDto {
  const OrderLedgerDto({
    required this.ledgerId,
    required this.orderId,
    required this.status,
    required this.ruleVersion,
    required this.verified,
    required this.poolPaise,
    required this.totalGrossPaise,
    required this.totalNetPaise,
    required this.residualToFundPaise,
    required this.deviceResultHash,
    required this.serverResultHash,
    required this.lines,
    required this.disclaimer,
    this.quorum,
  });

  factory OrderLedgerDto.fromJson(Map<String, dynamic> json) {
    final rawLines = (json['lines'] as List<dynamic>? ?? const <dynamic>[])
        .cast<Map<String, dynamic>>();
    final rawQuorum = json['quorum'] as Map<String, dynamic>?;
    return OrderLedgerDto(
      ledgerId: json['ledger_id'] as String,
      orderId: json['order_id'] as String,
      status: json['status'] as String,
      ruleVersion: (json['rule_version'] as num).toInt(),
      verified: json['verified'] as bool,
      poolPaise: (json['pool_paise'] as num).toInt(),
      totalGrossPaise: (json['total_gross_paise'] as num).toInt(),
      totalNetPaise: (json['total_net_paise'] as num).toInt(),
      residualToFundPaise: (json['residual_to_fund_paise'] as num).toInt(),
      deviceResultHash: json['device_result_hash'] as String,
      serverResultHash: json['server_result_hash'] as String?,
      lines: rawLines.map(LedgerLineDto.fromJson).toList(growable: false),
      quorum: rawQuorum == null ? null : QuorumStatusDto.fromJson(rawQuorum),
      disclaimer:
          (json['disclaimer'] as String?) ?? 'Simulated — no real money moved.',
    );
  }

  final String ledgerId;
  final String orderId;
  final String status;
  final int ruleVersion;
  final bool verified;
  final int poolPaise;
  final int totalGrossPaise;
  final int totalNetPaise;
  final int residualToFundPaise;
  final String deviceResultHash;
  final String? serverResultHash;
  final List<LedgerLineDto> lines;
  final QuorumStatusDto? quorum;
  final String disclaimer;
}

final class PayoutTxnDto {
  const PayoutTxnDto({
    required this.id,
    required this.memberId,
    required this.amountPaise,
    required this.status,
    required this.providerRef,
    required this.attempts,
    required this.lastError,
  });

  factory PayoutTxnDto.fromJson(Map<String, dynamic> json) => PayoutTxnDto(
    id: json['id'] as String,
    memberId: json['member_id'] as String,
    amountPaise: (json['amount_paise'] as num).toInt(),
    status: json['status'] as String,
    providerRef: json['provider_ref'] as String?,
    attempts: (json['attempts'] as num?)?.toInt() ?? 1,
    lastError: json['last_error'] as String?,
  );

  final String id;
  final String memberId;
  final int amountPaise;
  final String status;
  final String? providerRef;
  final int attempts;
  final String? lastError;
}

final class PayoutBatchDto {
  const PayoutBatchDto({
    required this.batchId,
    required this.ledgerId,
    required this.status,
    required this.provider,
    required this.idempotencyKey,
    required this.txns,
    required this.disclaimer,
  });

  factory PayoutBatchDto.fromJson(Map<String, dynamic> json) {
    final rawTxns = (json['txns'] as List<dynamic>? ?? const <dynamic>[])
        .cast<Map<String, dynamic>>();
    return PayoutBatchDto(
      batchId: json['batch_id'] as String,
      ledgerId: json['ledger_id'] as String,
      status: json['status'] as String,
      provider: json['provider'] as String,
      idempotencyKey: json['idempotency_key'] as String,
      txns: rawTxns.map(PayoutTxnDto.fromJson).toList(growable: false),
      disclaimer:
          (json['disclaimer'] as String?) ?? 'Simulated — no real money moved.',
    );
  }

  final String batchId;
  final String ledgerId;
  final String status;
  final String provider;
  final String idempotencyKey;
  final List<PayoutTxnDto> txns;
  final String disclaimer;
}
