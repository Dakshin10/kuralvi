import { describe, expect, it } from 'vitest';
import { costOrder, formatPaiseInr, formatTimeHms } from './money';

describe('formatPaiseInr', () => {
  it('formats zero, whole rupees, paise, negatives, and Indian grouping', () => {
    expect(formatPaiseInr(0)).toBe('₹0');
    expect(formatPaiseInr(7000)).toBe('₹70');
    expect(formatPaiseInr(840050)).toBe('₹8,400.50');
    expect(formatPaiseInr(-2000)).toBe('-₹20');
    expect(formatPaiseInr(3500000)).toBe('₹35,000');
    expect(formatPaiseInr(128432000)).toBe('₹12,84,320');
  });
});

describe('formatTimeHms', () => {
  it('returns em dash for nullish inputs and HH:MM:SS for timestamps', () => {
    expect(formatTimeHms(null)).toBe('—');
    expect(formatTimeHms(undefined)).toBe('—');
    expect(formatTimeHms(1700000000000)).toMatch(/^\d{2}:\d{2}:\d{2}$/);
  });
});

describe('costOrder golden fixture parity', () => {
  it('matches T-COST-1 (THIN margin)', () => {
    const res = costOrder({
      orderValuePaise: 5000000,
      quantity: 500,
      bomLines: [
        { item: 'cloth_and_stitching_kit', qtyPerUnitMilli: 1000, unitPricePaise: 2400 },
      ],
      ratePaisePerUnit: 7000,
      otherFixedPaise: 300000,
      groupFundPct: 0,
      minMarginPct: 10,
      targetMarginPct: 10,
    });
    expect(res).toEqual({
      unitMaterialPaise: 2400,
      labourPerUnitPaise: 7000,
      overheadPerUnitPaise: 600,
      groupFundPerUnitPaise: 0,
      unitCostPaise: 10000,
      offeredPerUnitPaise: 10000,
      marginPerUnitPaise: 0,
      totalCostPaise: 5000000,
      shortfallPaise: 0,
      status: 'THIN',
      suggestedPricePerUnitPaise: 11000,
    });
  });

  it('matches T-COST-2 (LOSS margin)', () => {
    const res = costOrder({
      orderValuePaise: 4000000,
      quantity: 500,
      bomLines: [
        { item: 'cloth_and_stitching_kit', qtyPerUnitMilli: 1000, unitPricePaise: 2400 },
      ],
      ratePaisePerUnit: 7000,
      otherFixedPaise: 300000,
      groupFundPct: 0,
      minMarginPct: 10,
      targetMarginPct: 10,
    });
    expect(res.status).toBe('LOSS');
    expect(res.marginPerUnitPaise).toBe(-2000);
    expect(res.shortfallPaise).toBe(1000000);
    expect(res.suggestedPricePerUnitPaise).toBe(11000);
  });

  it('matches T-COST-3 (throws on quantity <= 0)', () => {
    expect(() =>
      costOrder({
        orderValuePaise: 5000000,
        quantity: 0,
        bomLines: [],
        ratePaisePerUnit: 7000,
        otherFixedPaise: 300000,
      }),
    ).toThrow(/greater than zero/);
  });
});
