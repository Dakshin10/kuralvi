import type { CreateInventoryInput, InventoryItemDto } from './types';

const INVENTORY_STORAGE_KEY = 'kuralvi_inventory_v1';

const SEED_INVENTORY: InventoryItemDto[] = [
  {
    id: 'inv_jute_cloth',
    name: 'Natural Jute Fabric',
    name_ta: 'இயற்கை சணல் துணி',
    category: 'Fabric',
    quantity: 420,
    unit: 'meters',
    reorder_level: 150,
    unit_cost_paise: 8500,
    supplier: 'Erode Loom Co-op',
    updated_at: Date.UTC(2026, 11, 4, 9, 30),
  },
  {
    id: 'inv_cotton_yarn',
    name: 'Unbleached Cotton Canvas',
    name_ta: 'பருத்தி கேன்வாஸ் துணி',
    category: 'Fabric',
    quantity: 110,
    unit: 'meters',
    reorder_level: 120,
    unit_cost_paise: 11000,
    supplier: 'Tiruppur Handloom Mills',
    updated_at: Date.UTC(2026, 11, 5, 11, 15),
  },
  {
    id: 'inv_webbing',
    name: 'Woven Handle Webbing',
    name_ta: 'கைப்பிடி நாடா',
    category: 'Trims',
    quantity: 860,
    unit: 'meters',
    reorder_level: 250,
    unit_cost_paise: 1800,
    supplier: 'Karur Narrow Fabrics',
    updated_at: Date.UTC(2026, 11, 3, 14, 0),
  },
  {
    id: 'inv_zippers',
    name: 'Brass Bag Zippers (14")',
    name_ta: 'பித்தளை ஜிப்',
    category: 'Hardware',
    quantity: 140,
    unit: 'pcs',
    reorder_level: 200,
    unit_cost_paise: 2200,
    supplier: 'Coimbatore Craft Supply',
    updated_at: Date.UTC(2026, 11, 5, 16, 40),
  },
  {
    id: 'inv_dye',
    name: 'Turmeric & Indigo Natural Dye',
    name_ta: 'மஞ்சள் & அவுரி சாயம்',
    category: 'Finishing',
    quantity: 48,
    unit: 'kg',
    reorder_level: 20,
    unit_cost_paise: 42000,
    supplier: 'Madurai Herbal Extracts',
    updated_at: Date.UTC(2026, 11, 2, 10, 20),
  },
  {
    id: 'inv_packaging',
    name: 'Kraft Dispatch Cartons',
    name_ta: 'பேக்கிங் அட்டைப்பெட்டி',
    category: 'Packaging',
    quantity: 65,
    unit: 'boxes',
    reorder_level: 80,
    unit_cost_paise: 4500,
    supplier: 'Pollachi Box Works',
    updated_at: Date.UTC(2026, 11, 6, 8, 50),
  },
];

function cloneSeed(): InventoryItemDto[] {
  return SEED_INVENTORY.map((item) => ({ ...item }));
}

export function loadInventoryItems(): InventoryItemDto[] {
  try {
    const raw = window.localStorage.getItem(INVENTORY_STORAGE_KEY);
    if (!raw) {
      const seed = cloneSeed();
      window.localStorage.setItem(INVENTORY_STORAGE_KEY, JSON.stringify(seed));
      return seed;
    }
    const parsed = JSON.parse(raw) as unknown;
    if (Array.isArray(parsed)) {
      return parsed as InventoryItemDto[];
    }
  } catch {
    // Fallback to in-memory seed
  }
  return cloneSeed();
}

export function saveInventoryItems(items: InventoryItemDto[]): void {
  try {
    window.localStorage.setItem(INVENTORY_STORAGE_KEY, JSON.stringify(items));
  } catch {
    // Ignore storage quota errors
  }
}

export function resetInventoryStore(): InventoryItemDto[] {
  const seed = cloneSeed();
  saveInventoryItems(seed);
  return seed;
}

export function addInventoryItemToStore(input: CreateInventoryInput): InventoryItemDto {
  const items = loadInventoryItems();
  const next: InventoryItemDto = {
    id: `inv_${Date.now().toString(36)}_${Math.random().toString(36).slice(2, 6)}`,
    name: input.name.trim(),
    name_ta: input.name_ta?.trim() || input.name.trim(),
    category: input.category.trim() || 'Materials',
    quantity: Math.max(0, Math.round(input.quantity)),
    unit: input.unit.trim() || 'units',
    reorder_level: Math.max(0, Math.round(input.reorder_level)),
    unit_cost_paise: Math.max(0, Math.round(input.unit_cost_paise)),
    supplier: input.supplier.trim() || 'Local Supplier',
    updated_at: Date.now(),
  };
  const updated = [next, ...items];
  saveInventoryItems(updated);
  return next;
}

export function adjustInventoryInStore(itemId: string, delta: number): InventoryItemDto {
  const items = loadInventoryItems();
  let updatedItem: InventoryItemDto | null = null;
  const next = items.map((it) => {
    if (it.id !== itemId) return it;
    updatedItem = {
      ...it,
      quantity: Math.max(0, it.quantity + Math.round(delta)),
      updated_at: Date.now(),
    };
    return updatedItem;
  });
  if (!updatedItem) {
    throw new Error(`Inventory item ${itemId} not found`);
  }
  saveInventoryItems(next);
  return updatedItem;
}
