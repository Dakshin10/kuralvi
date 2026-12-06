import 'package:flutter/foundation.dart';

@immutable
final class ProgressReport {
  const ProgressReport({
    required this.id,
    required this.orderId,
    required this.memberId,
    required this.units,
    required this.transcript,
    required this.reportedAt,
  });

  factory ProgressReport.fromJson(Map<String, Object?> json) => ProgressReport(
    id: json['id']! as String,
    orderId: json['orderId']! as String,
    memberId: json['memberId']! as String,
    units: (json['units']! as num).toInt(),
    transcript: json['transcript']! as String,
    reportedAt: DateTime.parse(json['reportedAt']! as String),
  );

  final String id;
  final String orderId;
  final String memberId;
  final int units;
  final String transcript;
  final DateTime reportedAt;

  ProgressReport copyWith({
    String? id,
    String? orderId,
    String? memberId,
    int? units,
    String? transcript,
    DateTime? reportedAt,
  }) {
    return ProgressReport(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      memberId: memberId ?? this.memberId,
      units: units ?? this.units,
      transcript: transcript ?? this.transcript,
      reportedAt: reportedAt ?? this.reportedAt,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'orderId': orderId,
    'memberId': memberId,
    'units': units,
    'transcript': transcript,
    'reportedAt': reportedAt.toIso8601String(),
  };
}
