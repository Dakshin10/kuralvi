import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/core/auth/argon2id.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/oplog/op_writer.dart';

final class PinVerifyResult {
  const PinVerifyResult({
    required this.ok,
    required this.locked,
    this.remainingSeconds = 0,
    this.errorMessage,
  });

  final bool ok;
  final bool locked;
  final int remainingSeconds;
  final String? errorMessage;
}

/// Shared-phone profile PIN auth, 3-strike 30 s lockout, and leader reset (`docs/12`, `docs/16`).
final class PinAuthService {
  PinAuthService({
    required KuralviDatabase db,
    required OpWriter opWriter,
    DateTime Function()? nowProvider,
    Argon2Params params = const Argon2Params(),
  })  : _db = db,
        _opWriter = opWriter,
        _nowProvider = nowProvider ?? DateTime.now,
        _params = params;

  static const int maxAttempts = 3;
  static const int lockoutDurationMs = 30 * 1000;

  final KuralviDatabase _db;
  final OpWriter _opWriter;
  final DateTime Function() _nowProvider;
  final Argon2Params _params;

  Future<PinVerifyResult> verifyMemberPin({
    required String memberId,
    required String pin,
  }) async {
    final member = await _db.getMemberById(memberId);
    if (member == null || !member.active || member.deletedAt != null) {
      return const PinVerifyResult(
        ok: false,
        locked: false,
        errorMessage: 'Profile not found or inactive.',
      );
    }

    final nowMs = _nowProvider().toUtc().millisecondsSinceEpoch;
    final lockedUntil = member.lockedUntilMs;
    if (lockedUntil != null && nowMs < lockedUntil) {
      final remainingSec = ((lockedUntil - nowMs) + 999) ~/ 1000;
      return PinVerifyResult(
        ok: false,
        locked: true,
        remainingSeconds: remainingSec,
        errorMessage: 'PIN locked for $remainingSec seconds.',
      );
    }

    final valid = Argon2id.verifyPin(pin, member.pinHash);
    if (valid) {
      if (member.failedPinAttempts > 0 || lockedUntil != null) {
        await _opWriter.updateMemberAuth(
          actorProfileId: memberId,
          groupId: member.groupId,
          memberId: memberId,
          baseVersion: member.version,
          action: 'pin_verify_success',
          failedPinAttempts: 0,
          clearLockout: true,
        );
      }
      return const PinVerifyResult(ok: true, locked: false);
    }

    // Expired lockout window resets attempt count before counting new failures
    final prevAttempts = (lockedUntil != null && nowMs >= lockedUntil)
        ? 0
        : member.failedPinAttempts;
    final nextAttempts = prevAttempts + 1;
    final shouldLock = nextAttempts >= maxAttempts;
    final newLockedUntil = shouldLock ? nowMs + lockoutDurationMs : null;

    await _opWriter.updateMemberAuth(
      actorProfileId: memberId,
      groupId: member.groupId,
      memberId: memberId,
      baseVersion: member.version,
      action: shouldLock ? 'pin_lockout' : 'pin_verify_failed',
      failedPinAttempts: nextAttempts,
      lockedUntilMs: newLockedUntil,
    );

    if (shouldLock) {
      return const PinVerifyResult(
        ok: false,
        locked: true,
        remainingSeconds: 30,
        errorMessage: 'Too many wrong PINs. Wait 30 seconds.',
      );
    }
    return PinVerifyResult(
      ok: false,
      locked: false,
      errorMessage:
          'Incorrect PIN (${maxAttempts - nextAttempts} attempts left).',
    );
  }

  Future<Result<void>> resetMemberPin({
    required String leaderId,
    required String targetMemberId,
    required String newPin,
  }) async {
    final leader = await _db.getMemberById(leaderId);
    if (leader == null || leader.role != Role.leader.name) {
      return const Err(
        DomainError(
          code: DomainErrorCode.notAuthorised,
          message: 'Only a leader may reset a member PIN.',
        ),
      );
    }
    final target = await _db.getMemberById(targetMemberId);
    if (target == null || target.groupId != leader.groupId) {
      return const Err(
        DomainError(
          code: DomainErrorCode.validation,
          message: 'Target member not found in group.',
        ),
      );
    }
    if (newPin.length != 4 || int.tryParse(newPin) == null) {
      return const Err(
        DomainError(
          code: DomainErrorCode.validation,
          message: 'PIN must be exactly 4 digits.',
        ),
      );
    }

    final newHash = Argon2id.hashPin(newPin, params: _params);
    await _opWriter.updateMemberAuth(
      actorProfileId: leaderId,
      groupId: leader.groupId,
      memberId: targetMemberId,
      baseVersion: target.version,
      action: 'leader_pin_reset',
      newPinHash: newHash,
      failedPinAttempts: 0,
      clearLockout: true,
    );
    return const Ok(null);
  }
}

/// Re-prompts for profile PIN before approvals, disputes, or profile switching (`docs/11` §1).
final class PinRepromptService {
  PinRepromptService({required PinAuthService authService})
      : _authService = authService;

  final PinAuthService _authService;

  Future<PinVerifyResult> requirePin({
    required String profileId,
    required String pin,
    required String actionLabel,
  }) {
    return _authService.verifyMemberPin(memberId: profileId, pin: pin);
  }
}
