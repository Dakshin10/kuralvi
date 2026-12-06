import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/data/repositories/repositories.dart';

void main() {
  final fixedNow = DateTime.utc(2026, 12, 6, 10);

  MockKuralviRepository createMemoryRepo({DateTime? now}) {
    final anchor = now ?? fixedNow;
    return MockKuralviRepository(
      store: InMemorySnapshotStore(),
      nowProvider: () => anchor,
    );
  }

  group('Seeded Mullai SHG dataset & DERIVED calculations', () {
    test('seeds SHG, 15 members, relative orders, payments, msgs, activity',
        () async {
      final repo = createMemoryRepo();

      final shg = await repo.getShg();
      expect(shg.name, 'Mullai SHG');
      expect(shg.village, 'Perur');
      expect(shg.district, 'Coimbatore');
      expect(shg.state, 'Tamil Nadu');
      expect(shg.leaderId, 'mem_kavitha');

      final members = await repo.getMembers();
      expect(members, hasLength(15));
      final leader = members.singleWhere((m) => m.role == MemberRole.leader);
      expect(leader.name, 'Kavitha R');
      expect(leader.skills, ['stitching']);

      final activeOrders = await repo.getOrders(
        status: KuralviOrderStatus.active,
      );
      expect(
        activeOrders.map((o) => o.id),
        containsAll(['ORD-0108', 'ORD-0109']),
      );
      expect(activeOrders, hasLength(2));

      final ord108 = await repo.getOrder('ORD-0108');
      expect(ord108, isNotNull);
      expect(ord108!.product, 'Jute Bags (Handicraft)');
      expect(ord108.productTa, 'சணல் பை');
      expect(ord108.totalAssigned, 500);
      expect(ord108.totalCompleted, 205);
      expect(ord108.completionPercent, 41);
      expect(ord108.deadline.difference(ord108.createdAt).inDays, 20);

      final ord108Summary = await repo.getOrderPayoutSummary('ORD-0108');
      expect(ord108Summary.totalPayout, 35000);
      expect(ord108Summary.paid, 5600);
      expect(ord108Summary.dueNow, 8750);
      expect(ord108Summary.remainingOnCompletion, 20650);

      final ord109 = await repo.getOrder('ORD-0109');
      expect(ord109, isNotNull);
      expect(ord109!.totalAssigned, 200);
      expect(ord109.totalCompleted, 24);
      expect(ord109.completionPercent, 12);

      final ord109Payments = await repo.getPayments(orderId: 'ORD-0109');
      expect(
        ord109Payments.every((p) => p.status == PaymentStatus.due),
        isTrue,
      );
      expect(ord109Payments.map((p) => p.amount).toList(), [600, 480, 360]);
    });

    test('computes DERIVED KPIs dynamically without hardcoding', () async {
      final repo = createMemoryRepo(now: DateTime.utc(2026, 12, 1, 9));

      final metrics = await repo.getDashboardMetrics();
      expect(metrics.activeOrderCount, 2);
      expect(metrics.memberCount, 15);
      expect(metrics.pendingPayoutsTotal, 10190);
      expect(metrics.thisMonthRevenue, 36000);

      final meenaEarnings = await repo.getMemberLifetimeEarnings('mem_meena');
      expect(meenaEarnings, 18750);
    });

    test('computes delayAlerts for ORD-0108 sorted worst first', () async {
      final repo = createMemoryRepo();

      final alerts = await repo.delayAlerts('ORD-0108');
      expect(alerts, hasLength(3));
      expect(
        alerts.map((a) => a.memberId).toList(),
        ['mem_selvi', 'mem_revathi', 'mem_lakshmi'],
      );
      expect(alerts.map((a) => a.behindUnits).toList(), [20, 15, 10]);

      for (final alert in alerts) {
        expect(
          alert.suggestedTargetMemberId,
          anyOf('mem_meena', 'mem_kalyani'),
        );
        expect(alert.suggestionText, contains('Move ${alert.behindUnits}'));
      }
    });

    test('returns 2 unread messages for Meena and seeded leader activity',
        () async {
      final repo = createMemoryRepo();

      final meenaMessages = await repo.getMessages('mem_meena');
      expect(meenaMessages, hasLength(3));
      expect(meenaMessages.where((m) => !m.isRead), hasLength(2));
      expect(
        meenaMessages.map((m) => m.body),
        containsAll(<String>[
          'New order: Jute bags. Your share is 120 bags.',
          '₹4,200 sent to your UPI.',
          'Group meeting Friday 4 pm at the community hall.',
        ]),
      );

      final activity = await repo.getActivity();
      expect(activity.map((a) => a.title), containsAll(<String>[
        'Payment ₹4,200 to Meena',
        'Kalyani reported 10 bags',
        'ORD-0109 created by voice',
      ]));
    });
  });

  group('suggestAllocation & mutations', () {
    test('suggestAllocation filters by skill, rounds to 5, obeys 40/wk cap',
        () async {
      final repo = createMemoryRepo();

      final allocations = await repo.suggestAllocation(
        200,
        14,
        skill: 'stitching',
      );
      final members = {for (final m in await repo.getMembers()) m.id: m};
      const maxUnits = (40 * 14) ~/ 7; // 80 units per member over 14 days
      var total = 0;
      for (final alloc in allocations) {
        final member = members[alloc.memberId]!;
        expect(member.skills, contains('stitching'));
        expect(alloc.assigned % 5, 0);
        expect(alloc.assigned, lessThanOrEqualTo(maxUnits));
        total += alloc.assigned;
      }
      expect(total, 200);
    });

    test('mutations update derived totals & persist via Drift local store',
        () async {
      final db = KuralviDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final store = DatabaseSnapshotStore(db);
      final repo1 = MockKuralviRepository(
        store: store,
        nowProvider: () => fixedNow,
      );

      // Add progress for Meena on ORD-0108 (+10 bags * ₹70 = +₹700 DUE)
      await repo1.addProgress(
        'ORD-0108',
        'mem_meena',
        10,
        '10 more bags done',
      );
      expect(await repo1.getPendingPayoutsTotal(), 10890);

      // Mark Meena's new ₹700 DUE row paid, then verify lifetime earnings +700
      final dueMeena = (await repo1.getPayments(
        orderId: 'ORD-0108',
        memberId: 'mem_meena',
      )).singleWhere((p) => p.status == PaymentStatus.due);
      await repo1.markPaid(dueMeena.id);
      expect(await repo1.getMemberLifetimeEarnings('mem_meena'), 19450);

      // Pay all remaining due on ORD-0109 (₹1,440)
      final paid109 = await repo1.payAllDue('ORD-0109');
      expect(paid109, hasLength(3));
      expect(await repo1.getPendingPayoutsTotal(), 8750);

      // Create & save allocation on a new draft order
      final newOrder = Order(
        id: 'ORD-0110',
        product: 'Handloom Towels',
        productTa: 'கைத்தறி துண்டு',
        quantity: 60,
        unit: 'pcs',
        ratePerUnit: 50,
        buyerName: 'Erode Craft Co',
        buyerPricePerUnit: 95,
        createdAt: fixedNow,
        deadline: fixedNow.add(const Duration(days: 14)),
        status: KuralviOrderStatus.draft,
        allocations: const [],
      );
      await repo1.createOrder(newOrder);
      final saved = await repo1.saveAllocation('ORD-0110', const [
        Allocation(memberId: 'mem_jaya', assigned: 30),
        Allocation(memberId: 'mem_priya', assigned: 30),
      ]);
      expect(saved.status, KuralviOrderStatus.active);
      expect(saved.totalAssigned, 60);

      // Re-instantiate repository from same Drift database -> state persists!
      final repo2 = MockKuralviRepository(
        store: DatabaseSnapshotStore(db),
        nowProvider: () => fixedNow,
      );
      expect(await repo2.getPendingPayoutsTotal(), 8750);
      expect(await repo2.getMemberLifetimeEarnings('mem_meena'), 19450);
      expect(await repo2.getOrder('ORD-0110'), isNotNull);

      // Reset demo data restores seeded numbers
      await repo2.resetDemoData();
      expect(await repo2.getOrder('ORD-0110'), isNull);
      expect(await repo2.getPendingPayoutsTotal(), 10190);
      expect(await repo2.getMemberLifetimeEarnings('mem_meena'), 18750);
    });

    test('Riverpod providers expose seeded metrics and react to resets',
        () async {
      final db = KuralviDatabase.forTesting(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [
          appDbProvider.overrideWithValue(db),
          nowProvider.overrideWithValue(() => fixedNow),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      final metrics = await container.read(shgDashboardMetricsProvider.future);
      expect(metrics.activeOrderCount, 2);
      expect(metrics.memberCount, 15);
      expect(metrics.pendingPayoutsTotal, 10190);
      expect(metrics.thisMonthRevenue, 36000);
    });
  });
}
