import 'package:kuralvi_mobile/data/models/models.dart';

abstract interface class KuralviRepository {
  Future<Shg> getShg();

  Future<List<Member>> getMembers();

  Future<List<Order>> getOrders({KuralviOrderStatus? status});

  Future<Order?> getOrder(String id);

  Future<Order> createOrder(Order order);

  Future<Order> saveAllocation(String orderId, List<Allocation> allocations);

  Future<ProgressReport> addProgress(
    String orderId,
    String memberId,
    int units,
    String transcript,
  );

  Future<List<Payment>> getPayments({String? orderId, String? memberId});

  Future<Payment> markPaid(String paymentId);

  Future<List<Payment>> payAllDue(String orderId);

  Future<List<Message>> getMessages(String memberId);

  Future<List<ActivityItem>> getActivity();

  Future<List<OrderDelayAlert>> delayAlerts(String orderId);

  Future<List<Allocation>> suggestAllocation(
    int qty,
    int days, {
    String? skill,
    String? product,
  });

  Future<int> getPendingPayoutsTotal();

  Future<int> getThisMonthRevenue();

  Future<int> getMemberLifetimeEarnings(String memberId);

  Future<({
    int totalPayout,
    int paid,
    int dueNow,
    int remainingOnCompletion,
  })>
  getOrderPayoutSummary(String orderId);

  Future<ShgDashboardMetrics> getDashboardMetrics();

  Future<void> resetDemoData();
}
