import 'package:flutter/foundation.dart';

enum ActivityKind { payment, progress, orderCreated, allocation, alert }

@immutable
final class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.occurredAt,
    required this.kind,
    this.orderId,
    this.memberId,
  });

  factory ActivityItem.fromJson(Map<String, Object?> json) => ActivityItem(
    id: json['id']! as String,
    title: json['title']! as String,
    subtitle: json['subtitle']! as String,
    occurredAt: DateTime.parse(json['occurredAt']! as String),
    kind: ActivityKind.values.byName(json['kind']! as String),
    orderId: json['orderId'] as String?,
    memberId: json['memberId'] as String?,
  );

  final String id;
  final String title;
  final String subtitle;
  final DateTime occurredAt;
  final ActivityKind kind;
  final String? orderId;
  final String? memberId;

  ActivityItem copyWith({
    String? id,
    String? title,
    String? subtitle,
    DateTime? occurredAt,
    ActivityKind? kind,
    String? orderId,
    String? memberId,
  }) {
    return ActivityItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      occurredAt: occurredAt ?? this.occurredAt,
      kind: kind ?? this.kind,
      orderId: orderId ?? this.orderId,
      memberId: memberId ?? this.memberId,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'occurredAt': occurredAt.toIso8601String(),
    'kind': kind.name,
    'orderId': orderId,
    'memberId': memberId,
  };
}
