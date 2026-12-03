import 'dart:convert';

import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/core/voice/nlu/grammar.dart';

/// Exact prompt contract from `docs/06` §2.2 aligned with `shared/schemas/nlu.json`.
const String kDoc06SlmPromptHeader = '''
SYSTEM: You extract fields for an SHG app. Output ONLY JSON matching the schema.
If a value is not spoken, use null. Never compute or guess numbers.
SCHEMA: {"intent": "create_order|report_progress|ask_earnings|ask_status|confirm|deny|edit|dispute|unknown",
         "product": str|null, "quantity": int|null, "deadline_days": int|null,
         "price_per_unit_rupees": int|null, "total_price_rupees": int|null,
         "member_name": str|null, "units": int|null, "work_date": "today|yesterday|YYYY-MM-DD"|null}''';

String buildDoc06SlmPrompt(String transcript) =>
    '$kDoc06SlmPromptHeader\nUSER: ${transcript.trim()}';

const Set<String> _requiredSchemaKeys = <String>{
  'intent',
  'product',
  'quantity',
  'deadline_days',
  'price_per_unit_rupees',
  'total_price_rupees',
  'member_name',
  'units',
  'work_date',
};

const Map<String, VoiceIntent> _intentWireMap = <String, VoiceIntent>{
  'create_order': VoiceIntent.createOrder,
  'report_progress': VoiceIntent.reportProgress,
  'ask_earnings': VoiceIntent.askEarnings,
  'ask_status': VoiceIntent.askStatus,
  'confirm': VoiceIntent.confirm,
  'deny': VoiceIntent.deny,
  'edit': VoiceIntent.edit,
  'dispute': VoiceIntent.dispute,
  'unknown': VoiceIntent.unknown,
};

final RegExp _isoDateRe = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
final RegExp _digitTokenRe = RegExp(r'\d+(?:,\d+)*');
final RegExp _jsonFenceRe = RegExp(r'^```(?:json)?\s*([\s\S]*?)\s*```$');
final RegExp _edgePunctRe = RegExp('^[,₹.!?;:"\'()]+|[,₹.!?;:"\'()]+\$');

final class NluExtractionPayload {
  const NluExtractionPayload({
    required this.intent,
    required this.product,
    required this.quantity,
    required this.deadlineDays,
    required this.pricePerUnitRupees,
    required this.totalPriceRupees,
    required this.memberName,
    required this.units,
    required this.workDate,
  });

  final VoiceIntent intent;
  final String? product;
  final int? quantity;
  final int? deadlineDays;
  final int? pricePerUnitRupees;
  final int? totalPriceRupees;
  final String? memberName;
  final int? units;
  final String? workDate;
}

final class NluSchemaValidationResult {
  const NluSchemaValidationResult.valid(this.payload)
    : isValid = true,
      error = null;

  const NluSchemaValidationResult.invalid(this.error)
    : isValid = false,
      payload = null;

  final bool isValid;
  final NluExtractionPayload? payload;
  final String? error;
}

