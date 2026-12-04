import 'package:kuralvi_api/src/ledger_dto.dart';

final class OtpRequestResultDto {
  const OtpRequestResultDto({
    required this.status,
    required this.phoneE164,
    required this.mode,
    required this.disclaimer,
    required this.demoOtp,
    required this.expiresInSeconds,
  });

  factory OtpRequestResultDto.fromJson(Map<String, dynamic> json) =>
      OtpRequestResultDto(
        status: json['status'] as String,
        phoneE164: json['phone_e164'] as String,
        mode: json['mode'] as String,
        disclaimer: json['disclaimer'] as String,
        demoOtp: json['demo_otp'] as String,
        expiresInSeconds: (json['expires_in_seconds'] as num).toInt(),
      );

  final String status;
  final String phoneE164;
  final String mode;
  final String disclaimer;
  final String demoOtp;
  final int expiresInSeconds;
}

final class AuthTokensResultDto {
  const AuthTokensResultDto({
    required this.accessToken,
    required this.refreshToken,
    required this.profileId,
    required this.groupId,
    required this.role,
    required this.deviceId,
    required this.mode,
  });

  factory AuthTokensResultDto.fromJson(Map<String, dynamic> json) =>
      AuthTokensResultDto(
        accessToken: json['access_token'] as String,
        refreshToken: json['refresh_token'] as String,
        profileId: json['profile_id'] as String,
        groupId: json['group_id'] as String,
        role: json['role'] as String,
        deviceId: json['device_id'] as String,
        mode: (json['mode'] as String?) ?? 'Simulated',
      );

  final String accessToken;
  final String refreshToken;
  final String profileId;
  final String groupId;
  final String role;
  final String deviceId;
  final String mode;
}

final class DashboardGroupDto {
  const DashboardGroupDto({
    required this.id,
    required this.name,
    required this.village,
    required this.district,
    required this.language,
    required this.cloudAiConsented,
  });

  factory DashboardGroupDto.fromJson(Map<String, dynamic> json) =>
      DashboardGroupDto(
        id: json['id'] as String,
        name: json['name'] as String,
        village: json['village'] as String,
        district: json['district'] as String,
        language: json['language'] as String,
        cloudAiConsented: json['cloud_ai_consented'] as bool,
      );

  final String id;
  final String name;
  final String village;
  final String district;
  final String language;
  final bool cloudAiConsented;
}

final class DashboardKpisDto {
  const DashboardKpisDto({
    required this.activeOrdersCount,
    required this.groupProgressPct,
    required this.totalEarningsMonthPaise,
    required this.pendingPaymentsPaise,
  });

  factory DashboardKpisDto.fromJson(Map<String, dynamic> json) =>
      DashboardKpisDto(
        activeOrdersCount: (json['active_orders_count'] as num).toInt(),
        groupProgressPct: (json['group_progress_pct'] as num).toInt(),
        totalEarningsMonthPaise: (json['total_earnings_month_paise'] as num)
            .toInt(),
        pendingPaymentsPaise: (json['pending_payments_paise'] as num).toInt(),
      );

  final int activeOrdersCount;
  final int groupProgressPct;
  final int totalEarningsMonthPaise;
  final int pendingPaymentsPaise;
}

final class DashboardProgressRowDto {
  const DashboardProgressRowDto({
    required this.memberId,
    required this.displayName,
    required this.displayNameTa,
    required this.orderId,
    required this.productName,
    required this.assignedUnits,
    required this.completedUnits,
    required this.dailyRateUnits,
    required this.remainingUnits,
    required this.daysRemaining,
    required this.etaDays,
    required this.risk,
  });

  factory DashboardProgressRowDto.fromJson(Map<String, dynamic> json) =>
      DashboardProgressRowDto(
        memberId: json['member_id'] as String,
        displayName: json['display_name'] as String,
        displayNameTa: json['display_name_ta'] as String,
        orderId: json['order_id'] as String,
        productName: json['product_name'] as String,
        assignedUnits: (json['assigned_units'] as num).toInt(),
        completedUnits: (json['completed_units'] as num).toInt(),
        dailyRateUnits: (json['daily_rate_units'] as num).toInt(),
        remainingUnits: (json['remaining_units'] as num).toInt(),
        daysRemaining: (json['days_remaining'] as num).toInt(),
        etaDays: (json['eta_days'] as num?)?.toInt(),
        risk: json['risk'] as String,
      );

