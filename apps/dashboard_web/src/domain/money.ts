/**
 * Deterministic integer-paise money formatting and costing maths.
 * Mirrors packages/kuralvi_domain/lib/src/costing.dart & money.dart.
 * Invariant: NO floating-point arithmetic in domain money maths.
 */

export type CostingStatus = 'OK' | 'THIN' | 'LOSS';

export interface BomLine {
  item: string;
  qtyPerUnitMilli: number;
  unitPricePaise: number;
}

export interface CostingResult {
  unitMaterialPaise: number;
  labourPerUnitPaise: number;
  overheadPerUnitPaise: number;
  groupFundPerUnitPaise: number;
  unitCostPaise: number;
  offeredPerUnitPaise: number;
  marginPerUnitPaise: number;
  totalCostPaise: number;
  shortfallPaise: number;
  status: CostingStatus;
  suggestedPricePerUnitPaise: number;
}

export interface CostOrderInput {
  orderValuePaise: number;
  quantity: number;
  bomLines: readonly BomLine[];
  ratePaisePerUnit: number;
  otherFixedPaise: number;
  groupFundPct?: number;
  minMarginPct?: number;
  targetMarginPct?: number;
}

/** Integer truncating division mirroring Dart's `~/` operator. */
function intDiv(numerator: number, denominator: number): number {
  return Math.trunc(numerator / denominator);
}

/** Format non-negative integer rupees with Indian 3,2,2 grouping. */
function formatIndianInt(rupees: number): string {
  const s = String(rupees);
  if (s.length <= 3) return s;
  const lastThree = s.slice(-3);
  const rest = s.slice(0, -3);
  const grouped = rest.replace(/\B(?=(\d{2})+(?!\d))/g, ',');
  return `${grouped},${lastThree}`;
}

export function formatPaiseInr(paise: number): string {
  const truncated = Math.trunc(paise);
  const negative = truncated < 0;
  const absPaise = Math.abs(truncated);
  const rupees = intDiv(absPaise, 100);
  const remPaise = absPaise % 100;
  const prefix = negative ? '-₹' : '₹';
  const rupeeStr = formatIndianInt(rupees);
  if (remPaise === 0) {
    return `${prefix}${rupeeStr}`;
  }
  return `${prefix}${rupeeStr}.${String(remPaise).padStart(2, '0')}`;
}

export function formatTimeHms(ms: number | null | undefined): string {
  if (ms === null || ms === undefined) return '—';
  const dt = new Date(ms);
  if (Number.isNaN(dt.getTime())) return '—';
  const hh = String(dt.getHours()).padStart(2, '0');
  const mm = String(dt.getMinutes()).padStart(2, '0');
  const ss = String(dt.getSeconds()).padStart(2, '0');
  return `${hh}:${mm}:${ss}`;
}

export function floorToRupee(paise: number): number {
  const p = Math.trunc(paise);
  const rem = p % 100;
  if (rem === 0) return p;
  if (p >= 0) return p - rem;
  return p - (100 - Math.abs(rem));
}

export function ceilToRupee(paise: number): number {
  const p = Math.trunc(paise);
  if (p >= 0) {
    return intDiv(p + 99, 100) * 100;
  }
  return floorToRupee(p);
}

export function costOrder(input: CostOrderInput): CostingResult {
  const {
    orderValuePaise,
    quantity,
    bomLines,
    ratePaisePerUnit,
    otherFixedPaise,
    groupFundPct = 0,
    minMarginPct = 10,
    targetMarginPct = 10,
  } = input;

  if (quantity <= 0) {
    throw new Error('Order quantity must be greater than zero.');
  }
  if (
    orderValuePaise < 0 ||
    ratePaisePerUnit < 0 ||
    otherFixedPaise < 0 ||
    groupFundPct < 0 ||
    groupFundPct >= 100 ||
    minMarginPct < 0 ||
    targetMarginPct < 0
  ) {
    throw new Error('Costing inputs must be non-negative.');
  }

  let unitMaterialPaise = 0;
  for (const line of bomLines) {
    if (line.qtyPerUnitMilli < 0 || line.unitPricePaise < 0) {
      throw new Error('BOM quantities and prices must be non-negative.');
    }
    unitMaterialPaise += intDiv(line.qtyPerUnitMilli * line.unitPricePaise, 1000);
  }

  const labourPerUnitPaise = Math.trunc(ratePaisePerUnit);
  const overheadPerUnitPaise = intDiv(otherFixedPaise, quantity);
  const groupFundTotalPaise = intDiv(orderValuePaise * groupFundPct, 100);
  const groupFundPerUnitPaise = intDiv(groupFundTotalPaise, quantity);

  const unitCostPaise =
    unitMaterialPaise +
    labourPerUnitPaise +
    overheadPerUnitPaise +
    groupFundPerUnitPaise;
  const offeredPerUnitPaise = intDiv(orderValuePaise, quantity);
  const marginPerUnitPaise = offeredPerUnitPaise - unitCostPaise;

  const totalCostPaise =
    (unitMaterialPaise + labourPerUnitPaise) * quantity +
    otherFixedPaise +
    groupFundTotalPaise;
  const shortfallPaise =
    totalCostPaise > orderValuePaise ? totalCostPaise - orderValuePaise : 0;

  let status: CostingStatus;
  if (marginPerUnitPaise < 0) {
    status = 'LOSS';
  } else if (marginPerUnitPaise * 100 < minMarginPct * unitCostPaise) {
    status = 'THIN';
  } else {
    status = 'OK';
  }

  const rawSuggested = intDiv(unitCostPaise * (100 + targetMarginPct) + 99, 100);
  const suggestedPricePerUnitPaise = ceilToRupee(rawSuggested);

  return {
    unitMaterialPaise,
    labourPerUnitPaise,
    overheadPerUnitPaise,
    groupFundPerUnitPaise,
    unitCostPaise,
    offeredPerUnitPaise,
    marginPerUnitPaise,
    totalCostPaise,
    shortfallPaise,
    status,
    suggestedPricePerUnitPaise,
  };
}
