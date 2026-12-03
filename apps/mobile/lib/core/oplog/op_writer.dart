import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:kuralvi_mobile/core/audit/audit_chain.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/oplog/uuidv7.dart';

typedef SyncSignalCallback = void Function();

/// Single write path (`docs/03` §8): applies entity mutation, writes `op_log`
/// (`savedLocally`), appends hash-chained `audit_log` inside ONE transaction,
/// fsyncs, then notifies `SyncWorker`.
final class OpWriter {
  OpWriter({
    required KuralviDatabase db,
    required String deviceId,
    SyncSignalCallback? onOpCommitted,
    DateTime Function()? nowProvider,
    void Function()? beforeCommitHook,
  }) : _db = db,
       _deviceId = deviceId,
       _onOpCommitted = onOpCommitted,
       _nowProvider = nowProvider ?? DateTime.now,
       _beforeCommitHook = beforeCommitHook;

  final KuralviDatabase _db;
  final String _deviceId;
  final SyncSignalCallback? _onOpCommitted;
  final DateTime Function() _nowProvider;
  final void Function()? _beforeCommitHook;

  int _nowMs() => _nowProvider().toUtc().millisecondsSinceEpoch;

  Future<T> _commitWrite<T>({
    required String groupId,
    required String profileId,
    required String actorKind,
    required String action,
    required String entity,
    required String entityId,
    required String opType,
    required int baseVersion,
    required Map<String, Object?> payload,
    required String? beforeJson,
    required String? afterJson,
    required Future<T> Function(OpWriteExecutor exec, int nowMs) applyEntity,
    String? proposalId,
  }) async {
    final nowMs = _nowMs();
    final opId = UuidV7.generate(now: _nowProvider());
    final auditId = UuidV7.generate(now: _nowProvider());

    final result = await _db.runOpTransaction((exec) async {
      final res = await applyEntity(exec, nowMs);

      await exec.insertOpLog(
        OpLogsCompanion.insert(
          opId: opId,
          deviceId: _deviceId,
          profileId: profileId,
          entity: entity,
          entityId: entityId,
          baseVersion: baseVersion,
          opType: opType,
          payloadJson: jsonEncode(payload),
          createdAt: nowMs,
          state: 'savedLocally',
        ),
      );

      final latestAudit = await _db.getLatestAuditForGroup(groupId);
      final prevHash = latestAudit?.rowHash ?? kAuditGenesisHash;
      final rowHash = computeAuditRowHash(
        prevHash: prevHash,
        id: auditId,
        groupId: groupId,
        at: nowMs,
        actorProfileId: profileId,
        actorKind: actorKind,
        action: action,
        entity: entity,
        entityId: entityId,
        beforeJson: beforeJson,
        afterJson: afterJson,
        proposalId: proposalId,
        deviceId: _deviceId,
      );

      await exec.insertAuditLog(
        AuditLogsCompanion.insert(
          id: auditId,
          groupId: groupId,
          at: nowMs,
          actorProfileId: Value(profileId),
          actorKind: actorKind,
          action: action,
          entity: entity,
          entityId: entityId,
          beforeJson: Value(beforeJson),
          afterJson: Value(afterJson),
          proposalId: Value(proposalId),
          deviceId: _deviceId,
          prevHash: prevHash,
          rowHash: rowHash,
        ),
      );

      _beforeCommitHook?.call();
      return res;
    });

    _onOpCommitted?.call();
    return result;
  }

