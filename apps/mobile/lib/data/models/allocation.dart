import 'package:flutter/foundation.dart';

@immutable
final class Allocation {
  const Allocation({
    required this.memberId,
    required this.assigned,
    this.completed = 0,
  });

  factory Allocation.fromJson(Map<String, Object?> json) => Allocation(
    memberId: json['memberId']! as String,
    assigned: (json['assigned']! as num).toInt(),
    completed: (json['completed'] as num?)?.toInt() ?? 0,
  );

  final String memberId;
  final int assigned;
  final int completed;

  int get remaining => (assigned - completed).clamp(0, assigned);

  double get completionFraction => assigned > 0 ? completed / assigned : 0.0;

  int get completionPercent =>
      assigned > 0 ? ((completed * 100) / assigned).round().clamp(0, 100) : 0;

  Allocation copyWith({String? memberId, int? assigned, int? completed}) {
    return Allocation(
      memberId: memberId ?? this.memberId,
      assigned: assigned ?? this.assigned,
      completed: completed ?? this.completed,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'memberId': memberId,
    'assigned': assigned,
    'completed': completed,
  };
}
