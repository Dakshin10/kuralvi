import { useQuery } from '@tanstack/react-query';
import {
  createColumnHelper,
  flexRender,
  getCoreRowModel,
  getPaginationRowModel,
  getSortedRowModel,
  type SortingState,
  useReactTable,
} from '@tanstack/react-table';
import {
  ArrowUpDown,
  Building2,
  CalendarClock,
  Check,
  CheckCircle2,
  ChevronLeft,
  ChevronRight,
  ClipboardList,
  Layers,
  PackageOpen,
  Plus,
  Search,
  Users,
  Wallet,
  X,
} from 'lucide-react';
import { useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import type { DashboardOrderDetailDto, DashboardOrderSummaryDto } from '../api/types';
import { KpiTile } from '../components/KpiTile';
import { MemberAvatar } from '../components/MemberAvatar';
import { StatusChip } from '../components/StatusChip';
import { useApp } from '../context/AppContext';
import { costOrder, formatPaiseInr } from '../domain/money';
import {
  daysLeftLabel,
  formatDeadline,
  ORDER_PIPELINE,
  orderStatusKind,
  pipelineIndex,
} from '../domain/orderView';
import { getTranslations } from '../i18n/translations';

const columnHelper = createColumnHelper<DashboardOrderSummaryDto>();
const PAGE_SIZE = 6;

type Tab = 'orders' | 'clients';

interface ClientRow {
  name: string;
  orders: number;
  revenuePaise: number;
  lastDeadline: string;
}

function OrderPanel({
  order,
  detail,
  loading,
  onClose,
  onOpen,
}: {
  order: DashboardOrderSummaryDto;
  detail: DashboardOrderDetailDto | undefined;
  loading: boolean;
  onClose: () => void;
  onOpen: () => void;
}) {
  const st = orderStatusKind(order);
  const costing = useMemo(() => {
    if (!detail || order.quantity <= 0) return null;
    return costOrder({
      orderValuePaise: order.order_value_paise,
      quantity: order.quantity,
      bomLines: [
        {
          item: 'Materials',
          qtyPerUnitMilli: 1000,
          unitPricePaise: Math.trunc(detail.materials_paise / order.quantity),
        },
      ],
      ratePaisePerUnit: order.rate_paise_per_unit,
      otherFixedPaise: detail.other_expenses_paise,
    });
  }, [detail, order]);

  const profitPaise = costing ? order.order_value_paise - costing.totalCostPaise : 0;
  const marginPct =
    costing && order.order_value_paise > 0 ? Math.round((profitPaise * 100) / order.order_value_paise) : 0;
  const stage = pipelineIndex(order.status);

  return (
    <aside className="k-panel flex max-h-[calc(100vh-150px)] flex-col overflow-hidden" aria-label="Order details">
      <div className="flex items-center justify-between border-b px-5 py-3.5" style={{ borderColor: 'var(--border)' }}>
        <h2 className="text-lg font-bold">Order details</h2>
        <button type="button" onClick={onClose} aria-label="Close order details" className="rounded-lg p-1.5 hover:bg-black/5">
          <X className="h-5 w-5" />
        </button>
      </div>

      <div className="flex-1 space-y-4 overflow-y-auto p-5">
        <div className="flex items-start gap-3">
          <span
            className="inline-flex h-14 w-14 shrink-0 items-center justify-center rounded-2xl"
            style={{ backgroundColor: 'var(--tile-peach)', color: 'var(--coral-500)' }}
          >
            <PackageOpen className="h-7 w-7" aria-hidden="true" />
          </span>
          <div className="min-w-0">
            <div className="flex flex-wrap items-center gap-2">
              <span className="font-display text-base font-bold" style={{ color: 'var(--primary-700)' }}>
                {order.id}
              </span>
              <StatusChip kind={st.kind} label={st.label} />
            </div>
            <div className="mt-0.5 text-base font-bold">{order.product_name}</div>
            <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
              {order.product_name_ta} · {order.quantity} units at {formatPaiseInr(order.rate_paise_per_unit)} each
            </div>
          </div>
        </div>

        <div className="grid grid-cols-2 gap-3">
          <div className="k-subcard">
            <div className="mb-2 flex items-center gap-2 text-sm font-bold">
              <Building2 className="h-4 w-4" style={{ color: 'var(--primary-500)' }} aria-hidden="true" />
              Client
            </div>
            <div className="text-sm font-semibold">{order.buyer_name}</div>
            <div className="mt-1 text-xs" style={{ color: 'var(--text-secondary)' }}>
              Order value {formatPaiseInr(order.order_value_paise)}
            </div>
          </div>
          <div className="k-subcard" style={{ backgroundColor: 'var(--tile-cream)' }}>
            <div className="mb-2 flex items-center gap-2 text-sm font-bold">
              <CalendarClock className="h-4 w-4" style={{ color: 'var(--warning-500)' }} aria-hidden="true" />
              Deadline
            </div>
            <div className="font-display text-lg font-bold">{formatDeadline(order.deadline)}</div>
            <div className="mt-1 text-xs font-bold" style={{ color: 'var(--warning-500)' }}>
              {daysLeftLabel(order.deadline)}
            </div>
          </div>
        </div>

        <div className="k-subcard">
          <div className="mb-2 flex items-center justify-between">
            <div className="flex items-center gap-2 text-sm font-bold">
              <Users className="h-4 w-4" style={{ color: 'var(--primary-500)' }} aria-hidden="true" />
              Assigned members ({detail?.member_progress.length ?? 0})
            </div>
            <button type="button" onClick={onOpen} className="k-link">
              Edit allocation
            </button>
          </div>
          {loading && !detail ? (
            <div className="k-skeleton h-20" />
          ) : (detail?.member_progress.length ?? 0) === 0 ? (
            <p className="py-3 text-center text-xs" style={{ color: 'var(--text-secondary)' }}>
              No members assigned yet.
            </p>
          ) : (
            <ul className="space-y-2.5">
              {detail!.member_progress.map((m) => {
                const pct = m.assigned_units > 0 ? Math.min(100, Math.round((m.completed_units * 100) / m.assigned_units)) : 0;
                return (
                  <li key={`${m.member_id}-${m.order_id}`} className="flex items-center gap-3">
                    <MemberAvatar id={m.member_id} name={m.display_name} />
                    <div className="min-w-0 flex-1">
                      <div className="flex items-center justify-between gap-2 text-sm">
                        <span className="truncate font-semibold">{m.display_name}</span>
                        <span className="font-display text-xs font-bold">
                          {m.completed_units} / {m.assigned_units}
                        </span>
                      </div>
                      <div className="mt-1 flex items-center gap-2">
                        <div className="k-progress flex-1">
                          <span style={{ width: `${pct}%` }} />
                        </div>
                        <span className="w-9 text-right text-xs font-semibold">{pct}%</span>
                      </div>
                    </div>
                  </li>
                );
              })}
            </ul>
          )}
        </div>

        <div className="k-subcard">
          <div className="mb-2 flex items-center justify-between text-sm font-bold">
            <span className="flex items-center gap-2">
              <Layers className="h-4 w-4" style={{ color: 'var(--primary-500)' }} aria-hidden="true" />
              Overall progress
            </span>
            <span className="font-display">{order.progress_pct}%</span>
          </div>
          <div className="k-progress k-progress-lg">
            <span style={{ width: `${Math.min(100, order.progress_pct)}%` }} />
          </div>
          <div className="mt-1.5 text-xs" style={{ color: 'var(--text-secondary)' }}>
            {order.completed_units} / {order.quantity} units finished
          </div>
        </div>

        <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
          <div className="k-subcard">
            <div className="mb-2 flex items-center gap-2 text-sm font-bold">
              <Wallet className="h-4 w-4" style={{ color: 'var(--primary-500)' }} aria-hidden="true" />
              Profitability
            </div>
            {costing ? (
              <dl className="space-y-1 text-xs">
                <div className="flex justify-between">
                  <dt>Total cost (est.)</dt>
                  <dd className="font-bold">{formatPaiseInr(costing.totalCostPaise)}</dd>
                </div>
                <div className="flex justify-between">
                  <dt>Order price</dt>
                  <dd className="font-bold">{formatPaiseInr(order.order_value_paise)}</dd>
                </div>
                <div className="flex justify-between" style={{ color: profitPaise < 0 ? 'var(--danger-500)' : 'var(--success-500)' }}>
                  <dt className="font-bold">Expected profit</dt>
                  <dd className="font-display text-sm font-bold">{formatPaiseInr(profitPaise)}</dd>
                </div>
                <div className="flex items-center justify-between pt-1">
                  <dt>Profit margin</dt>
                  <dd>
                    <StatusChip
                      kind={costing.status === 'OK' ? 'ok' : costing.status === 'THIN' ? 'thin' : 'loss'}
                      label={`${marginPct}%`}
                    />
                  </dd>
                </div>
              </dl>
            ) : (
              <div className="k-skeleton h-24" />
            )}
          </div>

          <div className="k-subcard">
            <div className="mb-3 flex items-center gap-2 text-sm font-bold">
              <ClipboardList className="h-4 w-4" style={{ color: 'var(--primary-500)' }} aria-hidden="true" />
              Order pipeline
            </div>
            <ol className="flex items-start justify-between" aria-label="Order pipeline">
              {ORDER_PIPELINE.map((label, i) => {
                const done = i < stage;
                const current = i === stage;
                return (
                  <li key={label} className="relative flex flex-1 flex-col items-center text-center">
                    {i > 0 && (
                      <span
                        className="absolute top-[11px] right-1/2 h-0.5 w-full"
                        style={{ backgroundColor: i <= stage ? 'var(--primary-500)' : 'var(--border)' }}
                        aria-hidden="true"
                      />
                    )}
                    <span
                      className="relative z-10 inline-flex h-6 w-6 items-center justify-center rounded-full border-2 bg-white"
                      style={{
                        borderColor: done || current ? 'var(--primary-500)' : 'var(--border)',
                        backgroundColor: done ? 'var(--primary-500)' : '#fff',
                        color: '#fff',
                      }}
                      aria-current={current ? 'step' : undefined}
                    >
                      {done ? (
                        <Check className="h-3.5 w-3.5" aria-hidden="true" />
                      ) : current ? (
                        <span className="h-2.5 w-2.5 rounded-full" style={{ backgroundColor: 'var(--primary-500)' }} />
                      ) : null}
                    </span>
                    <span
                      className="mt-1.5 text-[10px] leading-tight font-semibold"
                      style={{ color: current ? 'var(--primary-700)' : 'var(--text-secondary)' }}
                    >
                      {label}
                    </span>
                  </li>
                );
              })}
            </ol>
          </div>
        </div>
      </div>

      <div className="border-t p-4" style={{ borderColor: 'var(--border)' }}>
        <button type="button" onClick={onOpen} className="k-btn k-btn-primary w-full">
          Open full order
        </button>
      </div>
    </aside>
  );
}

export function OrdersPage() {
  const { api, locale, session } = useApp();
  const t = getTranslations(locale);
  const navigate = useNavigate();
  const isTa = locale === 'ta';

  const [tab, setTab] = useState<Tab>('orders');
  const [statusFilter, setStatusFilter] = useState('all');
  const [searchText, setSearchText] = useState('');
  const [sorting, setSorting] = useState<SortingState>([]);
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const [panelClosed, setPanelClosed] = useState(false);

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

  const kpi = useMemo(() => {
    const active = data.filter((o) => o.status !== 'paid' && o.status !== 'completed').length;
    const completed = data.filter((o) => o.status === 'completed' || o.status === 'paid').length;
    const clients = new Set(data.map((o) => o.buyer_name)).size;
    const revenue = data
      .filter((o) => o.status === 'completed' || o.status === 'paid')
      .reduce((sum, o) => sum + o.order_value_paise, 0);
    return { active, completed, clients, revenue };
  }, [data]);

  const clients = useMemo<ClientRow[]>(() => {
    const map = new Map<string, ClientRow>();
    for (const o of data) {
      const cur = map.get(o.buyer_name) ?? { name: o.buyer_name, orders: 0, revenuePaise: 0, lastDeadline: '' };
      cur.orders += 1;
      cur.revenuePaise += o.order_value_paise;
      if (o.deadline > cur.lastDeadline) cur.lastDeadline = o.deadline;
      map.set(o.buyer_name, cur);
    }
    return [...map.values()].sort((a, b) => b.revenuePaise - a.revenuePaise);
  }, [data]);

  const selected = useMemo(() => {
    if (panelClosed) return null;
    return filtered.find((o) => o.id === selectedId) ?? filtered[0] ?? null;
  }, [filtered, selectedId, panelClosed]);

  const detailQuery = useQuery({
    queryKey: ['order-detail', selected?.id],
    queryFn: () => api.getOrderDetail(selected!.id),
    enabled: Boolean(session && selected),
  });

  const columns = useMemo(
    () => [
      columnHelper.accessor('id', {
        header: 'Order ID',
        cell: (info) => (
          <span className="font-display font-bold" style={{ color: 'var(--primary-700)' }}>
            {info.getValue()}
          </span>
        ),
      }),
      columnHelper.accessor('buyer_name', {
        header: 'Client',
        cell: (info) => <span className="font-semibold">{info.getValue()}</span>,
      }),
      columnHelper.accessor((o) => (isTa ? o.product_name_ta : o.product_name), {
        id: 'product',
        header: 'Product',
        cell: (info) => (
          <span className="flex items-center gap-2.5">
            <span
              className="inline-flex h-9 w-9 items-center justify-center rounded-xl"
              style={{ backgroundColor: 'var(--tile-peach)', color: 'var(--coral-500)' }}
            >
              <PackageOpen className="h-4 w-4" aria-hidden="true" />
            </span>
            <span className="font-semibold">{info.getValue()}</span>
          </span>
        ),
      }),
      columnHelper.accessor('quantity', { header: 'Quantity' }),
      columnHelper.accessor('rate_paise_per_unit', {
        header: 'Rate',
        cell: (info) => formatPaiseInr(info.getValue()),
      }),
      columnHelper.accessor('deadline', {
        header: 'Deadline',
        cell: (info) => (
          <div>
            <div>{formatDeadline(info.getValue())}</div>
            <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
              {daysLeftLabel(info.getValue())}
            </div>
          </div>
        ),
      }),
      columnHelper.accessor('status', {
        header: 'Status',
        cell: (info) => {
          const st = orderStatusKind(info.row.original);
          return <StatusChip kind={st.kind} label={st.label} />;
        },
      }),
    ],
    [isTa],
  );

  const table = useReactTable({
    data: filtered,
    columns,
    state: { sorting },
    initialState: { pagination: { pageSize: PAGE_SIZE } },
    onSortingChange: setSorting,
    getCoreRowModel: getCoreRowModel(),
    getSortedRowModel: getSortedRowModel(),
    getPaginationRowModel: getPaginationRowModel(),
  });

  if (isLoading) {
    return (
      <div className="k-page" aria-busy="true" aria-label="Loading orders">
        <div className="k-skeleton h-12 w-72" />
        <div className="k-skeleton h-24" />
        <div className="k-skeleton h-80" />
      </div>
    );
  }

  if (error) {
    return (
      <div className="k-card p-6 text-sm" style={{ color: 'var(--danger-500)' }}>
        Error loading orders: {error instanceof Error ? error.message : String(error)}
      </div>
    );
  }

  const pageCount = table.getPageCount();
  const pageIndex = table.getState().pagination.pageIndex;

  return (
    <div className="k-page">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex items-center gap-4">
          <span
            className="hidden h-14 w-14 items-center justify-center rounded-2xl sm:inline-flex"
            style={{ backgroundColor: 'var(--coral-100)', color: 'var(--coral-500)' }}
          >
            <ClipboardList className="h-7 w-7" aria-hidden="true" />
          </span>
          <div>
            <h1 className="k-h1">{t.w03.title}</h1>
            <p className="k-sub">Manage clients, track orders, and ensure timely delivery.</p>
          </div>
        </div>
        <button
          type="button"
          disabled
          title="New orders are created by voice in the Kuralvi phone app, then approved here."
          className="k-btn k-btn-coral h-11 px-6"
        >
          <Plus className="h-4 w-4" aria-hidden="true" />
          Create new order
        </button>
      </div>

      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <KpiTile tone="mint" label="Active orders" value={String(kpi.active)} icon={<PackageOpen className="h-6 w-6" aria-hidden="true" />} />
        <KpiTile tone="peach" label="Clients" value={String(kpi.clients)} icon={<Users className="h-6 w-6" aria-hidden="true" />} />
        <KpiTile tone="aqua" label="Completed" value={String(kpi.completed)} icon={<CheckCircle2 className="h-6 w-6" aria-hidden="true" />} />
        <KpiTile tone="cream" label="Revenue (finished orders)" value={formatPaiseInr(kpi.revenue)} icon={<Wallet className="h-6 w-6" aria-hidden="true" />} />
      </div>

      <div className={`grid items-start gap-4 ${selected && tab === 'orders' ? 'xl:grid-cols-[minmax(0,1fr)_440px]' : ''}`}>
        <section className="k-card overflow-hidden">
          <div className="k-tabs px-5 pt-2" role="tablist" aria-label="Orders or clients">
            {(['orders', 'clients'] as const).map((id) => (
              <button
                key={id}
                type="button"
                role="tab"
                aria-selected={tab === id}
                onClick={() => setTab(id)}
                className="k-tab capitalize"
              >
                {id}
              </button>
            ))}
          </div>

          {tab === 'orders' ? (
            <>
              <div className="flex flex-wrap items-center gap-2.5 p-4">
                <select
                  aria-label="Filter orders by status"
                  value={statusFilter}
                  onChange={(e) => setStatusFilter(e.target.value)}
                  className="k-input"
                >
                  <option value="all">{t.w03.allStatuses}</option>
                  <option value="inProgress">{t.w03.inProgress}</option>
                  <option value="completed">{t.w03.completed}</option>
                  <option value="paid">{t.w03.paid}</option>
                  <option value="draft">{t.w03.draft}</option>
                </select>
                <div className="relative min-w-[220px] flex-1">
                  <Search
                    className="pointer-events-none absolute top-1/2 left-3 h-4 w-4 -translate-y-1/2"
                    style={{ color: 'var(--text-secondary)' }}
                    aria-hidden="true"
                  />
                  <input
                    value={searchText}
                    onChange={(e) => setSearchText(e.target.value)}
                    placeholder={t.w03.searchPlaceholder}
                    aria-label="Search orders"
                    className="k-input w-full pl-9"
                  />
                </div>
              </div>

              <div className="overflow-x-auto">
                <table className="k-table">
                  <thead>
                    {table.getHeaderGroups().map((hg) => (
                      <tr key={hg.id}>
                        {hg.headers.map((header) => (
                          <th key={header.id}>
                            <button type="button" onClick={header.column.getToggleSortingHandler()} className="k-th-btn">
                              {flexRender(header.column.columnDef.header, header.getContext())}
                              <ArrowUpDown className="h-3 w-3 opacity-50" aria-hidden="true" />
                            </button>
                          </th>
                        ))}
                      </tr>
                    ))}
                  </thead>
                  <tbody>
                    {table.getRowModel().rows.map((row) => (
                      <tr
                        key={row.id}
                        data-clickable="true"
                        data-selected={selected?.id === row.original.id}
                        onClick={() => {
                          setSelectedId(row.original.id);
                          setPanelClosed(false);
                        }}
                      >
                        {row.getVisibleCells().map((cell) => (
                          <td key={cell.id}>{flexRender(cell.column.columnDef.cell, cell.getContext())}</td>
                        ))}
                      </tr>
                    ))}
                    {filtered.length === 0 && (
                      <tr>
                        <td colSpan={7} className="py-10 text-center" style={{ color: 'var(--text-secondary)' }}>
                          No matching orders found. Clear the filters to see all orders.
                        </td>
                      </tr>
                    )}
                  </tbody>
                </table>
              </div>

              <div className="flex items-center justify-between border-t px-5 py-3 text-xs" style={{ borderColor: 'var(--border)', color: 'var(--text-secondary)' }}>
                <span>
                  Showing {filtered.length === 0 ? 0 : pageIndex * PAGE_SIZE + 1}–
                  {Math.min((pageIndex + 1) * PAGE_SIZE, filtered.length)} of {filtered.length} orders
                </span>
                <div className="flex items-center gap-1.5">
                  <button type="button" aria-label="Previous page" className="k-btn k-btn-ghost k-btn-sm w-8 px-0" disabled={!table.getCanPreviousPage()} onClick={() => table.previousPage()}>
                    <ChevronLeft className="h-4 w-4" />
                  </button>
                  <span className="px-1 font-bold" style={{ color: 'var(--text-primary)' }}>
                    {pageCount === 0 ? 0 : pageIndex + 1} / {pageCount}
                  </span>
                  <button type="button" aria-label="Next page" className="k-btn k-btn-ghost k-btn-sm w-8 px-0" disabled={!table.getCanNextPage()} onClick={() => table.nextPage()}>
                    <ChevronRight className="h-4 w-4" />
                  </button>
                </div>
              </div>
            </>
          ) : (
            <div className="overflow-x-auto">
              <table className="k-table">
                <thead>
                  <tr>
                    <th>Client</th>
                    <th>Orders</th>
                    <th>Total value</th>
                    <th>Latest deadline</th>
                  </tr>
                </thead>
                <tbody>
                  {clients.map((c) => (
                    <tr key={c.name}>
                      <td className="font-semibold">{c.name}</td>
                      <td>{c.orders}</td>
                      <td className="font-display font-bold">{formatPaiseInr(c.revenuePaise)}</td>
                      <td>{formatDeadline(c.lastDeadline)}</td>
                    </tr>
                  ))}
                  {clients.length === 0 && (
                    <tr>
                      <td colSpan={4} className="py-10 text-center" style={{ color: 'var(--text-secondary)' }}>
                        No clients yet. Clients appear when the first order is created.
                      </td>
                    </tr>
                  )}
                </tbody>
              </table>
            </div>
          )}
        </section>

        {selected && tab === 'orders' && (
          <OrderPanel
            order={selected}
            detail={detailQuery.data}
            loading={detailQuery.isLoading}
            onClose={() => setPanelClosed(true)}
            onOpen={() => navigate(`/orders/${selected.id}`)}
          />
        )}
      </div>
    </div>
  );
}