/// Validates raw Gemma JSON output against `shared/schemas/nlu.json`.
abstract final class NluSchemaValidator {
  static NluSchemaValidationResult parseAndValidate(String rawOutput) {
    final trimmed = rawOutput.trim();
    if (trimmed.isEmpty) {
      return const NluSchemaValidationResult.invalid('Empty SLM output.');
    }

    var jsonText = trimmed;
    final fence = _jsonFenceRe.firstMatch(trimmed);
    if (fence != null) {
      jsonText = fence.group(1)!.trim();
    } else if (!trimmed.startsWith('{')) {
      final firstBrace = trimmed.indexOf('{');
      final lastBrace = trimmed.lastIndexOf('}');
      if (firstBrace >= 0 && lastBrace > firstBrace) {
        jsonText = trimmed.substring(firstBrace, lastBrace + 1);
      }
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(jsonText);
    } on FormatException catch (err) {
      return NluSchemaValidationResult.invalid(
        'Malformed JSON: ${err.message}',
      );
    }

    if (decoded is! Map<Object?, Object?>) {
      return const NluSchemaValidationResult.invalid(
        'Top-level JSON value must be an object.',
      );
    }

    final map = <String, Object?>{};
    for (final entry in decoded.entries) {
      if (entry.key is! String) {
        return const NluSchemaValidationResult.invalid(
          'JSON keys must be strings.',
        );
      }
      map[entry.key! as String] = entry.value;
    }

    for (final key in map.keys) {
      if (!_requiredSchemaKeys.contains(key)) {
        return NluSchemaValidationResult.invalid(
          'Unexpected property "$key" (additionalProperties: false).',
        );
      }
    }
    for (final req in _requiredSchemaKeys) {
      if (!map.containsKey(req)) {
        return NluSchemaValidationResult.invalid(
          'Missing required property "$req".',
        );
      }
    }

    final intentRaw = map['intent'];
    if (intentRaw is! String || !_intentWireMap.containsKey(intentRaw)) {
      return NluSchemaValidationResult.invalid('Invalid intent: $intentRaw');
    }
    final intent = _intentWireMap[intentRaw]!;

    final product = _asNullableString(map['product']);
    if (map['product'] != null && product == null) {
      return const NluSchemaValidationResult.invalid(
        'product must be string|null',
      );
    }

    final memberName = _asNullableString(map['member_name']);
    if (map['member_name'] != null && memberName == null) {
      return const NluSchemaValidationResult.invalid(
        'member_name must be string|null',
      );
    }

    final quantity = _asBoundedInt(map['quantity'], min: 1);
    if (map['quantity'] != null && quantity == null) {
      return const NluSchemaValidationResult.invalid(
        'quantity must be integer >= 1',
      );
    }

    final deadlineDays = _asBoundedInt(map['deadline_days'], min: 1);
    if (map['deadline_days'] != null && deadlineDays == null) {
      return const NluSchemaValidationResult.invalid(
        'deadline_days must be integer >= 1',
      );
    }

    final pricePerUnit = _asBoundedInt(map['price_per_unit_rupees'], min: 0);
    if (map['price_per_unit_rupees'] != null && pricePerUnit == null) {
      return const NluSchemaValidationResult.invalid(
        'price_per_unit_rupees must be integer >= 0',
      );
    }

    final totalPrice = _asBoundedInt(map['total_price_rupees'], min: 0);
    if (map['total_price_rupees'] != null && totalPrice == null) {
      return const NluSchemaValidationResult.invalid(
        'total_price_rupees must be integer >= 0',
      );
    }

    final units = _asBoundedInt(map['units'], min: 1);
    if (map['units'] != null && units == null) {
      return const NluSchemaValidationResult.invalid(
        'units must be integer >= 1',
      );
    }

    final workDateRaw = map['work_date'];
    String? workDate;
    if (workDateRaw != null) {
      if (workDateRaw is! String || !_isValidWorkDate(workDateRaw)) {
        return NluSchemaValidationResult.invalid(
          'work_date must be today, yesterday, or YYYY-MM-DD: $workDateRaw',
        );
      }
      workDate = workDateRaw;
    }

    return NluSchemaValidationResult.valid(
      NluExtractionPayload(
        intent: intent,
        product: product,
        quantity: quantity,
        deadlineDays: deadlineDays,
        pricePerUnitRupees: pricePerUnit,
        totalPriceRupees: totalPrice,
        memberName: memberName,
        units: units,
        workDate: workDate,
      ),
    );
  }

  static String? _asNullableString(Object? value) {
    if (value == null) return null;
    if (value is String) return value.trim();
    return null;
  }

  static int? _asBoundedInt(Object? value, {required int min}) {
    if (value is! int) return null;
    if (value < min) return null;
    return value;
  }

  static bool _isValidWorkDate(String value) {
    if (value == 'today' || value == 'yesterday') return true;
    final m = _isoDateRe.firstMatch(value);
    if (m == null) return false;
    final year = int.tryParse(m.group(1)!);
    final month = int.tryParse(m.group(2)!);
    final day = int.tryParse(m.group(3)!);
    if (year == null || month == null || day == null) return false;
    if (month < 1 || month > 12 || day < 1 || day > 31) return false;
    final dt = DateTime.utc(year, month, day);
    return dt.year == year && dt.month == month && dt.day == day;
  }
}

