import 'package:kuralvi_mobile/data/models/models.dart';

/// Units added or removed by one tap on the − / + stepper.
const int allocationStep = 5;

enum AllocationFit { exact, short, over }

/// Totals for a working allocation against the order quantity.
final class AllocationSummary {
  const AllocationSummary({
    required this.total,
    required this.quantity,
    required this.memberCount,
  });

  final int total;
  final int quantity;

  /// Members with at least one unit assigned.
  final int memberCount;

  AllocationFit get fit => total == quantity
      ? AllocationFit.exact
      : (total < quantity ? AllocationFit.short : AllocationFit.over);

  /// Unassigned units when short, excess units when over, else 0.
  int get difference => (quantity - total).abs();

  double get fraction => quantity <= 0 ? 0 : (total / quantity).clamp(0.0, 1.0);
}

AllocationSummary summarizeAllocation(List<Allocation> lines, int quantity) {
  var total = 0;
  var members = 0;
  for (final line in lines) {
    total += line.assigned;
    if (line.assigned > 0) members += 1;
  }
  return AllocationSummary(
    total: total,
    quantity: quantity,
    memberCount: members,
  );
}

List<Allocation> _replace(
  List<Allocation> lines,
  String memberId,
  int Function(Allocation) nextUnits,
) {
  return List<Allocation>.unmodifiable([
    for (final line in lines)
      if (line.memberId == memberId)
        line.copyWith(assigned: nextUnits(line).clamp(line.completed, 1 << 30))
      else
        line,
  ]);
}

/// Returns a copy with [delta] units added to [memberId]. Units never drop
/// below what the member already completed.
List<Allocation> adjustUnits(
  List<Allocation> lines,
  String memberId,
  int delta,
) => _replace(lines, memberId, (l) => l.assigned + delta);

/// Returns a copy with [memberId] set to [units] (floored at completed).
List<Allocation> setUnits(List<Allocation> lines, String memberId, int units) =>
    _replace(lines, memberId, (_) => units);

/// Returns a copy with [memberId] appended at zero units (no-op if present).
List<Allocation> addMember(List<Allocation> lines, String memberId) {
  if (lines.any((l) => l.memberId == memberId)) return lines;
  return List<Allocation>.unmodifiable([
    ...lines,
    Allocation(memberId: memberId, assigned: 0),
  ]);
}

bool sameAllocation(List<Allocation> a, List<Allocation> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i].memberId != b[i].memberId || a[i].assigned != b[i].assigned) {
      return false;
    }
  }
  return true;
}