  final String memberId;
  final String displayName;
  final String displayNameTa;
  final String orderId;
  final String productName;
  final int assignedUnits;
  final int completedUnits;
  final int dailyRateUnits;
  final int remainingUnits;
  final int daysRemaining;
  final int? etaDays;
  final String risk;
}

final class DashboardActivityItemDto {
  const DashboardActivityItemDto({
    required this.id,
    required this.at,
    required this.actorProfileId,
    required this.actorName,
    required this.actorKind,
    required this.action,
    required this.entity,
    required this.entityId,
    required this.afterJson,
  });

  factory DashboardActivityItemDto.fromJson(Map<String, dynamic> json) =>
      DashboardActivityItemDto(
        id: json['id'] as String,
        at: (json['at'] as num).toInt(),
        actorProfileId: json['actor_profile_id'] as String,
        actorName: json['actor_name'] as String,
        actorKind: json['actor_kind'] as String,
        action: json['action'] as String,
        entity: json['entity'] as String,
        entityId: json['entity_id'] as String,
        afterJson: json['after_json'] as String?,
      );

  final String id;
  final int at;
  final String actorProfileId;
  final String actorName;
  final String actorKind;
  final String action;
  final String entity;
  final String entityId;
  final String? afterJson;
}

final class DashboardProposalItemDto {
  const DashboardProposalItemDto({
    required this.id,
    required this.orderId,
    required this.kind,
    required this.status,
    required this.reasonTa,
    required this.reasonEn,
    required this.createdAt,
  });

  factory DashboardProposalItemDto.fromJson(Map<String, dynamic> json) =>
      DashboardProposalItemDto(
        id: json['id'] as String,
        orderId: json['order_id'] as String?,
        kind: json['kind'] as String,
        status: json['status'] as String,
        reasonTa: json['reason_ta'] as String,
        reasonEn: json['reason_en'] as String,
        createdAt: (json['created_at'] as num).toInt(),
      );

  final String id;
  final String? orderId;
  final String kind;
  final String status;
  final String reasonTa;
  final String reasonEn;
  final int createdAt;
}

final class DashboardSummaryDto {
  const DashboardSummaryDto({
    required this.group,
    required this.kpis,
    required this.productionProgress,
    required this.recentActivity,
    required this.agentInbox,
    required this.lastSyncedAtMs,
    required this.serverTimeMs,
  });

  factory DashboardSummaryDto.fromJson(Map<String, dynamic> json) {
    final rawRows =
        (json['production_progress'] as List<dynamic>? ?? const <dynamic>[])
            .cast<Map<String, dynamic>>();
    final rawActs =
        (json['recent_activity'] as List<dynamic>? ?? const <dynamic>[])
            .cast<Map<String, dynamic>>();
    final rawInbox =
        (json['agent_inbox'] as List<dynamic>? ?? const <dynamic>[])
            .cast<Map<String, dynamic>>();
    return DashboardSummaryDto(
      group: DashboardGroupDto.fromJson(json['group'] as Map<String, dynamic>),
      kpis: DashboardKpisDto.fromJson(json['kpis'] as Map<String, dynamic>),
      productionProgress: rawRows
          .map(DashboardProgressRowDto.fromJson)
          .toList(growable: false),
      recentActivity: rawActs
          .map(DashboardActivityItemDto.fromJson)
          .toList(growable: false),
      agentInbox: rawInbox
          .map(DashboardProposalItemDto.fromJson)
          .toList(growable: false),
      lastSyncedAtMs: (json['last_synced_at_ms'] as num).toInt(),
      serverTimeMs: (json['server_time_ms'] as num).toInt(),
    );
  }