/// Extracts every number spoken in [transcript] (digits, Tamil words,
/// compounds, colloquial Tamil, and English number words).
Set<int> extractGroundedNumbers(String transcript) {
  final found = <int>{};
  for (final match in _digitTokenRe.allMatches(transcript)) {
    final parsed = int.tryParse(match.group(0)!.replaceAll(',', ''));
    if (parsed != null) found.add(parsed);
  }

  final rawTokens = transcript
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .map((t) => t.replaceAll(_edgePunctRe, '').trim())
      .where((t) => t.isNotEmpty)
      .toList(growable: false);

  bool isWordNumberToken(String token) {
    if (int.tryParse(token) != null) return true;
    return parseTamilNumber(token) != null;
  }

  var i = 0;
  while (i < rawTokens.length) {
    if (isWordNumberToken(rawTokens[i])) {
      var end = i;
      while (end + 1 < rawTokens.length &&
          isWordNumberToken(rawTokens[end + 1])) {
        end += 1;
      }
      final spanText = rawTokens.sublist(i, end + 1).join(' ');
      final spanValue = parseTamilNumber(spanText);
      if (spanValue != null) {
        found.add(spanValue);
      }
      i = end + 1;
    } else {
      i += 1;
    }
  }
  return found;
}

final class NluGuardOutcome {
  const NluGuardOutcome({
    required this.result,
    required this.droppedSlots,
  });

  final NluResult result;
  final List<String> droppedSlots;
}

/// Cross-checks extracted numeric slots against numbers spoken in transcript
/// (`docs/06` §2.2 guard, `T-NLU-3`). Drops hallucinated slots and asks cleanly.
abstract final class NluHallucinationGuard {
  static NluGuardOutcome apply({
    required NluExtractionPayload payload,
    required String transcript,
    double completeConfidence = 0.88,
  }) {
    final slots = <String, Object?>{
      if (payload.product != null && payload.product!.isNotEmpty)
        'product': payload.product,
      if (payload.quantity != null) 'quantity': payload.quantity,
      if (payload.deadlineDays != null) 'deadline_days': payload.deadlineDays,
      if (payload.pricePerUnitRupees != null)
        'price_per_unit_rupees': payload.pricePerUnitRupees,
      if (payload.totalPriceRupees != null)
        'total_price_rupees': payload.totalPriceRupees,
      if (payload.memberName != null && payload.memberName!.isNotEmpty)
        'member_name': payload.memberName,
      if (payload.units != null) 'units': payload.units,
      if (payload.workDate != null) 'work_date': payload.workDate,
    };

    return applyToSlots(
      intent: payload.intent,
      slots: slots,
      transcript: transcript,
      baseConfidence: completeConfidence,
    );
  }

  static NluGuardOutcome applyToSlots({
    required VoiceIntent intent,
    required Map<String, Object?> slots,
    required String transcript,
    required double baseConfidence,
  }) {
    final grounded = extractGroundedNumbers(transcript);
    final kept = Map<String, Object?>.of(slots);
    final dropped = <String>[];

    const numericKeys = <String>[
      'quantity',
      'deadline_days',
      'price_per_unit_rupees',
      'total_price_rupees',
      'units',
      'old_value',
      'value',
      'new_value',
      'claimed_units',
    ];

    for (final key in numericKeys) {
      final val = kept[key];
      if (val is int && !grounded.contains(val)) {
        kept.remove(key);
        dropped.add(key);
      }
    }

    final missing = _computeMissingSlots(intent: intent, slots: kept);
    for (final d in dropped) {
      final normalized =
          (d == 'price_per_unit_rupees' || d == 'total_price_rupees')
              ? 'price'
              : d;
      if (!missing.contains(normalized) &&
          (intent == VoiceIntent.createOrder ||
              intent == VoiceIntent.reportProgress)) {
        missing.add(normalized);
      }
    }

    String? clarificationSlot;
    String? questionTa;
    String? questionEn;
    if (missing.isNotEmpty) {
      clarificationSlot = missing.first;
      final q = _clarificationPromptFor(clarificationSlot);
      questionTa = q.ta;
      questionEn = q.en;
    } else if (dropped.isNotEmpty && intent != VoiceIntent.unknown) {
      clarificationSlot = dropped.first;
      final q = _clarificationPromptFor(clarificationSlot);
      questionTa = q.ta;
      questionEn = q.en;
    }

    final isComplete = missing.isEmpty && dropped.isEmpty;
    final confidence =
        isComplete
            ? baseConfidence
            : baseConfidence.clamp(0.0, 0.72);

    return NluGuardOutcome(
      droppedSlots: List<String>.unmodifiable(dropped),
      result: NluResult(
        intent: intent,
        confidence: confidence,
        slots: Map<String, Object?>.unmodifiable(kept),
        missingSlots: List<String>.unmodifiable(missing),
        clarificationSlot: clarificationSlot,
        clarificationQuestionTa: questionTa,
        clarificationQuestionEn: questionEn,
      ),
    );
  }

