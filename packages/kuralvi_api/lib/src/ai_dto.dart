final class AiExtractResultDto {
  const AiExtractResultDto({
    required this.intent,
    required this.confidence,
    required this.slots,
    required this.missing,
    required this.provider,
    required this.latencyMs,
  });

  factory AiExtractResultDto.fromJson(Map<String, dynamic> json) =>
      AiExtractResultDto(
        intent: json['intent'] as String,
        confidence: (json['confidence'] as num).toDouble(),
        slots: (json['slots'] as Map<String, dynamic>? ?? const {})
            .map<String, Object?>(MapEntry.new),
        missing: (json['missing'] as List<dynamic>? ?? const <dynamic>[])
            .cast<String>(),
        provider: json['provider'] as String,
        latencyMs: (json['latency_ms'] as num).toInt(),
      );

  final String intent;
  final double confidence;
  final Map<String, Object?> slots;
  final List<String> missing;
  final String provider;
  final int latencyMs;
}

final class AiExplainResultDto {
  const AiExplainResultDto({
    required this.text,
    required this.aiExplanation,
    required this.fallback,
    required this.provider,
    required this.latencyMs,
  });

  factory AiExplainResultDto.fromJson(Map<String, dynamic> json) =>
      AiExplainResultDto(
        text: json['text'] as String,
        aiExplanation: json['ai_explanation'] as bool,
        fallback: json['fallback'] as bool,
        provider: json['provider'] as String,
        latencyMs: (json['latency_ms'] as num).toInt(),
      );

  final String text;
  final bool aiExplanation;
  final bool fallback;
  final String provider;
  final int latencyMs;
}

final class SpeechSttResultDto {
  const SpeechSttResultDto({
    required this.transcript,
    required this.confidence,
    required this.provider,
    required this.latencyMs,
  });

  factory SpeechSttResultDto.fromJson(Map<String, dynamic> json) =>
      SpeechSttResultDto(
        transcript: json['transcript'] as String,
        confidence: (json['confidence'] as num).toDouble(),
        provider: json['provider'] as String,
        latencyMs: (json['latency_ms'] as num).toInt(),
      );

  final String transcript;
  final double confidence;
  final String provider;
  final int latencyMs;
}

final class AiChatResultDto {
  const AiChatResultDto({
    required this.answerTa,
    required this.answerEn,
    required this.citations,
    required this.suggestPlan,
    required this.proposalId,
    required this.provider,
    required this.latencyMs,
  });

  factory AiChatResultDto.fromJson(Map<String, dynamic> json) =>
      AiChatResultDto(
        answerTa: json['answer_ta'] as String,
        answerEn: json['answer_en'] as String,
        citations: (json['citations'] as List<dynamic>? ?? const <dynamic>[])
            .cast<String>(),
        suggestPlan: json['suggest_plan'] as Map<String, dynamic>?,
        proposalId: json['proposal_id'] as String?,
        provider: json['provider'] as String,
        latencyMs: (json['latency_ms'] as num).toInt(),
      );

  final String answerTa;
  final String answerEn;
  final List<String> citations;
  final Map<String, dynamic>? suggestPlan;
  final String? proposalId;
  final String provider;
  final int latencyMs;
}

final class AiAnnouncementDraftDto {
  const AiAnnouncementDraftDto({
    required this.textTa,
    required this.textEn,
    required this.provider,
    required this.latencyMs,
  });

  factory AiAnnouncementDraftDto.fromJson(Map<String, dynamic> json) =>
      AiAnnouncementDraftDto(
        textTa: json['text_ta'] as String,
        textEn: json['text_en'] as String,
        provider: json['provider'] as String,
        latencyMs: (json['latency_ms'] as num).toInt(),
      );

  final String textTa;
  final String textEn;
  final String provider;
  final int latencyMs;
}
