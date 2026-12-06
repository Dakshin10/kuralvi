import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/data/repositories/skill_inference.dart';
import 'package:kuralvi_mobile/features/leader/order_detail/allocation_math.dart';

void main() {
  const lines = <Allocation>[
    Allocation(memberId: 'a', assigned: 120, completed: 10),
    Allocation(memberId: 'b', assigned: 80),
  ];

  group('summarizeAllocation', () {
    test('exact when total equals quantity', () {
      final s = summarizeAllocation(lines, 200);
      expect(s.total, 200);
      expect(s.fit, AllocationFit.exact);
      expect(s.difference, 0);
      expect(s.memberCount, 2);
    });

    test('short reports unassigned units', () {
      final s = summarizeAllocation(lines, 220);
      expect(s.fit, AllocationFit.short);
      expect(s.difference, 20);
    });

    test('over reports excess units', () {
      final s = summarizeAllocation(lines, 190);
      expect(s.fit, AllocationFit.over);
      expect(s.difference, 10);
    });

    test('members with zero units are not counted', () {
      final s = summarizeAllocation(const [
        Allocation(memberId: 'a', assigned: 0),
        Allocation(memberId: 'b', assigned: 5),
      ], 5);
      expect(s.memberCount, 1);
    });
  });

  group('allocation edits are immutable', () {
    test('adjustUnits steps by 5 and never goes below completed or 0', () {
      final up = adjustUnits(lines, 'b', allocationStep);
      expect(up.firstWhere((l) => l.memberId == 'b').assigned, 85);
      expect(lines.last.assigned, 80, reason: 'input untouched');

      final down = adjustUnits(lines, 'a', -1000);
      expect(down.first.assigned, 10, reason: 'floor is completed units');
      final zero = adjustUnits(lines, 'b', -1000);
      expect(zero.last.assigned, 0);
    });

    test('setUnits replaces units, clamped to completed floor', () {
      final out = setUnits(lines, 'a', 3);
      expect(out.first.assigned, 10);
      expect(setUnits(lines, 'b', 42).last.assigned, 42);
    });

    test('addMember appends once with zero units', () {
      final out = addMember(lines, 'c');
      expect(out, hasLength(3));
      expect(out.last.memberId, 'c');
      expect(out.last.assigned, 0);
      expect(addMember(out, 'c'), hasLength(3));
    });

    test('sameAllocation compares by member and units', () {
      expect(sameAllocation(lines, List.of(lines)), isTrue);
      expect(sameAllocation(lines, adjustUnits(lines, 'b', 5)), isFalse);
    });
  });

  group('inferSkillForProduct', () {
    test('maps products to skills', () {
      expect(inferSkillForProduct('Jute Bags (Handicraft)'), 'stitching');
      expect(inferSkillForProduct('Palm-leaf Baskets'), 'weaving');
      expect(inferSkillForProduct('Gift boxes'), isNull);
      expect(inferSkillForProduct(null), isNull);
    });
  });
}