  final DashboardGroupDto group;
  final DashboardKpisDto kpis;
  final List<DashboardProgressRowDto> productionProgress;
  final List<DashboardActivityItemDto> recentActivity;
  final List<DashboardProposalItemDto> agentInbox;
  final int lastSyncedAtMs;
  final int serverTimeMs;
}

final class DashboardOrderSummaryDto {
  const DashboardOrderSummaryDto({
    required this.id,
    required this.productName,
    required this.productNameTa,
    required this.quantity,
    required this.completedUnits,
    required this.progressPct,
    required this.orderValuePaise,
    required this.ratePaisePerUnit,
    required this.buyerName,
    required this.deadline,
    required this.status,
    required this.createdAt,
  });

  factory DashboardOrderSummaryDto.fromJson(Map<String, dynamic> json) =>
      DashboardOrderSummaryDto(
        id: json['id'] as String,
        productName: json['product_name'] as String,
        productNameTa: json['product_name_ta'] as String,
        quantity: (json['quantity'] as num).toInt(),
        completedUnits: (json['completed_units'] as num).toInt(),
        progressPct: (json['progress_pct'] as num).toInt(),
        orderValuePaise: (json['order_value_paise'] as num).toInt(),
        ratePaisePerUnit: (json['rate_paise_per_unit'] as num).toInt(),
        buyerName: json['buyer_name'] as String,
        deadline: json['deadline'] as String,
        status: json['status'] as String,
        createdAt: (json['created_at'] as num).toInt(),
      );

  final String id;
  final String productName;
  final String productNameTa;
  final int quantity;
  final int completedUnits;
  final int progressPct;
  final int orderValuePaise;
  final int ratePaisePerUnit;
  final String buyerName;
  final String deadline;
  final String status;
  final int createdAt;
}

final class DashboardAllocationLineDto {
  const DashboardAllocationLineDto({
    required this.memberId,
    required this.memberName,
    required this.units,
    required this.prevUnits,
    required this.delta,
    required this.reasonEn,
    required this.reasonTa,
  });

  factory DashboardAllocationLineDto.fromJson(Map<String, dynamic> json) =>
      DashboardAllocationLineDto(
        memberId: json['member_id'] as String,
        memberName: json['member_name'] as String,
        units: (json['units'] as num).toInt(),
        prevUnits: (json['prev_units'] as num?)?.toInt(),
        delta: (json['delta'] as num).toInt(),
        reasonEn: json['reason_en'] as String,
        reasonTa: json['reason_ta'] as String,
      );

  final String memberId;
  final String memberName;
  final int units;
  final int? prevUnits;
  final int delta;
  final String reasonEn;
  final String reasonTa;
}

final class DashboardAllocationVersionDto {
  const DashboardAllocationVersionDto({
    required this.version,
    required this.createdAt,
    required this.approvedByName,
    required this.lines,
  });

  factory DashboardAllocationVersionDto.fromJson(Map<String, dynamic> json) {
    final raw = (json['lines'] as List<dynamic>? ?? const <dynamic>[])
        .cast<Map<String, dynamic>>();
    return DashboardAllocationVersionDto(
      version: (json['version'] as num).toInt(),
      createdAt: (json['created_at'] as num).toInt(),
      approvedByName: json['approved_by_name'] as String,
      lines: raw
          .map(DashboardAllocationLineDto.fromJson)
          .toList(growable: false),
    );
  }

  final int version;
  final int createdAt;
  final String approvedByName;
  final List<DashboardAllocationLineDto> lines;
}

final class DashboardDailyProgressPointDto {
  const DashboardDailyProgressPointDto({
    required this.workDate,
    required this.dailyUnits,
    required this.cumulativeUnits,
  });

  factory DashboardDailyProgressPointDto.fromJson(Map<String, dynamic> json) =>
      DashboardDailyProgressPointDto(
        workDate: json['work_date'] as String,
        dailyUnits: (json['daily_units'] as num).toInt(),
        cumulativeUnits: (json['cumulative_units'] as num).toInt(),
      );

