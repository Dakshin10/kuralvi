import 'package:kuralvi_domain/src/money.dart';

enum CostingStatus {
  ok('OK'),
  thin('THIN'),
  loss('LOSS');

  const CostingStatus(this.wireName);
  final String wireName;
}

final class BomLine {
  const BomLine({
    required this.item,
    required this.qtyPerUnitMilli,
    required this.unitPricePaise,
  });

  final String item;
  final int qtyPerUnitMilli;
  final int unitPricePaise;
}

final class CostingResult {
  const CostingResult({
    required this.unitMaterialPaise,
    required this.labourPerUnitPaise,
    required this.overheadPerUnitPaise,
    required this.groupFundPerUnitPaise,
    required this.unitCostPaise,
    required this.offeredPerUnitPaise,
    required this.marginPerUnitPaise,
    required this.totalCostPaise,
    required this.shortfallPaise,
    required this.status,
    required this.suggestedPricePerUnitPaise,
  });

  final int unitMaterialPaise;
  final int labourPerUnitPaise;
  final int overheadPerUnitPaise;
  final int groupFundPerUnitPaise;
  final int unitCostPaise;
  final int offeredPerUnitPaise;
  final int marginPerUnitPaise;
  final int totalCostPaise;
  final int shortfallPaise;
  final CostingStatus status;
  final int suggestedPricePerUnitPaise;
}

Result<CostingResult> costOrder({
  required int orderValuePaise,
  required int quantity,
  required List<BomLine> bomLines,
  required int ratePaisePerUnit,
  required int otherFixedPaise,
  int groupFundPct = 0,
  int minMarginPct = 10,
  int targetMarginPct = 10,
}) {
  if (quantity <= 0) {
    return const Err(
      DomainError(
        code: DomainErrorCode.validation,
        message: 'Order quantity must be greater than zero.',
      ),
    );
  }
  if (orderValuePaise < 0 ||
      ratePaisePerUnit < 0 ||
      otherFixedPaise < 0 ||
      groupFundPct < 0 ||
      groupFundPct >= 100 ||
      minMarginPct < 0 ||
      targetMarginPct < 0) {
    return const Err(
      DomainError(
        code: DomainErrorCode.validation,
        message: 'Costing inputs must be non-negative.',
      ),
    );
  }
  for (final line in bomLines) {
    if (line.qtyPerUnitMilli < 0 || line.unitPricePaise < 0) {
      return const Err(
        DomainError(
          code: DomainErrorCode.validation,
          message: 'BOM quantities and prices must be non-negative.',
        ),
      );
    }
  }

  var unitMaterialPaise = 0;
  for (final line in bomLines) {
    unitMaterialPaise += (line.qtyPerUnitMilli * line.unitPricePaise) ~/ 1000;
  }

  final labourPerUnitPaise = ratePaisePerUnit;
  final overheadPerUnitPaise = otherFixedPaise ~/ quantity;
  final groupFundTotalPaise = (orderValuePaise * groupFundPct) ~/ 100;
  final groupFundPerUnitPaise = groupFundTotalPaise ~/ quantity;

  final unitCostPaise = unitMaterialPaise +
      labourPerUnitPaise +
      overheadPerUnitPaise +
      groupFundPerUnitPaise;
  final offeredPerUnitPaise = orderValuePaise ~/ quantity;
  final marginPerUnitPaise = offeredPerUnitPaise - unitCostPaise;

  final totalCostPaise = (unitMaterialPaise + labourPerUnitPaise) * quantity +
      otherFixedPaise +
      groupFundTotalPaise;
  final shortfallPaise =
      totalCostPaise > orderValuePaise ? totalCostPaise - orderValuePaise : 0;

  final CostingStatus status;
  if (marginPerUnitPaise < 0) {
    status = CostingStatus.loss;
  } else if (marginPerUnitPaise * 100 < minMarginPct * unitCostPaise) {
    status = CostingStatus.thin;
  } else {
    status = CostingStatus.ok;
  }

  final rawSuggested =
      ((unitCostPaise * (100 + targetMarginPct)) + 99) ~/ 100;
  final suggestedPricePerUnitPaise = ceilToRupee(rawSuggested);

  return Ok(
    CostingResult(
      unitMaterialPaise: unitMaterialPaise,
      labourPerUnitPaise: labourPerUnitPaise,
      overheadPerUnitPaise: overheadPerUnitPaise,
      groupFundPerUnitPaise: groupFundPerUnitPaise,
      unitCostPaise: unitCostPaise,
      offeredPerUnitPaise: offeredPerUnitPaise,
      marginPerUnitPaise: marginPerUnitPaise,
      totalCostPaise: totalCostPaise,
      shortfallPaise: shortfallPaise,
      status: status,
      suggestedPricePerUnitPaise: suggestedPricePerUnitPaise,
    ),
  );
}
