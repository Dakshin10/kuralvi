import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:test/test.dart';

void main() {
  group('OrderStateMachine guards (docs/03 §3)', () {
    test('draft -> confirmed -> allocated succeeds when sum == quantity', () {
      const ctx = OrderTransitionContext(
        orderQuantity: 500,
        allocationSum: 500,
      );
      final c1 = OrderStateMachine.transition(
        OrderStatus.draft,
        OrderStatus.confirmed,
        ctx,
      );
      expect(c1, isA<Ok<OrderStatus>>());
      expect((c1 as Ok<OrderStatus>).value, equals(OrderStatus.confirmed));

      final c2 = OrderStateMachine.transition(
        OrderStatus.confirmed,
        OrderStatus.allocated,
        ctx,
      );
      expect(c2, isA<Ok<OrderStatus>>());
      expect((c2 as Ok<OrderStatus>).value, equals(OrderStatus.allocated));
    });

    test(
      'confirmed -> allocated fails when allocationSum != orderQuantity',
      () {
        const ctx = OrderTransitionContext(
          orderQuantity: 500,
          allocationSum: 490,
        );
        final res = OrderStateMachine.transition(
          OrderStatus.confirmed,
          OrderStatus.allocated,
          ctx,
        );
        expect(res, isA<Err<OrderStatus>>());
        expect(
          (res as Err<OrderStatus>).error.code,
          equals(DomainErrorCode.validation),
        );
      },
    );

    test(
      'ledgerReady -> approved checks verified, openDisputes==0, quorumMet',
      () {
        final unverified = OrderStateMachine.transition(
          OrderStatus.ledgerReady,
          OrderStatus.approved,
          const OrderTransitionContext(quorumMet: true),
        );
        expect(
          (unverified as Err<OrderStatus>).error.code,
          equals(DomainErrorCode.ledgerMismatch),
        );

        final withDisputes = OrderStateMachine.transition(
          OrderStatus.ledgerReady,
          OrderStatus.approved,
          const OrderTransitionContext(
            ledgerVerified: true,
            openDisputes: 1,
            quorumMet: true,
          ),
        );
        expect(
          (withDisputes as Err<OrderStatus>).error.code,
          equals(DomainErrorCode.quorumNotMet),
        );

        final noQuorum = OrderStateMachine.transition(
          OrderStatus.ledgerReady,
          OrderStatus.approved,
          const OrderTransitionContext(ledgerVerified: true),
        );
        expect(
          (noQuorum as Err<OrderStatus>).error.code,
          equals(DomainErrorCode.quorumNotMet),
        );

        final ok = OrderStateMachine.transition(
          OrderStatus.ledgerReady,
          OrderStatus.approved,
          const OrderTransitionContext(
            ledgerVerified: true,
            quorumMet: true,
          ),
        );
        expect(ok, isA<Ok<OrderStatus>>());
        expect((ok as Ok<OrderStatus>).value, equals(OrderStatus.approved));
      },
    );

    test('approved -> paid only allowed by server', () {
      final deviceAttempt = OrderStateMachine.transition(
        OrderStatus.approved,
        OrderStatus.paid,
        const OrderTransitionContext(),
      );
      expect(
        (deviceAttempt as Err<OrderStatus>).error.code,
        equals(DomainErrorCode.notAuthorised),
      );

      final serverAttempt = OrderStateMachine.transition(
        OrderStatus.approved,
        OrderStatus.paid,
        const OrderTransitionContext(isServer: true),
      );
      expect(serverAttempt, isA<Ok<OrderStatus>>());
      expect(
        (serverAttempt as Ok<OrderStatus>).value,
        equals(OrderStatus.paid),
      );
    });

    test('illegal transition returns VALIDATION error', () {
      final res = OrderStateMachine.transition(
        OrderStatus.draft,
        OrderStatus.paid,
        const OrderTransitionContext(isServer: true),
      );
      expect(
        (res as Err<OrderStatus>).error.code,
        equals(DomainErrorCode.validation),
      );
    });
  });
}
