import { useQuery } from '@tanstack/react-query';
import {
  createColumnHelper,
  flexRender,
  getCoreRowModel,
  getSortedRowModel,
  type SortingState,
  useReactTable,
} from '@tanstack/react-table';
import { ArrowUpDown, Search } from 'lucide-react';
import { useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import type { DashboardOrderSummaryDto } from '../api/types';
import { StatusChip, type StatusKind } from '../components/StatusChip';
import { useApp } from '../context/AppContext';
import { formatPaiseInr } from '../domain/money';
import { getTranslations } from '../i18n/translations';

const columnHelper = createColumnHelper<DashboardOrderSummaryDto>();

function mapOrderStatus(status: string): StatusKind {
  switch (status) {
    case 'paid':
      return 'paidSimulated';
    case 'completed':
      return 'completed';
    case 'inProgress':
      return 'inProgress';
    default:
      return 'pending';
  }
}

export function OrdersPage() {
  const { api, locale, session } = useApp();
  const t = getTranslations(locale);
  const navigate = useNavigate();
  const isTa = locale === 'ta';

  const [statusFilter, setStatusFilter] = useState('all');
  const [searchText, setSearchText] = useState('');
  const [sorting, setSorting] = useState<SortingState>([]);

  const { data = [], isLoading, error } = useQuery({
    queryKey: ['dashboard-orders'],
    queryFn: () => api.getOrders(),
    enabled: Boolean(session),
  });

  const filtered = useMemo(() => {
    const q = searchText.trim().toLowerCase();
    return data.filter((o) => {
      if (statusFilter !== 'all' && o.status !== statusFilter) return false;
      if (!q) return true;
      return (
        o.product_name.toLowerCase().includes(q) ||
        o.product_name_ta.toLowerCase().includes(q) ||
        o.buyer_name.toLowerCase().includes(q) ||
        o.id.toLowerCase().includes(q)
      );
    });
  }, [data, statusFilter, searchText]);

  const columns = useMemo(
    () => [
      columnHelper.accessor((o) => (isTa ? o.product_name_ta : o.product_name), {
        id: 'product',
        header: 'Product',
        cell: (info) => {
          const o = info.row.original;
          return (
            <div>
              <div className="font-semibold" style={{ color: 'var(--text-primary)' }}>
                {isTa ? o.product_name_ta : o.product_name}
              </div>
              <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                {o.id}
              </div>
            </div>
          );
        },
      }),
      columnHelper.accessor('buyer_name', {
        header: 'Buyer',
      }),
      columnHelper.accessor('progress_pct', {
        header: 'Progress',
        cell: (info) => {
          const o = info.row.original;
          return (
            <span className="font-display font-bold">
              {o.completed_units}/{o.quantity} ({o.progress_pct}%)
            </span>
          );
        },
      }),
      columnHelper.accessor('order_value_paise', {
        header: 'Order Value',
        cell: (info) => (
          <span className="font-display font-bold">
            {formatPaiseInr(info.getValue())}
          </span>
        ),
      }),
      columnHelper.accessor('deadline', {
        header: 'Deadline',
      }),
      columnHelper.accessor('status', {
        header: 'Status',
        cell: (info) => (
          <StatusChip kind={mapOrderStatus(info.getValue())} label={info.getValue()} />
        ),
      }),
    ],
    [isTa],
  );

  const table = useReactTable({
    data: filtered,
    columns,
    state: { sorting },
    onSortingChange: setSorting,
    getCoreRowModel: getCoreRowModel(),
    getSortedRowModel: getSortedRowModel(),
  });

  if (isLoading) {
    return (
      <div className="flex h-64 items-center justify-center text-sm" style={{ color: 'var(--text-secondary)' }}>
        Loading orders…
      </div>
    );
  }

  if (error) {
    return (
      <div className="kuralvi-card p-6 text-sm" style={{ color: 'var(--danger-500)' }}>
        Error loading orders: {error instanceof Error ? error.message : String(error)}
      </div>
    );
  }

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h1 className="text-2xl font-bold" style={{ color: 'var(--text-primary)' }}>
          {t.w03.title}
        </h1>

        <div className="flex flex-wrap items-center gap-2">
          <div className="relative">
            <Search
              className="pointer-events-none absolute top-1/2 left-3 h-4 w-4 -translate-y-1/2"
              style={{ color: 'var(--text-secondary)' }}
              aria-hidden="true"
            />
            <input
              value={searchText}
              onChange={(e) => setSearchText(e.target.value)}
              placeholder={t.w03.searchPlaceholder}
              className="h-10 rounded-xl border bg-white pr-3 pl-9 text-sm outline-none focus:border-[#2E8A63]"
              style={{ borderColor: 'var(--border)' }}
            />
          </div>

          <select
            aria-label="Filter orders by status"
            value={statusFilter}
            onChange={(e) => setStatusFilter(e.target.value)}
            className="h-10 rounded-xl border bg-white px-3 text-sm outline-none focus:border-[#2E8A63]"
            style={{ borderColor: 'var(--border)' }}
          >
            <option value="all">{t.w03.allStatuses}</option>
            <option value="inProgress">{t.w03.inProgress}</option>
            <option value="completed">{t.w03.completed}</option>
            <option value="paid">{t.w03.paid}</option>
            <option value="draft">{t.w03.draft}</option>
          </select>
        </div>
      </div>

      <div className="kuralvi-card overflow-hidden">
        <div className="overflow-x-auto">
          <table className="w-full border-collapse text-left text-sm">
            <thead
              className="text-xs font-bold"
              style={{
                backgroundColor: 'var(--primary-100)',
                color: 'var(--primary-900)',
              }}
            >
              {table.getHeaderGroups().map((hg) => (
                <tr key={hg.id}>
                  {hg.headers.map((header) => (
                    <th key={header.id} className="px-4 py-3">
                      <button
                        type="button"
                        onClick={header.column.getToggleSortingHandler()}
                        className="inline-flex items-center gap-1 font-bold"
                      >
                        {flexRender(header.column.columnDef.header, header.getContext())}
                        <ArrowUpDown className="h-3 w-3 opacity-60" aria-hidden="true" />
                      </button>
                    </th>
                  ))}
                </tr>
              ))}
            </thead>
            <tbody className="divide-y" style={{ borderColor: 'var(--border)' }}>
              {table.getRowModel().rows.map((row, idx) => (
                <tr
                  key={row.id}
                  onClick={() => navigate(`/orders/${row.original.id}`)}
                  className="cursor-pointer transition-colors hover:bg-[#EEF7F2]"
                  style={{
                    backgroundColor: idx % 2 === 0 ? 'var(--surface)' : '#FCFBF8',
                  }}
                >
                  {row.getVisibleCells().map((cell) => (
                    <td key={cell.id} className="px-4 py-3">
                      {flexRender(cell.column.columnDef.cell, cell.getContext())}
                    </td>
                  ))}
                </tr>
              ))}
              {filtered.length === 0 && (
                <tr>
                  <td
                    colSpan={6}
                    className="px-4 py-8 text-center text-sm"
                    style={{ color: 'var(--text-secondary)' }}
                  >
                    No matching orders found.
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