  Future<String> createGroup({
    required String profileId,
    required String name,
    required String village,
    required String district,
    required String state,
    required String settingsJson,
    String? id,
    String language = 'ta',
    String timezone = 'Asia/Kolkata',
    String? upiVpaMasked,
  }) async {
    final entityId = id ?? UuidV7.generate(now: _nowProvider());
    final payload = <String, Object?>{
      'id': entityId,
      'name': name,
      'village': village,
      'district': district,
      'state': state,
      'language': language,
      'timezone': timezone,
      'settings_json': settingsJson,
      'upi_vpa_masked': upiVpaMasked,
    };
    return _commitWrite(
      groupId: entityId,
      profileId: profileId,
      actorKind: 'human',
      action: 'create_group',
      entity: 'group',
      entityId: entityId,
      opType: 'create',
      baseVersion: 0,
      payload: payload,
      beforeJson: null,
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.insertGroup(
          GroupsCompanion.insert(
            id: entityId,
            name: name,
            village: village,
            district: district,
            state: state,
            language: Value(language),
            timezone: Value(timezone),
            settingsJson: settingsJson,
            upiVpaMasked: Value(upiVpaMasked),
            createdAt: nowMs,
            updatedAt: nowMs,
            originDeviceId: _deviceId,
          ),
        );
        return entityId;
      },
    );
  }

  Future<String> createMember({
    required String profileId,
    required String groupId,
    required String displayName,
    required String displayNameTa,
    required String phoneE164,
    required String role,
    required String skillsJson,
    required int dailyRateUnits,
    required String pinHash,
    String? id,
  }) async {
    final entityId = id ?? UuidV7.generate(now: _nowProvider());
    final payload = <String, Object?>{
      'id': entityId,
      'group_id': groupId,
      'display_name': displayName,
      'role': role,
      'daily_rate_units': dailyRateUnits,
    };
    return _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: 'human',
      action: 'create_member',
      entity: 'member',
      entityId: entityId,
      opType: 'create',
      baseVersion: 0,
      payload: payload,
      beforeJson: null,
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.insertMember(
          MembersCompanion.insert(
            id: entityId,
            groupId: groupId,
            displayName: displayName,
            displayNameTa: displayNameTa,
            phoneE164: phoneE164,
            role: role,
            skillsJson: skillsJson,
            dailyRateUnits: dailyRateUnits,
            pinHash: pinHash,
            createdAt: nowMs,
            updatedAt: nowMs,
            originDeviceId: _deviceId,
          ),
        );
        return entityId;
      },
    );
  }

  Future<void> updateMemberAuth({
    required String actorProfileId,
    required String groupId,
    required String memberId,
    required int baseVersion,
    required String action,
    String? newPinHash,
    int? failedPinAttempts,
    int? lockedUntilMs,
    bool clearLockout = false,
  }) async {
    final payload = <String, Object?>{
      'member_id': memberId,
      'failed_pin_attempts': failedPinAttempts,
      'locked_until_ms': lockedUntilMs,
      'pin_reset': newPinHash != null,
    };
    await _commitWrite(
      groupId: groupId,
      profileId: actorProfileId,
      actorKind: 'human',
      action: action,
      entity: 'member',
      entityId: memberId,
      opType: 'update',
      baseVersion: baseVersion,
      payload: payload,
      beforeJson: jsonEncode({'version': baseVersion}),
      afterJson: jsonEncode({'version': baseVersion + 1, ...payload}),
      applyEntity: (exec, nowMs) async {
        await exec.updateMember(
          memberId,
          MembersCompanion(
            pinHash: newPinHash != null
                ? Value(newPinHash)
                : const Value.absent(),
            failedPinAttempts: failedPinAttempts != null
                ? Value(failedPinAttempts)
                : const Value.absent(),
            lockedUntilMs: clearLockout
                ? const Value(null)
                : (lockedUntilMs != null
                      ? Value(lockedUntilMs)
                      : const Value.absent()),
            version: Value(baseVersion + 1),
            updatedAt: Value(nowMs),
          ),
        );
      },
    );
  }

  Future<String> createConsent({
    required String actorProfileId,
    required String groupId,
    required String memberId,
    required String purpose,
    required bool granted,
    required String method,
    required String transcriptHash,
    String? witnessProfileId,
  }) async {
    final entityId = UuidV7.generate(now: _nowProvider());
    final payload = <String, Object?>{
      'id': entityId,
      'member_id': memberId,
      'purpose': purpose,
      'granted': granted,
      'method': method,
      'witness_profile_id': witnessProfileId,
      'transcript_hash': transcriptHash,
    };
    return _commitWrite(
      groupId: groupId,
      profileId: actorProfileId,
      actorKind: 'human',
      action: 'grant_consent',
      entity: 'consent',
      entityId: entityId,
      opType: 'create',
      baseVersion: 0,
      payload: payload,
      beforeJson: null,
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.insertConsent(
          ConsentsCompanion.insert(
            id: entityId,
            groupId: groupId,
            memberId: memberId,
            purpose: purpose,
            granted: granted,
            method: method,
            witnessProfileId: Value(witnessProfileId),
            transcriptHash: transcriptHash,
            grantedAt: nowMs,
            createdAt: nowMs,
            updatedAt: nowMs,
            originDeviceId: _deviceId,
          ),
        );
        return entityId;
      },
    );
  }

  Future<void> revokeConsent({
    required String actorProfileId,
    required String groupId,
    required String consentId,
  }) async {
    final existing = await _db.getConsentById(consentId);
    if (existing == null) {
      throw StateError('Consent not found: $consentId');
    }
    final payload = <String, Object?>{
      'consent_id': consentId,
      'granted': false,
    };
    await _commitWrite(
      groupId: groupId,
      profileId: actorProfileId,
      actorKind: 'human',
      action: 'revoke_consent',
      entity: 'consent',
      entityId: consentId,
      opType: 'update',
      baseVersion: existing.version,
      payload: payload,
      beforeJson: jsonEncode({'granted': existing.granted}),
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.updateConsent(
          consentId,
          ConsentsCompanion(
            granted: const Value(false),
            revokedAt: Value(nowMs),
            version: Value(existing.version + 1),
            updatedAt: Value(nowMs),
          ),
        );
      },
    );
  }

  Future<String> createOrder({
    required String profileId,
    required String groupId,
    required String productName,
    required String productNameTa,
    required int quantity,
    required int orderValuePaise,
    required String deadline,
    required String status,
    required String intakeChannel,
    String? id,
    int? ratePaisePerUnit,
    String? buyerName,
  }) async {
    final entityId = id ?? UuidV7.generate(now: _nowProvider());
    final payload = <String, Object?>{
      'id': entityId,
      'product_name': productName,
      'quantity': quantity,
      'order_value_paise': orderValuePaise,
      'rate_paise_per_unit': ratePaisePerUnit,
      'deadline': deadline,
      'status': status,
    };
    return _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: 'human',
      action: 'create_order',
      entity: 'order',
      entityId: entityId,
      opType: 'create',
      baseVersion: 0,
      payload: payload,
      beforeJson: null,
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.insertOrder(
          OrdersCompanion.insert(
            id: entityId,
            groupId: groupId,
            productName: productName,
            productNameTa: productNameTa,
            quantity: quantity,
            orderValuePaise: orderValuePaise,
            ratePaisePerUnit: Value(ratePaisePerUnit),
            buyerName: Value(buyerName),
            deadline: deadline,
            status: status,
            intakeChannel: intakeChannel,
            createdAt: nowMs,
            updatedAt: nowMs,
            originDeviceId: _deviceId,
          ),
        );
        return entityId;
      },
    );
  }

  Future<void> updateOrderStatus({
    required String profileId,
    required String groupId,
    required String orderId,
    required String newStatus,
    String actorKind = 'human',
    String? proposalId,
  }) async {
    final existing = await _db.getOrderById(orderId);
    if (existing == null) throw StateError('Order not found: $orderId');
    final payload = <String, Object?>{'order_id': orderId, 'status': newStatus};
    await _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: actorKind,
      action: 'update_order_status',
      entity: 'order',
      entityId: orderId,
      opType: 'update',
      baseVersion: existing.version,
      payload: payload,
      beforeJson: jsonEncode({'status': existing.status}),
      afterJson: jsonEncode(payload),
      proposalId: proposalId,
      applyEntity: (exec, nowMs) async {
        await exec.updateOrder(
          orderId,
          OrdersCompanion(
            status: Value(newStatus),
            version: Value(existing.version + 1),
            updatedAt: Value(nowMs),
          ),
        );
      },
    );
  }

  Future<void> updateOrderDetails({
    required String profileId,
    required String groupId,
    required String orderId,
    String? costingSnapshotJson,
    String? newDeadline,
    int? newRatePaisePerUnit,
    int? newOrderValuePaise,
    String actorKind = 'human',
    String? proposalId,
  }) async {
    final existing = await _db.getOrderById(orderId);
    if (existing == null) throw StateError('Order not found: $orderId');
    final payload = <String, Object?>{
      'order_id': orderId,
      if (costingSnapshotJson != null)
        'costing_snapshot_json': costingSnapshotJson,
      if (newDeadline != null) 'deadline': newDeadline,
      if (newRatePaisePerUnit != null)
        'rate_paise_per_unit': newRatePaisePerUnit,
      if (newOrderValuePaise != null) 'order_value_paise': newOrderValuePaise,
    };
    await _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: actorKind,
      action: 'update_order_details',
      entity: 'order',
      entityId: orderId,
      opType: 'update',
      baseVersion: existing.version,
      payload: payload,
      beforeJson: jsonEncode(<String, Object?>{
        'deadline': existing.deadline,
        'rate_paise_per_unit': existing.ratePaisePerUnit,
        'order_value_paise': existing.orderValuePaise,
      }),
      afterJson: jsonEncode(payload),
      proposalId: proposalId,
      applyEntity: (exec, nowMs) async {
        await exec.updateOrder(
          orderId,
          OrdersCompanion(
            costingSnapshotJson: costingSnapshotJson != null
                ? Value(costingSnapshotJson)
                : const Value.absent(),
            deadline: newDeadline != null
                ? Value(newDeadline)
                : const Value.absent(),
            ratePaisePerUnit: newRatePaisePerUnit != null
                ? Value(newRatePaisePerUnit)
                : const Value.absent(),
            orderValuePaise: newOrderValuePaise != null
                ? Value(newOrderValuePaise)
                : const Value.absent(),
            version: Value(existing.version + 1),
            updatedAt: Value(nowMs),
          ),
        );
      },
    );
  }

  Future<void> softDeleteOrder({
    required String profileId,
    required String groupId,
    required String orderId,
  }) async {
    final existing = await _db.getOrderById(orderId);
    if (existing == null) throw StateError('Order not found: $orderId');
    final payload = <String, Object?>{'order_id': orderId, 'deleted': true};
    await _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: 'human',
      action: 'soft_delete_order',
      entity: 'order',
      entityId: orderId,
      opType: 'delete',
      baseVersion: existing.version,
      payload: payload,
      beforeJson: jsonEncode({'status': existing.status}),
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.updateOrder(
          orderId,
          OrdersCompanion(
            deletedAt: Value(nowMs),
            version: Value(existing.version + 1),
            updatedAt: Value(nowMs),
          ),
        );
      },
    );
  }

  Future<String> writeAllocationLine({
    required String profileId,
    required String groupId,
    required String orderId,
    required String memberId,
    required int units,
    required String reasonTa,
    required String reasonEn,
    required int allocationVersion,
    String actorKind = 'human',
    String? proposalId,
  }) async {
    final entityId = UuidV7.generate(now: _nowProvider());
    final payload = <String, Object?>{
      'order_id': orderId,
      'member_id': memberId,
      'units': units,
      'allocation_version': allocationVersion,
    };
    return _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: actorKind,
      action: 'write_allocation_line',
      entity: 'allocation_line',
      entityId: entityId,
      opType: 'create',
      baseVersion: 0,
      payload: payload,
      beforeJson: null,
      afterJson: jsonEncode(payload),
      proposalId: proposalId,
      applyEntity: (exec, nowMs) async {
        await exec.insertAllocationLine(
          AllocationLinesCompanion.insert(
            id: entityId,
            groupId: groupId,
            orderId: orderId,
            memberId: memberId,
            units: units,
            reasonTa: reasonTa,
            reasonEn: reasonEn,
            allocationVersion: allocationVersion,
            createdAt: nowMs,
            updatedAt: nowMs,
            originDeviceId: _deviceId,
          ),
        );
        return entityId;
      },
    );
  }

  Future<String> appendProgressEntry({
    required String profileId,
    required String groupId,
    required String orderId,
    required String memberId,
    required String workDate,
    required int units,
    required String channel,
    required String reportedByProfileId,
    String? transcript,
    int? sttConfidenceBps,
  }) async {
    final entityId = UuidV7.generate(now: _nowProvider());
    final payload = <String, Object?>{
      'order_id': orderId,
      'member_id': memberId,
      'work_date': workDate,
      'units': units,
      'channel': channel,
      'reported_by_profile_id': reportedByProfileId,
    };
    return _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: 'human',
      action: 'append_progress_entry',
      entity: 'progress_entry',
      entityId: entityId,
      opType: 'create',
      baseVersion: 0,
      payload: payload,
      beforeJson: null,
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.insertProgressEntry(
          ProgressEntriesCompanion.insert(
            id: entityId,
            groupId: groupId,
            orderId: orderId,
            memberId: memberId,
            workDate: workDate,
            units: units,
            acceptedUnits: Value(units),
            channel: channel,
            transcript: Value(transcript),
            sttConfidenceBps: Value(sttConfidenceBps),
            reportedByProfileId: reportedByProfileId,
            createdAt: nowMs,
            updatedAt: nowMs,
            originDeviceId: _deviceId,
          ),
        );
        return entityId;
      },
    );
  }

  Future<String> createLedger({
    required String profileId,
    required String groupId,
    required String orderId,
    required int ruleVersion,
    required int poolPaise,
    required int totalGrossPaise,
    required int totalNetPaise,
    required int residualToFundPaise,
    required String inputHash,
    required String deviceResultHash,
    required String status,
  }) async {
    final entityId = UuidV7.generate(now: _nowProvider());
    final payload = <String, Object?>{
      'order_id': orderId,
      'pool_paise': poolPaise,
      'total_gross_paise': totalGrossPaise,
      'total_net_paise': totalNetPaise,
      'device_result_hash': deviceResultHash,
    };
    return _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: 'system',
      action: 'create_ledger',
      entity: 'ledger',
      entityId: entityId,
      opType: 'create',
      baseVersion: 0,
      payload: payload,
      beforeJson: null,
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.insertLedger(
          LedgersCompanion.insert(
            id: entityId,
            groupId: groupId,
            orderId: orderId,
            ruleVersion: ruleVersion,
            poolPaise: poolPaise,
            totalGrossPaise: totalGrossPaise,
            totalNetPaise: totalNetPaise,
            residualToFundPaise: residualToFundPaise,
            inputHash: inputHash,
            deviceResultHash: deviceResultHash,
            status: status,
            createdAt: nowMs,
            updatedAt: nowMs,
            originDeviceId: _deviceId,
          ),
        );
        return entityId;
      },
    );
  }

  Future<String> appendLedgerLine({
    required String profileId,
    required String groupId,
    required String ledgerId,
    required String? memberId,
    required String kind,
    required int? units,
    required int? ratePaise,
    required int amountPaise,
    required String explanationTa,
    required String explanationEn,
  }) async {
    final entityId = UuidV7.generate(now: _nowProvider());
    final payload = <String, Object?>{
      'ledger_id': ledgerId,
      'member_id': memberId,
      'kind': kind,
      'amount_paise': amountPaise,
    };
    return _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: 'system',
      action: 'append_ledger_line',
      entity: 'ledger_line',
      entityId: entityId,
      opType: 'create',
      baseVersion: 0,
      payload: payload,
      beforeJson: null,
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.insertLedgerLine(
          LedgerLinesCompanion.insert(
            id: entityId,
            groupId: groupId,
            ledgerId: ledgerId,
            memberId: Value(memberId),
            kind: kind,
            units: Value(units),
            ratePaise: Value(ratePaise),
            amountPaise: amountPaise,
            explanationTa: explanationTa,
            explanationEn: explanationEn,
            createdAt: nowMs,
            updatedAt: nowMs,
            originDeviceId: _deviceId,
          ),
        );
        return entityId;
      },
    );
  }

  Future<String> createAnnouncement({
    required String profileId,
    required String groupId,
    required String textTa,
    required String textEn,
  }) async {
    final entityId = UuidV7.generate(now: _nowProvider());
    final payload = <String, Object?>{
      'id': entityId,
      'text_ta': textTa,
      'text_en': textEn,
    };
    return _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: 'human',
      action: 'create_announcement',
      entity: 'announcement',
      entityId: entityId,
      opType: 'create',
      baseVersion: 0,
      payload: payload,
      beforeJson: null,
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.insertAnnouncement(
          AnnouncementsCompanion.insert(
            id: entityId,
            groupId: groupId,
            authorProfileId: profileId,
            textTa: textTa,
            textEn: textEn,
            createdAt: nowMs,
            updatedAt: nowMs,
            originDeviceId: _deviceId,
          ),
        );
        return entityId;
      },
    );
  }

  Future<String> createPayoutRule({
    required String profileId,
    required String groupId,
    required String orderId,
    required String ruleJson,
    required int ruleVersion,
  }) async {
    final existing = await _db.getPayoutRuleForOrder(orderId);
    if (existing != null) {
      final payload = <String, Object?>{
        'order_id': orderId,
        'rule_version': ruleVersion,
        'rule_json': ruleJson,
      };
      await _commitWrite(
        groupId: groupId,
        profileId: profileId,
        actorKind: 'human',
        action: 'update_payout_rule',
        entity: 'payout_rule',
        entityId: existing.id,
        opType: 'update',
        baseVersion: existing.version,
        payload: payload,
        beforeJson: existing.ruleJson,
        afterJson: jsonEncode(payload),
        applyEntity: (exec, nowMs) async {
          await exec.updatePayoutRule(
            existing.id,
            PayoutRulesCompanion(
              ruleJson: Value(ruleJson),
              ruleVersion: Value(ruleVersion),
              agreedAt: Value(nowMs),
              agreedByProfileId: Value(profileId),
              version: Value(existing.version + 1),
              updatedAt: Value(nowMs),
            ),
          );
        },
      );
      return existing.id;
    }

    final entityId = UuidV7.generate(now: _nowProvider());
    final payload = <String, Object?>{
      'order_id': orderId,
      'rule_version': ruleVersion,
      'rule_json': ruleJson,
    };
    return _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: 'human',
      action: 'create_payout_rule',
      entity: 'payout_rule',
      entityId: entityId,
      opType: 'create',
      baseVersion: 0,
      payload: payload,
      beforeJson: null,
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.insertPayoutRule(
          PayoutRulesCompanion.insert(
            id: entityId,
            groupId: groupId,
            orderId: orderId,
            ruleJson: ruleJson,
            ruleVersion: ruleVersion,
            agreedAt: nowMs,
            agreedByProfileId: profileId,
            createdAt: nowMs,
            updatedAt: nowMs,
            originDeviceId: _deviceId,
          ),
        );
        return entityId;
      },
    );
  }

  Future<String> createProposal({
    required String profileId,
    required String groupId,
    required String orderId,
    required String kind,
    required String payloadJson,
    required String reasonsJson,
    required int expiresAtMs,
    String? id,
    String actorKind = 'agent',
  }) async {
    final entityId = id ?? UuidV7.generate(now: _nowProvider());
    final payload = <String, Object?>{
      'id': entityId,
      'order_id': orderId,
      'kind': kind,
      'expires_at': expiresAtMs,
      'payload_json': payloadJson,
      'reasons_json': reasonsJson,
    };
    return _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: actorKind,
      action: 'create_proposal',
      entity: 'proposal',
      entityId: entityId,
      opType: 'create',
      baseVersion: 0,
      payload: payload,
      beforeJson: null,
      afterJson: jsonEncode(payload),
      proposalId: entityId,
      applyEntity: (exec, nowMs) async {
        await exec.insertProposal(
          ProposalsCompanion.insert(
            id: entityId,
            groupId: groupId,
            orderId: orderId,
            kind: kind,
            payloadJson: payloadJson,
            reasonsJson: reasonsJson,
            status: 'pending',
            createdBy: actorKind,
            expiresAt: expiresAtMs,
            createdAt: nowMs,
            updatedAt: nowMs,
            originDeviceId: _deviceId,
          ),
        );
        return entityId;
      },
    );
  }

  Future<void> updateProposalState({
    required String profileId,
    required String groupId,
    required String proposalId,
    required String newStatus,
    required String actorKind,
    required String action,
    String? decidedByProfileId,
    int? decidedAtMs,
  }) async {
    final existing = await _db.getProposalById(proposalId);
    if (existing == null) throw StateError('Proposal not found: $proposalId');
    final payload = <String, Object?>{
      'proposal_id': proposalId,
      'status': newStatus,
      if (decidedByProfileId != null) 'decided_by': decidedByProfileId,
    };
    await _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: actorKind,
      action: action,
      entity: 'proposal',
      entityId: proposalId,
      opType: 'update',
      baseVersion: existing.version,
      payload: payload,
      beforeJson: jsonEncode(<String, Object?>{'status': existing.status}),
      afterJson: jsonEncode(payload),
      proposalId: proposalId,
      applyEntity: (exec, nowMs) async {
        await exec.updateProposal(
          proposalId,
          ProposalsCompanion(
            status: Value(newStatus),
            decidedByProfileId: decidedByProfileId != null
                ? Value(decidedByProfileId)
                : const Value.absent(),
            decidedAt: decidedAtMs != null
                ? Value(decidedAtMs)
                : const Value.absent(),
            version: Value(existing.version + 1),
            updatedAt: Value(nowMs),
          ),
        );
      },
    );
  }

  Future<String> createDelayAlert({
    required String profileId,
    required String groupId,
    required String orderId,
    required String? memberId,
    required String forecastFinish,
    required int daysLate,
    required String severity,
  }) async {
    final entityId = UuidV7.generate(now: _nowProvider());
    final payload = <String, Object?>{
      'order_id': orderId,
      'member_id': memberId,
      'forecast_finish': forecastFinish,
      'days_late': daysLate,
      'severity': severity,
    };
    return _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: 'agent',
      action: 'create_delay_alert',
      entity: 'delay_alert',
      entityId: entityId,
      opType: 'create',
      baseVersion: 0,
      payload: payload,
      beforeJson: null,
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.insertDelayAlert(
          DelayAlertsCompanion.insert(
            id: entityId,
            groupId: groupId,
            orderId: orderId,
            memberId: Value(memberId),
            forecastFinish: forecastFinish,
            daysLate: daysLate,
            severity: severity,
            status: 'open',
            createdAt: nowMs,
            updatedAt: nowMs,
            originDeviceId: _deviceId,
          ),
        );
        return entityId;
      },
    );
  }

  Future<void> resolveDelayAlert({
    required String profileId,
    required String groupId,
    required String alertId,
    required String newStatus,
    String actorKind = 'human',
    String? proposalId,
  }) async {
    final existingList = await _db.getOpenDelayAlertsForGroup(groupId);
    final matches = existingList.where((a) => a.id == alertId);
    if (matches.isEmpty) return;
    final existing = matches.first;
    final payload = <String, Object?>{'alert_id': alertId, 'status': newStatus};
    await _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: actorKind,
      action: 'update_delay_alert',
      entity: 'delay_alert',
      entityId: alertId,
      opType: 'update',
      baseVersion: existing.version,
      payload: payload,
      beforeJson: jsonEncode(<String, Object?>{'status': existing.status}),
      afterJson: jsonEncode(payload),
      proposalId: proposalId,
      applyEntity: (exec, nowMs) async {
        await exec.updateDelayAlert(
          alertId,
          DelayAlertsCompanion(
            status: Value(newStatus),
            version: Value(existing.version + 1),
            updatedAt: Value(nowMs),
          ),
        );
      },
    );
  }

  Future<void> updateLedgerState({
    required String profileId,
    required String groupId,
    required String ledgerId,
    required String newStatus,
    int? publishedAtMs,
    int? disputeWindowEndsAtMs,
    String actorKind = 'human',
  }) async {
    final existing = await _db.getLedgerById(ledgerId);
    if (existing == null) throw StateError('Ledger not found: $ledgerId');
    final payload = <String, Object?>{
      'ledger_id': ledgerId,
      'status': newStatus,
      if (publishedAtMs != null) 'published_at': publishedAtMs,
      if (disputeWindowEndsAtMs != null)
        'dispute_window_ends_at': disputeWindowEndsAtMs,
    };
    await _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: actorKind,
      action: 'update_ledger_status',
      entity: 'ledger',
      entityId: ledgerId,
      opType: 'update',
      baseVersion: existing.version,
      payload: payload,
      beforeJson: jsonEncode(<String, Object?>{'status': existing.status}),
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.updateLedger(
          ledgerId,
          LedgersCompanion(
            status: Value(newStatus),
            publishedAt: publishedAtMs != null
                ? Value(publishedAtMs)
                : const Value.absent(),
            disputeWindowEndsAt: disputeWindowEndsAtMs != null
                ? Value(disputeWindowEndsAtMs)
                : const Value.absent(),
            version: Value(existing.version + 1),
            updatedAt: Value(nowMs),
          ),
        );
      },
    );
  }

  Future<void> updateLedgerTotals({
    required String profileId,
    required String groupId,
    required String ledgerId,
    required int poolPaise,
    required int totalGrossPaise,
    required int totalNetPaise,
    required int residualToFundPaise,
    required String deviceResultHash,
    String? newStatus,
    String actorKind = 'system',
  }) async {
    final existing = await _db.getLedgerById(ledgerId);
    if (existing == null) throw StateError('Ledger not found: $ledgerId');
    final payload = <String, Object?>{
      'ledger_id': ledgerId,
      'pool_paise': poolPaise,
      'total_gross_paise': totalGrossPaise,
      'total_net_paise': totalNetPaise,
      'residual_to_fund_paise': residualToFundPaise,
      'device_result_hash': deviceResultHash,
      'verified': false,
      if (newStatus != null) 'status': newStatus,
    };
    await _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: actorKind,
      action: 'recompute_ledger_totals',
      entity: 'ledger',
      entityId: ledgerId,
      opType: 'update',
      baseVersion: existing.version,
      payload: payload,
      beforeJson: jsonEncode(<String, Object?>{
        'device_result_hash': existing.deviceResultHash,
        'total_net_paise': existing.totalNetPaise,
      }),
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.updateLedger(
          ledgerId,
          LedgersCompanion(
            poolPaise: Value(poolPaise),
            totalGrossPaise: Value(totalGrossPaise),
            totalNetPaise: Value(totalNetPaise),
            residualToFundPaise: Value(residualToFundPaise),
            deviceResultHash: Value(deviceResultHash),
            serverResultHash: const Value(null),
            verified: const Value(false),
            status: newStatus != null ? Value(newStatus) : const Value.absent(),
            version: Value(existing.version + 1),
            updatedAt: Value(nowMs),
          ),
        );
      },
    );
  }

  Future<void> updateLedgerLineRecompute({
    required String profileId,
    required String groupId,
    required String ledgerLineId,
    required int? units,
    required int? ratePaise,
    required int amountPaise,
    required String explanationTa,
    required String explanationEn,
  }) async {
    final existing = await _db.getLedgerLineById(ledgerLineId);
    if (existing == null) {
      throw StateError('LedgerLine not found: $ledgerLineId');
    }
    final payload = <String, Object?>{
      'ledger_id': existing.ledgerId,
      'member_id': existing.memberId,
      'kind': existing.kind,
      'units': units,
      'rate_paise': ratePaise,
      'amount_paise': amountPaise,
    };
    await _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: 'system',
      action: 'recompute_ledger_line',
      entity: 'ledger_line',
      entityId: ledgerLineId,
      opType: 'update',
      baseVersion: existing.version,
      payload: payload,
      beforeJson: jsonEncode(<String, Object?>{
        'units': existing.units,
        'amount_paise': existing.amountPaise,
      }),
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.updateLedgerLine(
          ledgerLineId,
          LedgerLinesCompanion(
            units: Value(units),
            ratePaise: Value(ratePaise),
            amountPaise: Value(amountPaise),
            explanationTa: Value(explanationTa),
            explanationEn: Value(explanationEn),
            version: Value(existing.version + 1),
            updatedAt: Value(nowMs),
          ),
        );
      },
    );
  }

  Future<void> markLedgerVerifiedFromServer({
    required String profileId,
    required String groupId,
    required String ledgerId,
    required String serverResultHash,
    required bool verified,
  }) async {
    final existing = await _db.getLedgerById(ledgerId);
    if (existing == null) throw StateError('Ledger not found: $ledgerId');
    final payload = <String, Object?>{
      'ledger_id': ledgerId,
      'server_result_hash': serverResultHash,
      'verified': verified,
    };
    await _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: 'system',
      action: 'verify_ledger_from_server',
      entity: 'ledger',
      entityId: ledgerId,
      opType: 'update',
      baseVersion: existing.version,
      payload: payload,
      beforeJson: jsonEncode(<String, Object?>{
        'verified': existing.verified,
        'server_result_hash': existing.serverResultHash,
      }),
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.updateLedger(
          ledgerId,
          LedgersCompanion(
            serverResultHash: Value(serverResultHash),
            verified: Value(verified),
            version: Value(existing.version + 1),
            updatedAt: Value(nowMs),
          ),
        );
      },
    );
  }

  Future<String> createDispute({
    required String profileId,
    required String groupId,
    required String ledgerLineId,
    required String raisedByMemberId,
    required String reasonCode,
    String? voiceTranscript,
    int? claimedUnits,
  }) async {
    final entityId = UuidV7.generate(now: _nowProvider());
    final payload = <String, Object?>{
      'ledger_line_id': ledgerLineId,
      'raised_by_member_id': raisedByMemberId,
      'reason_code': reasonCode,
      if (voiceTranscript != null) 'voice_transcript': voiceTranscript,
      if (claimedUnits != null) 'claimed_units': claimedUnits,
    };
    return _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: 'human',
      action: 'open_dispute',
      entity: 'dispute',
      entityId: entityId,
      opType: 'create',
      baseVersion: 0,
      payload: payload,
      beforeJson: null,
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.insertDispute(
          DisputesCompanion.insert(
            id: entityId,
            groupId: groupId,
            ledgerLineId: ledgerLineId,
            raisedByMemberId: raisedByMemberId,
            reasonCode: reasonCode,
            voiceTranscript: Value(voiceTranscript),
            claimedUnits: Value(claimedUnits),
            status: 'open',
            createdAt: nowMs,
            updatedAt: nowMs,
            originDeviceId: _deviceId,
          ),
        );
        return entityId;
      },
    );
  }

  Future<void> resolveDisputeRecord({
    required String profileId,
    required String groupId,
    required String disputeId,
    required String newStatus,
    required String note,
  }) async {
    final existing = await _db.getDisputeById(disputeId);
    if (existing == null) throw StateError('Dispute not found: $disputeId');
    final payload = <String, Object?>{
      'dispute_id': disputeId,
      'status': newStatus,
      'note': note,
    };
    await _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: 'human',
      action: 'resolve_dispute',
      entity: 'dispute',
      entityId: disputeId,
      opType: 'update',
      baseVersion: existing.version,
      payload: payload,
      beforeJson: jsonEncode(<String, Object?>{'status': existing.status}),
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.updateDispute(
          disputeId,
          DisputesCompanion(
            status: Value(newStatus),
            resolutionNote: Value(note),
            resolvedBy: Value(profileId),
            resolvedAt: Value(nowMs),
            version: Value(existing.version + 1),
            updatedAt: Value(nowMs),
          ),
        );
      },
    );
  }

  Future<String> createApproval({
    required String profileId,
    required String groupId,
    required String ledgerId,
    required String roleAtApproval,
    required String decision,
    required bool pinVerified,
  }) async {
    final existingList = await _db.getApprovalsForLedger(ledgerId);
    final existing = existingList
        .where(
          (a) => a.profileId == profileId && a.roleAtApproval == roleAtApproval,
        )
        .firstOrNull;
    final nowMs = _nowMs();
    if (existing != null) {
      final payload = <String, Object?>{
        'ledger_id': ledgerId,
        'profile_id': profileId,
        'role_at_approval': roleAtApproval,
        'decision': decision,
        'pin_verified': pinVerified,
      };
      await _commitWrite(
        groupId: groupId,
        profileId: profileId,
        actorKind: 'human',
        action: 'update_approval',
        entity: 'approval',
        entityId: existing.id,
        opType: 'update',
        baseVersion: existing.version,
        payload: payload,
        beforeJson: jsonEncode(<String, Object?>{
          'decision': existing.decision,
        }),
        afterJson: jsonEncode(payload),
        applyEntity: (exec, ts) async {
          await exec.updateApproval(
            existing.id,
            ApprovalsCompanion(
              decision: Value(decision),
              pinVerified: Value(pinVerified),
              decidedAt: Value(nowMs),
              version: Value(existing.version + 1),
              updatedAt: Value(ts),
            ),
          );
        },
      );
      return existing.id;
    }

    final entityId = UuidV7.generate(now: _nowProvider());
    final payload = <String, Object?>{
      'ledger_id': ledgerId,
      'profile_id': profileId,
      'role_at_approval': roleAtApproval,
      'decision': decision,
      'pin_verified': pinVerified,
    };
    return _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: 'human',
      action: 'record_approval',
      entity: 'approval',
      entityId: entityId,
      opType: 'create',
      baseVersion: 0,
      payload: payload,
      beforeJson: null,
      afterJson: jsonEncode(payload),
      applyEntity: (exec, ts) async {
        await exec.insertApproval(
          ApprovalsCompanion.insert(
            id: entityId,
            groupId: groupId,
            ledgerId: ledgerId,
            profileId: profileId,
            roleAtApproval: roleAtApproval,
            decision: decision,
            pinVerified: pinVerified,
            decidedAt: nowMs,
            createdAt: ts,
            updatedAt: ts,
            originDeviceId: _deviceId,
          ),
        );
        return entityId;
      },
    );
  }

  /// Withdraws any prior `member_ack` approval when the member opens a dispute
  /// (`docs/03` §6.6, `T-Q-2`).
  Future<void> withdrawMemberAckForDispute({
    required String profileId,
    required String groupId,
    required String ledgerId,
  }) async {
    final existingList = await _db.getApprovalsForLedger(ledgerId);
    final ackRow = existingList
        .where(
          (a) =>
              a.profileId == profileId &&
              a.roleAtApproval == 'member_ack' &&
              a.decision == 'ack',
        )
        .firstOrNull;
    if (ackRow == null) return;
    final nowMs = _nowMs();
    final payload = <String, Object?>{
      'ledger_id': ledgerId,
      'profile_id': profileId,
      'role_at_approval': 'member_ack',
      'decision': 'withdrawn',
    };
    await _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: 'system',
      action: 'withdraw_member_ack_on_dispute',
      entity: 'approval',
      entityId: ackRow.id,
      opType: 'update',
      baseVersion: ackRow.version,
      payload: payload,
      beforeJson: jsonEncode(<String, Object?>{'decision': ackRow.decision}),
      afterJson: jsonEncode(payload),
      applyEntity: (exec, ts) async {
        await exec.updateApproval(
          ackRow.id,
          ApprovalsCompanion(
            decision: const Value('withdrawn'),
            decidedAt: Value(nowMs),
            version: Value(ackRow.version + 1),
            updatedAt: Value(ts),
          ),
        );
      },
    );
  }

  /// Persists server-authoritative SIMULATED_UPI payout batch & transactions.
  Future<void> saveSimulatedPayoutBatch({
    required String profileId,
    required String groupId,
    required String batchId,
    required String ledgerId,
    required String status,
    required String provider,
    required String idempotencyKey,
    required List<
      ({
        String id,
        String memberId,
        int amountPaise,
        String status,
        String? providerRef,
        int attempts,
        String? lastError,
      })
    >
    txns,
  }) async {
    final existingLedger = await _db.getLedgerById(ledgerId);
    final payload = <String, Object?>{
      'batch_id': batchId,
      'ledger_id': ledgerId,
      'status': status,
      'provider': provider,
      'idempotency_key': idempotencyKey,
      'txn_count': txns.length,
    };
    await _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: 'human',
      action: 'record_simulated_payout',
      entity: 'payout_batch',
      entityId: batchId,
      opType: 'action',
      baseVersion: existingLedger?.version ?? 0,
      payload: payload,
      beforeJson: existingLedger == null
          ? null
          : jsonEncode(<String, Object?>{'status': existingLedger.status}),
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.upsertPayoutBatch(
          PayoutBatchesCompanion.insert(
            id: batchId,
            groupId: groupId,
            ledgerId: ledgerId,
            status: status,
            provider: provider,
            idempotencyKey: idempotencyKey,
            createdAt: nowMs,
            updatedAt: nowMs,
            originDeviceId: 'server',
          ),
        );
        for (final t in txns) {
          await exec.upsertPayoutTxn(
            PayoutTxnsCompanion.insert(
              id: t.id,
              groupId: groupId,
              batchId: batchId,
              memberId: t.memberId,
              amountPaise: t.amountPaise,
              status: t.status,
              providerRef: Value(t.providerRef),
              attempts: Value(t.attempts),
              lastError: Value(t.lastError),
              createdAt: nowMs,
              updatedAt: nowMs,
              originDeviceId: 'server',
            ),
          );
        }
        if (existingLedger != null && status == 'done') {
          await exec.updateLedger(
            ledgerId,
            LedgersCompanion(
              status: const Value('paid'),
              version: Value(existingLedger.version + 1),
              updatedAt: Value(nowMs),
            ),
          );
        }
      },
    );
  }

  Future<void> markPayoutReceiptSpoken({
    required String profileId,
    required String groupId,
    required String txnId,
  }) async {
    final txns = await _db.getPayoutTxnsForMember(profileId);
    final existing = txns.where((t) => t.id == txnId).firstOrNull;
    if (existing == null || existing.receiptSpokenAt != null) return;
    final payload = <String, Object?>{'txn_id': txnId, 'receipt_spoken': true};
    await _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: 'human',
      action: 'mark_payout_receipt_spoken',
      entity: 'payout_txn',
      entityId: txnId,
      opType: 'update',
      baseVersion: existing.version,
      payload: payload,
      beforeJson: null,
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.updatePayoutTxn(
          txnId,
          PayoutTxnsCompanion(
            receiptSpokenAt: Value(nowMs),
            version: Value(existing.version + 1),
            updatedAt: Value(nowMs),
          ),
        );
      },
    );
  }

  /// Appends a commutative adjustment progress entry (`docs/09` §4, `docs/12`
  /// M04 "Correct this") without mutating any existing `progress_entries` row.
  Future<String> appendProgressAdjustment({
    required String profileId,
    required String groupId,
    required String orderId,
    required String memberId,
    required String workDate,
    required int unitsDelta,
    required String targetEntryId,
    required String reason,
  }) async {
    final note = 'adjust:$targetEntryId|$reason';
    return appendProgressEntry(
      profileId: profileId,
      groupId: groupId,
      orderId: orderId,
      memberId: memberId,
      workDate: workDate,
      units: unitsDelta,
      channel: 'adjustment',
      reportedByProfileId: profileId,
      transcript: note,
    );
  }

  /// Records a member "heard" receipt for an announcement (`docs/12` M10).
  Future<String> markAnnouncementHeard({
    required String profileId,
    required String groupId,
    required String announcementId,
    required String memberId,
  }) async {
    final existing = await _db.getAnnouncementReceipt(announcementId, memberId);
    final nowMs = _nowMs();
    if (existing != null) {
      final payload = <String, Object?>{
        'id': existing.id,
        'announcement_id': announcementId,
        'member_id': memberId,
        'heard_at': nowMs,
      };
      await _commitWrite(
        groupId: groupId,
        profileId: profileId,
        actorKind: 'human',
        action: 'mark_announcement_heard',
        entity: 'announcement_receipt',
        entityId: existing.id,
        opType: 'update',
        baseVersion: existing.version,
        payload: payload,
        beforeJson: jsonEncode(<String, Object?>{'heard_at': existing.heardAt}),
        afterJson: jsonEncode(payload),
        applyEntity: (exec, ts) async {
          await exec.updateAnnouncementReceipt(
            existing.id,
            AnnouncementReceiptsCompanion(
              deliveredAt: existing.deliveredAt == null
                  ? Value(ts)
                  : const Value.absent(),
              heardAt: Value(ts),
              version: Value(existing.version + 1),
              updatedAt: Value(ts),
            ),
          );
        },
      );
      return existing.id;
    }

    final entityId = UuidV7.generate(now: _nowProvider());
    final payload = <String, Object?>{
      'id': entityId,
      'announcement_id': announcementId,
      'member_id': memberId,
      'heard_at': nowMs,
    };
    return _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: 'human',
      action: 'mark_announcement_heard',
      entity: 'announcement_receipt',
      entityId: entityId,
      opType: 'create',
      baseVersion: 0,
      payload: payload,
      beforeJson: null,
      afterJson: jsonEncode(payload),
      applyEntity: (exec, ts) async {
        await exec.insertAnnouncementReceipt(
          AnnouncementReceiptsCompanion.insert(
            id: entityId,
            groupId: groupId,
            announcementId: announcementId,
            memberId: memberId,
            deliveredAt: Value(ts),
            heardAt: Value(ts),
            createdAt: ts,
            updatedAt: ts,
            originDeviceId: _deviceId,
          ),
        );
        return entityId;
      },
    );
  }

  /// Updates group settings/rules (L17), bumping version & op-log auditing.
  Future<void> updateGroupSettings({
    required String actorProfileId,
    required String groupId,
    required String settingsJson,
    String action = 'update_group_rules',
  }) async {
    final existing = await _db.getGroupById(groupId);
    if (existing == null) throw StateError('Group not found: $groupId');
    final payload = <String, Object?>{
      'group_id': groupId,
      'settings_json': settingsJson,
    };
    await _commitWrite(
      groupId: groupId,
      profileId: actorProfileId,
      actorKind: 'human',
      action: action,
      entity: 'group',
      entityId: groupId,
      opType: 'update',
      baseVersion: existing.version,
      payload: payload,
      beforeJson: existing.settingsJson,
      afterJson: settingsJson,
      applyEntity: (exec, nowMs) async {
        await exec.updateGroup(
          groupId,
          GroupsCompanion(
            settingsJson: Value(settingsJson),
            version: Value(existing.version + 1),
            updatedAt: Value(nowMs),
          ),
        );
      },
    );
  }

  /// Updates member capacity/skills/role on L11 or L17 second approver picker.
  Future<void> updateMemberProfile({
    required String actorProfileId,
    required String groupId,
    required String memberId,
    int? dailyRateUnits,
    String? skillsJson,
    String? role,
  }) async {
    final existing = await _db.getMemberById(memberId);
    if (existing == null) throw StateError('Member not found: $memberId');
    final payload = <String, Object?>{
      'member_id': memberId,
      if (dailyRateUnits != null) 'daily_rate_units': dailyRateUnits,
      if (skillsJson != null) 'skills_json': skillsJson,
      if (role != null) 'role': role,
    };
    await _commitWrite(
      groupId: groupId,
      profileId: actorProfileId,
      actorKind: 'human',
      action: 'update_member_profile',
      entity: 'member',
      entityId: memberId,
      opType: 'update',
      baseVersion: existing.version,
      payload: payload,
      beforeJson: jsonEncode(<String, Object?>{
        'daily_rate_units': existing.dailyRateUnits,
        'skills_json': existing.skillsJson,
        'role': existing.role,
      }),
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.updateMember(
          memberId,
          MembersCompanion(
            dailyRateUnits: dailyRateUnits != null
                ? Value(dailyRateUnits)
                : const Value.absent(),
            skillsJson: skillsJson != null
                ? Value(skillsJson)
                : const Value.absent(),
            role: role != null ? Value(role) : const Value.absent(),
            version: Value(existing.version + 1),
            updatedAt: Value(nowMs),
          ),
        );
      },
    );
  }

  /// Records non-medical availability block (`docs/16` §3, `docs/13` L11).
  Future<String> createAvailability({
    required String actorProfileId,
    required String groupId,
    required String memberId,
    required String dateFrom,
    required String dateTo,
    required String reasonCode,
  }) async {
    final entityId = UuidV7.generate(now: _nowProvider());
    final payload = <String, Object?>{
      'member_id': memberId,
      'date_from': dateFrom,
      'date_to': dateTo,
      'reason_code': reasonCode,
    };
    return _commitWrite(
      groupId: groupId,
      profileId: actorProfileId,
      actorKind: 'human',
      action: 'create_availability',
      entity: 'availability',
      entityId: entityId,
      opType: 'create',
      baseVersion: 0,
      payload: payload,
      beforeJson: null,
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.insertAvailability(
          AvailabilitiesCompanion.insert(
            id: entityId,
            groupId: groupId,
            memberId: memberId,
            dateFrom: dateFrom,
            dateTo: dateTo,
            reasonCode: reasonCode,
            createdAt: nowMs,
            updatedAt: nowMs,
            originDeviceId: _deviceId,
          ),
        );
        return entityId;
      },
    );
  }

  /// Appends a BOM item line for order costing on L04.
  Future<String> createBomLine({
    required String actorProfileId,
    required String groupId,
    required String orderId,
    required String item,
    required int qtyPerUnitMilli,
    required int unitPricePaise,
  }) async {
    final entityId = UuidV7.generate(now: _nowProvider());
    final payload = <String, Object?>{
      'order_id': orderId,
      'item': item,
      'qty_per_unit_milli': qtyPerUnitMilli,
      'unit_price_paise': unitPricePaise,
    };
    return _commitWrite(
      groupId: groupId,
      profileId: actorProfileId,
      actorKind: 'human',
      action: 'create_bom_line',
      entity: 'bom_line',
      entityId: entityId,
      opType: 'create',
      baseVersion: 0,
      payload: payload,
      beforeJson: null,
      afterJson: jsonEncode(payload),
      applyEntity: (exec, nowMs) async {
        await exec.insertBomLine(
          BomLinesCompanion.insert(
            id: entityId,
            groupId: groupId,
            orderId: orderId,
            item: item,
            qtyPerUnitMilli: qtyPerUnitMilli,
            unitPricePaise: unitPricePaise,
            createdAt: nowMs,
            updatedAt: nowMs,
            originDeviceId: _deviceId,
          ),
        );
        return entityId;
      },
    );
  }

  /// Sends an announcement and queues delivery receipts for group members.
  Future<String> createAnnouncementWithReceipts({
    required String profileId,
    required String groupId,
    required String textTa,
    required String textEn,
  }) async {
    final annId = await createAnnouncement(
      profileId: profileId,
      groupId: groupId,
      textTa: textTa,
      textEn: textEn,
    );
    final members = await _db.getMembersForGroup(groupId);
    for (final m in members) {
      if (m.id == profileId || m.role == 'operator') continue;
      final receiptId = UuidV7.generate(now: _nowProvider());
      final payload = <String, Object?>{
        'announcement_id': annId,
        'member_id': m.id,
      };
      await _commitWrite(
        groupId: groupId,
        profileId: profileId,
        actorKind: 'system',
        action: 'queue_announcement_receipt',
        entity: 'announcement_receipt',
        entityId: receiptId,
        opType: 'create',
        baseVersion: 0,
        payload: payload,
        beforeJson: null,
        afterJson: jsonEncode(payload),
        applyEntity: (exec, ts) async {
          await exec.insertAnnouncementReceipt(
            AnnouncementReceiptsCompanion.insert(
              id: receiptId,
              groupId: groupId,
              announcementId: annId,
              memberId: m.id,
              createdAt: ts,
              updatedAt: ts,
              originDeviceId: _deviceId,
            ),
          );
          return receiptId;
        },
      );
    }
    return annId;
  }
}
