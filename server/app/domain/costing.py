from __future__ import annotations

from dataclasses import dataclass
from enum import StrEnum

from app.domain.money import (
    DomainError,
    DomainErrorCode,
    Err,
    Ok,
    Result,
    ceil_to_rupee,
)


class CostingStatus(StrEnum):
    OK = "OK"
    THIN = "THIN"
    LOSS = "LOSS"


@dataclass(frozen=True)
class BomLine:
    item: str
    qty_per_unit_milli: int
    unit_price_paise: int


@dataclass(frozen=True)
class CostingResult:
    unit_material_paise: int
    labour_per_unit_paise: int
    overhead_per_unit_paise: int
    group_fund_per_unit_paise: int
    unit_cost_paise: int
    offered_per_unit_paise: int
    margin_per_unit_paise: int
    total_cost_paise: int
    shortfall_paise: int
    status: CostingStatus
    suggested_price_per_unit_paise: int


def cost_order(
    *,
    order_value_paise: int,
    quantity: int,
    bom_lines: list[BomLine],
    rate_paise_per_unit: int,
    other_fixed_paise: int,
    group_fund_pct: int = 0,
    min_margin_pct: int = 10,
    target_margin_pct: int = 10,
) -> Result[CostingResult]:
    """Deterministic unit costing and loss warning (docs/03 §4)."""
    if quantity <= 0:
        return Err(
            DomainError(
                code=DomainErrorCode.VALIDATION,
                message="Order quantity must be greater than zero.",
            )
        )
    if (
        order_value_paise < 0
        or rate_paise_per_unit < 0
        or other_fixed_paise < 0
        or group_fund_pct < 0
        or group_fund_pct >= 100
        or min_margin_pct < 0
        or target_margin_pct < 0
    ):
        return Err(
            DomainError(
                code=DomainErrorCode.VALIDATION,
                message="Costing inputs must be non-negative.",
            )
        )
    for line in bom_lines:
        if line.qty_per_unit_milli < 0 or line.unit_price_paise < 0:
            return Err(
                DomainError(
                    code=DomainErrorCode.VALIDATION,
                    message="BOM quantities and prices must be non-negative.",
                )
            )

    unit_material_paise = sum(
        (line.qty_per_unit_milli * line.unit_price_paise) // 1000 for line in bom_lines
    )
    labour_per_unit_paise = rate_paise_per_unit
    overhead_per_unit_paise = other_fixed_paise // quantity
    group_fund_total_paise = (order_value_paise * group_fund_pct) // 100
    group_fund_per_unit_paise = group_fund_total_paise // quantity

    unit_cost_paise = (
        unit_material_paise
        + labour_per_unit_paise
        + overhead_per_unit_paise
        + group_fund_per_unit_paise
    )
    offered_per_unit_paise = order_value_paise // quantity
    margin_per_unit_paise = offered_per_unit_paise - unit_cost_paise

    total_cost_paise = (
        (unit_material_paise + labour_per_unit_paise) * quantity
        + other_fixed_paise
        + group_fund_total_paise
    )
    shortfall_paise = max(0, total_cost_paise - order_value_paise)

    if margin_per_unit_paise < 0:
        status = CostingStatus.LOSS
    elif margin_per_unit_paise * 100 < min_margin_pct * unit_cost_paise:
        status = CostingStatus.THIN
    else:
        status = CostingStatus.OK

    raw_suggested = ((unit_cost_paise * (100 + target_margin_pct)) + 99) // 100
    suggested_price_per_unit_paise = ceil_to_rupee(raw_suggested)

    return Ok(
        CostingResult(
            unit_material_paise=unit_material_paise,
            labour_per_unit_paise=labour_per_unit_paise,
            overhead_per_unit_paise=overhead_per_unit_paise,
            group_fund_per_unit_paise=group_fund_per_unit_paise,
            unit_cost_paise=unit_cost_paise,
            offered_per_unit_paise=offered_per_unit_paise,
            margin_per_unit_paise=margin_per_unit_paise,
            total_cost_paise=total_cost_paise,
            shortfall_paise=shortfall_paise,
            status=status,
            suggested_price_per_unit_paise=suggested_price_per_unit_paise,
        )
    )
