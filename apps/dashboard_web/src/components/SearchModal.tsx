import { Search, X } from 'lucide-react';
import { useEffect, useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import type { DashboardSummaryDto } from '../api/types';

export interface SearchModalProps {
  open: boolean;
  onClose: () => void;
  summary?: DashboardSummaryDto;
}

interface SearchHit {
  id: string;
  label: string;
  sublabel: string;
  to: string;
}

export function SearchModal({ open, onClose, summary }: SearchModalProps) {
  const [query, setQuery] = useState('');
  const navigate = useNavigate();

  useEffect(() => {
    if (!open) setQuery('');
  }, [open]);

  const items = useMemo<SearchHit[]>(() => {
    const routes: SearchHit[] = [
      { id: 'r-dash', label: 'Home', sublabel: 'Leader Overview', to: '/' },
      { id: 'r-orders', label: 'Clients & Orders', sublabel: 'Orders, Clients, Allocation', to: '/orders' },
      { id: 'r-members', label: 'Members & Work', sublabel: 'Members, Capacity, Roles', to: '/members' },
      { id: 'r-finance', label: 'Payments & Ledger', sublabel: 'UPI Payouts & Waterfall', to: '/finance' },
      { id: 'r-approvals', label: 'Approvals & Payout', sublabel: 'Quorum & Batch Release', to: '/approvals' },
      { id: 'r-chat', label: 'Group Chat', sublabel: 'Bilingual Broadcasts', to: '/announcements' },
      { id: 'r-inventory', label: 'Inventory', sublabel: 'Raw Materials & Stock', to: '/inventory' },
      { id: 'r-reports', label: 'Analytics & Reports', sublabel: 'Charts, Leaderboard & CSV', to: '/reports' },
      { id: 'r-audit', label: 'Activity Log', sublabel: 'Hash-chained Audit Trail', to: '/audit' },
      { id: 'r-settings', label: 'Settings & Disclosures', sublabel: 'Group Profile & Mode', to: '/settings' },
    ];

    const memberHits: SearchHit[] = (summary?.production_progress ?? []).map((row) => ({
      id: `m-${row.member_id}-${row.order_id}`,
      label: `${row.display_name} (${row.display_name_ta})`,
      sublabel: `${row.product_name} · ${row.completed_units}/${row.assigned_units}`,
      to: `/orders/${row.order_id}`,
    }));

    return [...routes, ...memberHits];
  }, [summary]);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return items.slice(0, 12);
    return items
      .filter(
        (item) =>
          item.label.toLowerCase().includes(q) ||
          item.sublabel.toLowerCase().includes(q),
      )
      .slice(0, 12);
  }, [items, query]);

  if (!open) return null;

  return (
    <div
      className="fixed inset-0 z-50 flex items-start justify-center bg-black/40 p-4 pt-20"
      role="dialog"
      aria-modal="true"
      aria-label="Global quick search"
      onClick={onClose}
    >
      <div
        className="w-full max-w-lg overflow-hidden rounded-2xl border bg-white shadow-2xl"
        style={{ borderColor: 'var(--border)' }}
        onClick={(e) => e.stopPropagation()}
      >
        <div
          className="flex items-center gap-3 border-b px-4 py-3"
          style={{ borderColor: 'var(--border)' }}
        >
          <Search
            className="h-4 w-4"
            style={{ color: 'var(--text-secondary)' }}
            aria-hidden="true"
          />
          <input
            autoFocus
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Jump to page, order, or member…"
            className="flex-1 bg-transparent text-sm outline-none"
          />
          <button
            type="button"
            onClick={onClose}
            aria-label="Close search"
            className="rounded-lg p-1 hover:bg-black/5"
          >
            <X className="h-4 w-4" />
          </button>
        </div>
        <ul className="max-h-80 overflow-y-auto divide-y" style={{ borderColor: 'var(--border)' }}>
          {filtered.length === 0 ? (
            <li
              className="px-4 py-6 text-center text-sm"
              style={{ color: 'var(--text-secondary)' }}
            >
              No matching pages or members.
            </li>
          ) : (
            filtered.map((item) => (
              <li key={item.id}>
                <button
                  type="button"
                  onClick={() => {
                    navigate(item.to);
                    onClose();
                  }}
                  className="flex w-full items-center justify-between px-4 py-3 text-left transition-colors hover:bg-[#EEF7F2]"
                >
                  <span
                    className="text-sm font-semibold"
                    style={{ color: 'var(--text-primary)' }}
                  >
                    {item.label}
                  </span>
                  <span
                    className="text-xs"
                    style={{ color: 'var(--text-secondary)' }}
                  >
                    {item.sublabel}
                  </span>
                </button>
              </li>
            ))
          )}
        </ul>
      </div>
    </div>
  );
}