  final String workDate;
  final int dailyUnits;
  final int cumulativeUnits;
}

final class DashboardOrderDetailDto {
  const DashboardOrderDetailDto({
    required this.order,
    required this.materialsPaise,
    required this.otherExpensesPaise,
    required this.daysElapsed,
    required this.daysRemaining,
    required this.allocationVersions,
    required this.dailyProgress,
    required this.memberProgress,
    required this.activity,
  });

  factory DashboardOrderDetailDto.fromJson(Map<String, dynamic> json) {
    final rawVers =
        (json['allocation_versions'] as List<dynamic>? ?? const <dynamic>[])
            .cast<Map<String, dynamic>>();
    final rawDaily =
        (json['daily_progress'] as List<dynamic>? ?? const <dynamic>[])
            .cast<Map<String, dynamic>>();
    final rawMembers =
        (json['member_progress'] as List<dynamic>? ?? const <dynamic>[])
            .cast<Map<String, dynamic>>();
    final rawActs = (json['activity'] as List<dynamic>? ?? const <dynamic>[])
        .cast<Map<String, dynamic>>();
    return DashboardOrderDetailDto(
      order: DashboardOrderSummaryDto.fromJson(
        json['order'] as Map<String, dynamic>,
      ),
      materialsPaise: (json['materials_paise'] as num).toInt(),
      otherExpensesPaise: (json['other_expenses_paise'] as num).toInt(),
      daysElapsed: (json['days_elapsed'] as num).toInt(),
      daysRemaining: (json['days_remaining'] as num).toInt(),
      allocationVersions: rawVers
          .map(DashboardAllocationVersionDto.fromJson)
          .toList(growable: false),
      dailyProgress: rawDaily
          .map(DashboardDailyProgressPointDto.fromJson)
          .toList(growable: false),
      memberProgress: rawMembers
          .map(DashboardProgressRowDto.fromJson)
          .toList(growable: false),
      activity: rawActs
          .map(DashboardActivityItemDto.fromJson)
          .toList(growable: false),
    );
  }

  final DashboardOrderSummaryDto order;
  final int materialsPaise;
  final int otherExpensesPaise;
  final int daysElapsed;
  final int daysRemaining;
  final List<DashboardAllocationVersionDto> allocationVersions;
  final List<DashboardDailyProgressPointDto> dailyProgress;
  final List<DashboardProgressRowDto> memberProgress;
  final List<DashboardActivityItemDto> activity;
}

final class DashboardMemberItemDto {
  const DashboardMemberItemDto({
    required this.id,
    required this.displayName,
    required this.displayNameTa,
    required this.role,
    required this.dailyRateUnits,
    required this.active,
    required this.assignedUnits,
    required this.completedUnits,
    required this.totalEarnedPaise,
    required this.cloudAiConsented,
    required this.lastSeenAt,
  });

  factory DashboardMemberItemDto.fromJson(Map<String, dynamic> json) =>
      DashboardMemberItemDto(
        id: json['id'] as String,
        displayName: json['display_name'] as String,
        displayNameTa: json['display_name_ta'] as String,
        role: json['role'] as String,
        dailyRateUnits: (json['daily_rate_units'] as num).toInt(),
        active: json['active'] as bool,
        assignedUnits: (json['assigned_units'] as num).toInt(),
        completedUnits: (json['completed_units'] as num).toInt(),
        totalEarnedPaise: (json['total_earned_paise'] as num).toInt(),
        cloudAiConsented: json['cloud_ai_consented'] as bool,
        lastSeenAt: (json['last_seen_at'] as num?)?.toInt(),
      );

  final String id;
  final String displayName;
  final String displayNameTa;
  final String role;
  final int dailyRateUnits;
  final bool active;
  final int assignedUnits;
  final int completedUnits;
  final int totalEarnedPaise;
  final bool cloudAiConsented;
  final int? lastSeenAt;
}

final class DashboardWaterfallDto {
  const DashboardWaterfallDto({
    required this.orderValuePaise,
    required this.materialsPaise,
    required this.otherExpensesPaise,
    required this.groupFundPaise,
    required this.leaderStipendPaise,
    required this.poolPaise,
  });

