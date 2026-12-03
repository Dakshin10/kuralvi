import 'package:kuralvi_domain/src/money.dart';

final class OrderTransitionContext {
  const OrderTransitionContext({
    this.orderQuantity = 0,
    this.allocationSum = 0,
    this.ledgerVerified = false,
    this.openDisputes = 0,
    this.quorumMet = false,
    this.isServer = false,
  });

  final int orderQuantity;
  final int allocationSum;
  final bool ledgerVerified;
  final int openDisputes;
  final bool quorumMet;
  final bool isServer;
}

abstract final class OrderStateMachine {
  static const Map<OrderStatus, Set<OrderStatus>> _allowed = {
    OrderStatus.draft: {OrderStatus.confirmed, OrderStatus.cancelled},
    OrderStatus.confirmed: {OrderStatus.allocated, OrderStatus.cancelled},
    OrderStatus.allocated: {
      OrderStatus.inProgress,
      OrderStatus.cancelled,
    },
    OrderStatus.inProgress: {OrderStatus.inProgress, OrderStatus.completed},
    OrderStatus.completed: {OrderStatus.ledgerReady},
    OrderStatus.ledgerReady: {OrderStatus.ledgerReady, OrderStatus.approved},
    OrderStatus.approved: {OrderStatus.approved, OrderStatus.paid},
    OrderStatus.paid: {},
    OrderStatus.cancelled: {},
  };

  static Result<OrderStatus> transition(
    OrderStatus from,
    OrderStatus to,
    OrderTransitionContext ctx,
  ) {
    final nextSet = _allowed[from] ?? const {};
    if (!nextSet.contains(to)) {
      return Err(
        DomainError(
          code: DomainErrorCode.validation,
          message: 'Illegal transition from ${from.name} to ${to.name}.',
        ),
      );
    }

    if (to == OrderStatus.allocated && ctx.allocationSum != ctx.orderQuantity) {
      return const Err(
        DomainError(
          code: DomainErrorCode.validation,
          message: 'Allocation sum must equal order quantity.',
        ),
      );
    }

    if (to == OrderStatus.approved) {
      if (!ctx.ledgerVerified) {
        return const Err(
          DomainError(
            code: DomainErrorCode.ledgerMismatch,
            message: 'Ledger must be server-verified before approval.',
          ),
        );
      }
      if (ctx.openDisputes > 0 || !ctx.quorumMet) {
        return const Err(
          DomainError(
            code: DomainErrorCode.quorumNotMet,
            message: 'Open disputes must be zero and group quorum must be met.',
          ),
        );
      }
    }

    if (to == OrderStatus.paid && !ctx.isServer) {
      return const Err(
        DomainError(
          code: DomainErrorCode.notAuthorised,
          message: 'Only the server may transition an order to paid.',
        ),
      );
    }

    return Ok(to);
  }
}
