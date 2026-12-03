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
  })  : _db = db,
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
            pinHash:
                newPinHash != null ? Value(newPinHash) : const Value.absent(),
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
  }) async {
    final existing = await _db.getOrderById(orderId);
    if (existing == null) throw StateError('Order not found: $orderId');
    final payload = <String, Object?>{'order_id': orderId, 'status': newStatus};
    await _commitWrite(
      groupId: groupId,
      profileId: profileId,
      actorKind: 'human',
      action: 'update_order_status',
      entity: 'order',
      entityId: orderId,
      opType: 'update',
      baseVersion: existing.version,
      payload: payload,
      beforeJson: jsonEncode({'status': existing.status}),
      afterJson: jsonEncode(payload),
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
}
