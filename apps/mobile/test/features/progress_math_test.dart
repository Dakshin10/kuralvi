import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/features/leader/order_detail/progress_math.dart';

Order _order({int completed = 205, int days = 20}) {
  final created = DateTime.utc(2026, 11, 26, 10);
  return Order(
    id: 'ORD-0108',
    product: 'Jute Bags (Handicraft)',
    productTa: 'சணல் பை',
    quantity: 500,
    unit: 'bags',
    ratePerUnit: 70,
    buyerName: 'Green Earth Exports',
    buyerPricePerUnit: 150,
    createdAt: created,
    deadline: created.add(Duration(days: days)),
    status: KuralviOrderStatus.active,
    allocations: [
      Allocation(memberId: 'a', assigned: 500, completed: completed),
    ],
  );
}

void main() {
  final now = DateTime.utc(2026, 12, 6, 10);

  group('computePace', () {
    test('seed order is on day 10 of 20, expected 250, behind pace', () {
      final pace = computePace(_order(), now);
      expect(pace.dayNumber, 10);
      expect(pace.totalDays, 20);
      expect(pace.expectedUnits, 250);
      expect(pace.completed, 205);
      expect(pace.percent, 41);
      expect(pace.isBehindPace, isTrue);
    });

    test('at or above expected is not behind', () {
      expect(computePace(_order(completed: 250), now).isBehindPace, isFalse);
      expect(computePace(_order(completed: 400), now).isBehindPace, isFalse);
    });

    test('day number is clamped to the order length', () {
      final late = computePace(_order(), now.add(const Duration(days: 40)));
      expect(late.dayNumber, 20);
      expect(late.expectedUnits, 500);
      final early = computePace(
        _order(),
        now.subtract(const Duration(days: 30)),
      );
      expect(early.dayNumber, 0);
      expect(early.expectedUnits, 0);
    });

    test('percent is 0 for an empty order and caps at 100', () {
      expect(computePace(_order(completed: 0), now).percent, 0);
      expect(computePace(_order(completed: 900), now).percent, 100);
    });
  });

  group('sortByPercentDesc', () {
    test('orders by percent, then completed units, without mutating', () {
      const lines = [
        Allocation(memberId: 'selvi', assigned: 80, completed: 20),
        Allocation(memberId: 'kalyani', assigned: 100, completed: 50),
        Allocation(memberId: 'meena', assigned: 120, completed: 60),
        Allocation(memberId: 'revathi', assigned: 100, completed: 35),
        Allocation(memberId: 'lakshmi', assigned: 100, completed: 40),
      ];
      final sorted = sortByPercentDesc(lines);
      expect(sorted.map((l) => l.memberId).toList(), [
        'meena',
        'kalyani',
        'lakshmi',
        'revathi',
        'selvi',
      ]);
      expect(lines.first.memberId, 'selvi');
    });
  });

  group('formatRupees', () {
    test('uses Indian digit grouping', () {
      expect(formatRupees(70), '₹70');
      expect(formatRupees(35000), '₹35,000');
      expect(formatRupees(75000), '₹75,000');
      expect(formatRupees(1234567), '₹12,34,567');
      expect(formatRupees(-40000), '-₹40,000');
    });
  });
}