  factory DashboardWaterfallDto.fromJson(Map<String, dynamic> json) =>
      DashboardWaterfallDto(
        orderValuePaise: (json['order_value_paise'] as num).toInt(),
        materialsPaise: (json['materials_paise'] as num).toInt(),
        otherExpensesPaise: (json['other_expenses_paise'] as num).toInt(),
        groupFundPaise: (json['group_fund_paise'] as num).toInt(),
        leaderStipendPaise: (json['leader_stipend_paise'] as num).toInt(),
        poolPaise: (json['pool_paise'] as num).toInt(),
      );

  final int orderValuePaise;
  final int materialsPaise;
  final int otherExpensesPaise;
  final int groupFundPaise;
  final int leaderStipendPaise;
  final int poolPaise;
}

final class DashboardLedgerItemDto {
  const DashboardLedgerItemDto({
    required this.ledgerId,
    required this.orderId,
    required this.productName,
    required this.status,
    required this.verified,
    required this.deviceResultHash,
    required this.serverResultHash,
    required this.waterfall,
    required this.totalGrossPaise,
    required this.totalNetPaise,
    required this.residualToFundPaise,
    required this.quorum,
    required this.payoutBatch,
  });

  factory DashboardLedgerItemDto.fromJson(Map<String, dynamic> json) {
    final rawBatch = json['payout_batch'] as Map<String, dynamic>?;
    return DashboardLedgerItemDto(
      ledgerId: json['ledger_id'] as String,
      orderId: json['order_id'] as String,
      productName: json['product_name'] as String,
      status: json['status'] as String,
      verified: json['verified'] as bool,
      deviceResultHash: json['device_result_hash'] as String,
      serverResultHash: json['server_result_hash'] as String?,
      waterfall: DashboardWaterfallDto.fromJson(
        json['waterfall'] as Map<String, dynamic>,
      ),
      totalGrossPaise: (json['total_gross_paise'] as num).toInt(),
      totalNetPaise: (json['total_net_paise'] as num).toInt(),
      residualToFundPaise: (json['residual_to_fund_paise'] as num).toInt(),
      quorum: QuorumStatusDto.fromJson(json['quorum'] as Map<String, dynamic>),
      payoutBatch: rawBatch == null ? null : PayoutBatchDto.fromJson(rawBatch),
    );
  }

  final String ledgerId;
  final String orderId;
  final String productName;
  final String status;
  final bool verified;
  final String deviceResultHash;
  final String? serverResultHash;
  final DashboardWaterfallDto waterfall;
  final int totalGrossPaise;
  final int totalNetPaise;
  final int residualToFundPaise;
  final QuorumStatusDto quorum;
  final PayoutBatchDto? payoutBatch;
}

final class DashboardLedgersDto {
  const DashboardLedgersDto({required this.items, required this.disclaimer});

  factory DashboardLedgersDto.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>? ?? const <dynamic>[])
        .cast<Map<String, dynamic>>();
    return DashboardLedgersDto(
      items: rawItems
          .map(DashboardLedgerItemDto.fromJson)
          .toList(growable: false),
      disclaimer:
          (json['disclaimer'] as String?) ?? 'Simulated — no real money moved.',
    );
  }

  final List<DashboardLedgerItemDto> items;
  final String disclaimer;
}

final class DashboardAnnouncementDto {
  const DashboardAnnouncementDto({
    required this.id,
    required this.authorProfileId,
    required this.textTa,
    required this.textEn,
    required this.createdAt,
  });

  factory DashboardAnnouncementDto.fromJson(Map<String, dynamic> json) =>
      DashboardAnnouncementDto(
        id: json['id'] as String,
        authorProfileId: json['author_profile_id'] as String,
        textTa: json['text_ta'] as String,
        textEn: json['text_en'] as String,
        createdAt: (json['created_at'] as num).toInt(),
      );

  final String id;
  final String authorProfileId;
  final String textTa;
  final String textEn;
  final int createdAt;
}
