import 'package:kuralvi_mobile/data/models/models.dart';

abstract interface class KuralviRepository {
  Future<Shg> getShg();

  Future<List<Member>> getMembers();

  Future<List<Order>> getOrders({KuralviOrderStatus? status});

  Future<Order?> getOrder(String id);

  Future<Order> createOrder(Order order);

  Future<Order> saveAllocation(String orderId, List<Allocation> allocations);

  /// Sends each assigned member a direct message with their share. Returns the
  /// number of members messaged (0 when the order is unknown or unassigned).
  Future<int> notifyAssignedMembers(String orderId);

  /// Removes an order that has no completed work. Returns false otherwise.
  Future<bool> cancelOrder(String orderId);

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

  Future<List<ProgressReport>> getProgressReports({
    String? orderId,
    String? memberId,
  });

  /// Moves [units] of assigned work from one member to another and notifies
  /// both. Throws [ArgumentError] when the move is not allowed.
  Future<Order> applyReassignment({
    required String orderId,
    required String fromMemberId,
    required String toMemberId,
    required int units,
  });

  /// Sends a gentle reminder message about remaining work.
  Future<Message> sendReminder({
    required String orderId,
    required String memberId,
  });

  /// Closes an order once all units are done. Returns whether it is completed.
  Future<bool> completeOrder(String orderId);

  /// Replaces an existing order (matched by id).
  Future<Order> updateOrder(Order order);

  Future<List<Allocation>> suggestAllocation(
    int qty,
    int days, {
    String? skill,
    String? product,
  });

  Future<int> getPendingPayoutsTotal();

  Future<int> getThisMonthRevenue();

  Future<int> getMemberLifetimeEarnings(String memberId);

  Future<({int totalPayout, int paid, int dueNow, int remainingOnCompletion})>
  getOrderPayoutSummary(String orderId);

  Future<ShgDashboardMetrics> getDashboardMetrics();

  Future<Member> addMember(Member member);

  Future<Message> sendDirectMessage({
    required String memberId,
    required String body,
  });

  Future<void> markMessageRead(String messageId);

  Future<Message> sendMemberReply({
    required String memberId,
    required String senderName,
    required String body,
  });

  Future<void> resetDemoData();
}
