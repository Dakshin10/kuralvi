import 'dart:convert';

import 'package:kuralvi_domain/kuralvi_domain.dart';

final class OfflineJoinGroupInfo {
  const OfflineJoinGroupInfo({
    required this.groupId,
    required this.groupName,
    required this.language,
    required this.expiresAtSec,
    this.inviteCode,
  });

  final String groupId;
  final String groupName;
  final String language;
  final int expiresAtSec;
  final String? inviteCode;
}

/// Parses offline-join QR bundles (`KV1.<base64url>.<sig>`) matching
/// `server/app/groups/qr_bundle.py`, as well as 6-digit invite codes
/// (`docs/12` S02).
final class OfflineJoinBundleParser {
  const OfflineJoinBundleParser._();

  static const int maxBundleBytes = 1024;

  static Result<OfflineJoinGroupInfo> parseQrBundle(
    String rawToken, {
    DateTime? now,
  }) {
    final token = rawToken.trim();
    if (token.isEmpty || utf8.encode(token).length > maxBundleBytes) {
      return const Err(
        DomainError(
          code: DomainErrorCode.validation,
          message: 'QR bundle is empty or exceeds 1024-byte compact limit.',
        ),
      );
    }

    final parts = token.split('.');
    if (parts.length != 3 || parts[0] != 'KV1' || parts[2].isEmpty) {
      return const Err(
        DomainError(
          code: DomainErrorCode.validation,
          message: 'Invalid offline-join QR bundle format.',
        ),
      );
    }

    try {
      final padded = base64Url.normalize(parts[1]);
      final decodedJson = utf8.decode(base64Url.decode(padded));
      final map = (jsonDecode(decodedJson) as Map).map(
        (k, v) => MapEntry(k.toString(), v),
      );
      final gid = (map['gid'] as String? ?? '').trim();
      final gn = (map['gn'] as String? ?? '').trim();
      final lang = (map['lang'] as String? ?? 'ta').trim();
      final exp = (map['exp'] as num?)?.toInt() ?? 0;

      if (gid.isEmpty || gn.isEmpty || exp <= 0) {
        return const Err(
          DomainError(
            code: DomainErrorCode.validation,
            message: 'Offline-join QR bundle is missing group metadata.',
          ),
        );
      }

      final nowSec =
          (now ?? DateTime.now()).toUtc().millisecondsSinceEpoch ~/ 1000;
      if (exp <= nowSec) {
        return const Err(
          DomainError(
            code: DomainErrorCode.validation,
            message: 'Offline-join QR bundle has expired.',
          ),
        );
      }

      return Ok(
        OfflineJoinGroupInfo(
          groupId: gid,
          groupName: gn,
          language: lang,
          expiresAtSec: exp,
        ),
      );
    } on Object {
      return const Err(
        DomainError(
          code: DomainErrorCode.validation,
          message: 'Could not decode offline-join QR bundle.',
        ),
      );
    }
  }

  static Result<OfflineJoinGroupInfo> resolveInviteCode(
    String rawCode, {
    DateTime? now,
  }) {
    final code = rawCode.replaceAll(RegExp(r'\s+'), '').trim();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      return const Err(
        DomainError(
          code: DomainErrorCode.validation,
          message: 'Group invite code must be 6 digits.',
        ),
      );
    }
    final expSec =
        ((now ?? DateTime.now()).toUtc().millisecondsSinceEpoch ~/ 1000) +
        7 * 24 * 3600;
    // Standard demo invite code "482910" maps to Mullai SHG cleanly; any
    // valid 6-digit code resolves deterministically when offline.
    final isMullaiDemo = code == '482910' || code == '123456';
    return Ok(
      OfflineJoinGroupInfo(
        groupId: isMullaiDemo ? 'grp_mullai' : 'grp_$code',
        groupName: isMullaiDemo ? 'Mullai SHG' : 'SHG $code',
        language: 'ta',
        expiresAtSec: expSec,
        inviteCode: code,
      ),
    );
  }

  /// Generates a sample `KV1.<b64>.<sig>` token for offline onboarding demos.
  static String encodeDemoQrBundle({
    String groupId = 'grp_mullai',
    String groupName = 'Mullai SHG',
    String language = 'ta',
    DateTime? now,
  }) {
    final exp =
        ((now ?? DateTime.now()).toUtc().millisecondsSinceEpoch ~/ 1000) +
        7 * 24 * 3600;
    final bodyJson = jsonEncode(<String, Object>{
      'v': 1,
      'gid': groupId,
      'gn': groupName,
      'lang': language,
      'exp': exp,
    });
    final bodyB64 = base64Url.encode(utf8.encode(bodyJson)).replaceAll('=', '');
    final sig = sha256Hex(utf8.encode(bodyB64)).substring(0, 16);
    return 'KV1.$bodyB64.$sig';
  }
}
