import 'package:kuralvi_mobile/data/models/models.dart';

/// Shared order display rules, used by Home and Orders so the same order
/// always looks the same on both screens.

/// An order is "behind" when it has at least one delay alert. The progress
/// bar is turmeric when behind, forest otherwise.
bool orderIsBehind(List<OrderDelayAlert> alerts) => alerts.isNotEmpty;

/// Whole days between [now] and [deadline], never negative.
int daysLeft(DateTime deadline, DateTime now) {
  final days = deadline.difference(now).inDays;
  return days < 0 ? 0 : days;
}

/// "9 days left", "1 day left", "Due today". Never "9d".
String daysLeftText(int days, {required bool isTa}) {
  if (isTa) {
    return days == 0 ? 'இன்று கடைசி நாள்' : '$days நாள் மீதம்';
  }
  if (days == 0) return 'Due today';
  return days == 1 ? '1 day left' : '$days days left';
}

/// Indian digit grouping with a single rupee sign: ₹1,23,456.
String formatInr(int amount) {
  final sign = amount < 0 ? '-' : '';
  final s = amount.abs().toString();
  if (s.length <= 3) return '$sign₹$s';
  final tail = s.substring(s.length - 3);
  var head = s.substring(0, s.length - 3);
  final groups = <String>[];
  while (head.length > 2) {
    groups.insert(0, head.substring(head.length - 2));
    head = head.substring(0, head.length - 2);
  }
  if (head.isNotEmpty) groups.insert(0, head);
  return '$sign₹${groups.join(',')},$tail';
}

/// "Selvi P." from "Selvi Perumal": first name + initial with a full stop.
String shortMemberName(String fullName) {
  final parts = fullName.trim().split(RegExp(r'\s+'));
  if (parts.length < 2) return fullName.trim();
  final last = parts[1];
  return last.endsWith('.') ? '${parts[0]} $last' : '${parts[0]} $last.';
}

/// Product name without the parenthesised note: "Jute Bags (Small)" ->
/// "Jute Bags".
String shortProductName(String product) {
  final paren = product.indexOf('(');
  if (paren <= 0) return product.trim();
  return product.substring(0, paren).trim();
}
