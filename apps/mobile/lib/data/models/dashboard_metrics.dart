import 'package:flutter/foundation.dart';

@immutable
final class ShgDashboardMetrics {
  const ShgDashboardMetrics({
    required this.activeOrderCount,
    required this.memberCount,
    required this.pendingPayoutsTotal,
    required this.thisMonthRevenue,
  });

  final int activeOrderCount;
  final int memberCount;
  final int pendingPayoutsTotal;
  final int thisMonthRevenue;
}
