import 'dart:convert';

import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/oplog/op_writer.dart';

enum ConsentPurpose {
  coreRecords('core_records'),
  cloudAi('cloud_ai'),
  shareWithLender('share_with_lender');

  const ConsentPurpose(this.wireName);
  final String wireName;
}

enum ConsentMethod {
  voice('voice'),
  tap('tap'),
  assisted('assisted');

  const ConsentMethod(this.wireName);
  final String wireName;
}

/// DPDP consent disclosures (`docs/16` §3, ADR-24).
abstract final class ConsentTexts {
  static const String coreRecordsTa =
      'உங்கள் வேலை மற்றும் சம்பளக் கணக்குகளை உங்கள் குழுவிற்காக '
      'குரல்வி சேமிக்கும். உங்கள் குரல் பதிவுகள் சேமிக்கப்படாது.';
  static const String coreRecordsEn =
      'Kuralvi will keep a record of your work and earnings for your group. '
      'We do not keep your raw voice.';

  static const String cloudAiTa =
      'இணையம் இருக்கும்போது கடினமான வாக்கியங்களைப் புரிந்துகொள்ள Groq '
      '(அமெரிக்கா) மற்றும் இணைய ஒருங்கிணைப்பாளர் உரையாடலுக்கு Lyzr (விருப்பம்) '
      'பயன்படுத்தப்படலாம். ஆர்டர் எண்கள் மற்றும் முதல் பெயர்கள் மட்டுமே '
      'அனுப்பப்படும்; தொலைபேசி எண்கள் அல்லது பண முடிவுகள் அனுப்பப்படாது.';

  static const String cloudAiEn =
      'When online, hard-to-understand speech text may be sent to Groq, and '
      'optional dashboard chat may use Lyzr. Only transcript text, IDs, and '
      'first names are shared — never phone numbers, raw audio, or money '
      'decisions.';
}

/// Purpose-specific DPDP consent management (`docs/04`, `docs/16` §3).
final class ConsentService {
  ConsentService({
    required KuralviDatabase db,
    required OpWriter opWriter,
  })  : _db = db,
        _opWriter = opWriter;

  final KuralviDatabase _db;
  final OpWriter _opWriter;

  Future<Result<String>> grantConsent({
    required String actorProfileId,
    required String groupId,
    required String memberId,
    required ConsentPurpose purpose,
    required ConsentMethod method,
    required String transcript,
    String? witnessProfileId,
  }) async {
    if (method == ConsentMethod.assisted &&
        (witnessProfileId == null || witnessProfileId.isEmpty)) {
      return const Err(
        DomainError(
          code: DomainErrorCode.validation,
          message: 'Assisted consent requires a witness_profile_id.',
        ),
      );
    }

    final transcriptHash = sha256Hex(utf8.encode(transcript));
    final id = await _opWriter.createConsent(
      actorProfileId: actorProfileId,
      groupId: groupId,
      memberId: memberId,
      purpose: purpose.wireName,
      granted: true,
      method: method.wireName,
      witnessProfileId: witnessProfileId,
      transcriptHash: transcriptHash,
    );
    return Ok(id);
  }

  Future<void> revokeConsent({
    required String actorProfileId,
    required String groupId,
    required String consentId,
  }) {
    return _opWriter.revokeConsent(
      actorProfileId: actorProfileId,
      groupId: groupId,
      consentId: consentId,
    );
  }

  Future<bool> hasActiveConsent({
    required String memberId,
    required ConsentPurpose purpose,
  }) async {
    final rows = await _db.getConsentsForMember(memberId, purpose.wireName);
    if (rows.isEmpty) return false;
    final latest = rows.first;
    return latest.granted && latest.revokedAt == null;
  }
}
