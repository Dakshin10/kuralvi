import 'package:kuralvi_mobile/data/models/models.dart';

/// Where an order stands against a straight-line schedule.
final class OrderPace {
  const OrderPace({
    required this.dayNumber,
    required this.totalDays,
    required this.expectedUnits,
    required this.completed,
    required this.quantity,
  });

  /// Whole days elapsed since the order was created, within 0..[totalDays].
  final int dayNumber;
  final int totalDays;

  /// Units that should be done today if work were spread evenly.
  final int expectedUnits;
  final int completed;
  final int quantity;

  int get percent =>
      quantity <= 0 ? 0 : ((completed * 100) / quantity).round().clamp(0, 100);

  bool get isBehindPace => completed < expectedUnits;
}

OrderPace computePace(Order order, DateTime now) {
  final totalDays = order.deadline.difference(order.createdAt).inDays;
  final elapsed = totalDays <= 0
      ? 0
      : now.difference(order.createdAt).inDays.clamp(0, totalDays);
  final expected = totalDays <= 0
      ? 0
      : ((order.quantity * elapsed) / totalDays).round();
  return OrderPace(
    dayNumber: elapsed,
    totalDays: totalDays < 0 ? 0 : totalDays,
    expectedUnits: expected,
    completed: order.totalCompleted,
    quantity: order.quantity,
  );
}

/// Returns a copy ordered by completion percent (high first), then by units
/// completed (high first).
List<Allocation> sortByPercentDesc(List<Allocation> lines) {
  final sorted = List<Allocation>.of(lines)
    ..sort((a, b) {
      final byPercent = b.completionFraction.compareTo(a.completionFraction);
      return byPercent != 0 ? byPercent : b.completed.compareTo(a.completed);
    });
  return List<Allocation>.unmodifiable(sorted);
}

/// Formats whole rupees with Indian digit grouping, e.g. `₹12,34,567`.
String formatRupees(int rupees) {
  final digits = rupees.abs().toString();
  final String grouped;
  if (digits.length <= 3) {
    grouped = digits;
  } else {
    var rest = digits.substring(0, digits.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    grouped = '${parts.join(',')},${digits.substring(digits.length - 3)}';
  }
  return '${rupees < 0 ? '-' : ''}₹$grouped';
}
