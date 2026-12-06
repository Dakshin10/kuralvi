import 'package:flutter/foundation.dart';

@immutable
final class OrderDelayAlert {
  const OrderDelayAlert({
    required this.orderId,
    required this.memberId,
    required this.memberName,
    required this.assigned,
    required this.completed,
    required this.expectedUnits,
    required this.behindUnits,
    required this.suggestedTransferUnits,
    required this.suggestionText,
    this.suggestedTargetMemberId,
    this.suggestedTargetMemberName,
  });

  final String orderId;
  final String memberId;
  final String memberName;
  final int assigned;
  final int completed;
  final double expectedUnits;
  final int behindUnits;
  final String? suggestedTargetMemberId;
  final String? suggestedTargetMemberName;
  final int suggestedTransferUnits;
  final String suggestionText;
}
