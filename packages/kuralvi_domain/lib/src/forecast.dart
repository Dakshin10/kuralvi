import 'package:kuralvi_domain/src/money.dart';

final class MemberProgress {
  const MemberProgress({
    required this.memberId,
    required this.allocatedUnits,
    required this.completedUnits,
    required this.daysSinceLastReport,
  });

  final String memberId;
  final int allocatedUnits;
  final int completedUnits;
  final int daysSinceLastReport;
}

final class MemberForecast {
  const MemberForecast({
    required this.memberId,
    required this.remainingUnits,
    required this.etaDays,
    required this.daysLate,
    required this.noReportFlag,
    required this.atRisk,
  });

  final String memberId;
  final int remainingUnits;
  final int? etaDays;
  final int? daysLate;
  final bool noReportFlag;
  final bool atRisk;
}

final class OrderForecast {
  const OrderForecast({
    required this.orderDaysLate,
    required this.alertRequired,
    required this.members,
  });

  final int orderDaysLate;
  final bool alertRequired;
  final List<MemberForecast> members;
}

Result<OrderForecast> forecastOrder({
  required List<MemberProgress> members,
  required int daysElapsed,
  required int daysRemaining,
}) {
  if (daysElapsed < 0 || daysRemaining < 0) {
    return const Err(
      DomainError(
        code: DomainErrorCode.validation,
        message: 'Days elapsed and days remaining must be non-negative.',
      ),
    );
  }

  final effectiveElapsed = daysElapsed < 1 ? 1 : daysElapsed;
  final forecasts = <MemberForecast>[];
  var maxLate = 0;
  var alertRequired = false;

  for (final m in members) {
    if (m.allocatedUnits < 0 ||
        m.completedUnits < 0 ||
        m.daysSinceLastReport < 0) {
      return const Err(
        DomainError(
          code: DomainErrorCode.validation,
          message: 'Progress values must be non-negative.',
        ),
      );
    }

    final rawRem = m.allocatedUnits - m.completedUnits;
    final remaining = rawRem > 0 ? rawRem : 0;
    final noReport = remaining > 0 && m.daysSinceLastReport >= 2;

    int? etaDays;
    int? daysLate;
    final bool atRisk;

    if (remaining == 0) {
      etaDays = 0;
      daysLate = 0;
      atRisk = false;
    } else if (m.completedUnits == 0) {
      etaDays = null;
      daysLate = null;
      atRisk = noReport || daysRemaining == 0;
    } else {
      etaDays = (remaining * effectiveElapsed + m.completedUnits - 1) ~/
          m.completedUnits;
      final lateDiff = etaDays - daysRemaining;
      daysLate = lateDiff > 0 ? lateDiff : 0;
      atRisk = daysLate >= 1 || noReport;
      if (daysLate > maxLate) {
        maxLate = daysLate;
      }
    }

    if (atRisk) {
      alertRequired = true;
    }

    forecasts.add(
      MemberForecast(
        memberId: m.memberId,
        remainingUnits: remaining,
        etaDays: etaDays,
        daysLate: daysLate,
        noReportFlag: noReport,
        atRisk: atRisk,
      ),
    );
  }

  return Ok(
    OrderForecast(
      orderDaysLate: maxLate,
      alertRequired: alertRequired,
      members: forecasts,
    ),
  );
}