  static NluResult guardCandidate(NluResult candidate, String transcript) {
    final guarded = applyToSlots(
      intent: candidate.intent,
      slots: candidate.slots,
      transcript: transcript,
      baseConfidence: candidate.confidence,
    );
    if (guarded.droppedSlots.isNotEmpty) {
      return guarded.result;
    }
    return candidate;
  }

  static List<String> _computeMissingSlots({
    required VoiceIntent intent,
    required Map<String, Object?> slots,
  }) {
    final missing = <String>[];
    if (intent == VoiceIntent.createOrder) {
      if (slots['quantity'] == null) missing.add('quantity');
      if (slots['deadline_days'] == null) missing.add('deadline_days');
      if (slots['price_per_unit_rupees'] == null &&
          slots['total_price_rupees'] == null) {
        missing.add('price');
      }
    } else if (intent == VoiceIntent.reportProgress) {
      if (slots['units'] == null) missing.add('units');
    }
    return missing;
  }

  static ({String ta, String en}) _clarificationPromptFor(String slot) {
    switch (slot) {
      case 'quantity':
        return (
          ta: 'எத்தனை பைகள் ஆர்டர்?',
          en: 'How many units is the order for?',
        );
      case 'deadline_days':
        return (
          ta: 'எத்தனை நாளில் முடிக்க வேண்டும்?',
          en: 'In how many days does it need to be finished?',
        );
      case 'price':
      case 'price_per_unit_rupees':
      case 'total_price_rupees':
        return (
          ta: 'ஒரு பைக்கு எவ்வளவு ரூபாய்?',
          en: 'What is the price or rate in rupees?',
        );
      case 'units':
        return (
          ta: 'இன்று எத்தனை பைகள் முடித்தீர்கள்?',
          en: 'How many units did you finish?',
        );
      default:
        return (
          ta: 'தயவுசெய்து விவரத்தை மீண்டும் சொல்லுங்கள்.',
          en: 'Please clarify that value.',
        );
    }
  }
}

final class Adr05SlmGateDecision {
  const Adr05SlmGateDecision({
    required this.rulesOnlySlotEm,
    required this.rulesPlusSlmSlotEm,
    required this.deltaSlotEm,
    required this.shouldKeepSlm,
  });

  final double rulesOnlySlotEm;
  final double rulesPlusSlmSlotEm;
  final double deltaSlotEm;
  final bool shouldKeepSlm;
}

/// Applies ADR-05 rule (`docs/19`): drop SLM if it adds < 5% (0.05) slot EM.
Adr05SlmGateDecision evaluateAdr05SlmGate({
  required double rulesOnlySlotEm,
  required double rulesPlusSlmSlotEm,
}) {
  final delta = rulesPlusSlmSlotEm - rulesOnlySlotEm;
  return Adr05SlmGateDecision(
    rulesOnlySlotEm: rulesOnlySlotEm,
    rulesPlusSlmSlotEm: rulesPlusSlmSlotEm,
    deltaSlotEm: delta,
    shouldKeepSlm: delta >= 0.05 - 1e-9,
  );
}
