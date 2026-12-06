import { useQuery } from '@tanstack/react-query';
import {
  createColumnHelper,
  flexRender,
  getCoreRowModel,
  getSortedRowModel,
  type SortingState,
  useReactTable,
} from '@tanstack/react-table';
import {
  Activity,
  ArrowRight,
  ArrowUpDown,
  BarChart3,
  Bot,
  CalendarDays,
  CalendarRange,
  CheckCircle2,
  ChevronRight,
  Clock,
  Package,
  RefreshCw,
  Sparkles,
  Target,
  TrendingUp,
  User,
  Users,
  Wallet,
} from 'lucide-react';
import { useMemo, useState, type ReactNode } from 'react';
import { useNavigate, useOutletContext } from 'react-router-dom';
import {
  Bar,
  CartesianGrid,
  ComposedChart,
  Legend,
  Line,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import type { DashboardOrderSummaryDto, DashboardProgressRowDto } from '../api/types';
import type { ShellOutletContext } from '../components/DashboardShell';
import { KpiTile } from '../components/KpiTile';
import { StatusChip } from '../components/StatusChip';
import { useApp } from '../context/AppContext';
import { formatPaiseInr, formatTimeHms } from '../domain/money';
import { daysLeftLabel, formatDeadline, orderStatusKind, paiseToRupees } from '../domain/orderView';
import { getTranslations } from '../i18n/translations';

const columnHelper = createColumnHelper<DashboardProgressRowDto>();
const TREND_MONTHS = 6;

interface TrendPoint {
  key: string;
  label: string;
  units: number;
  revenue: number;
}

/** Bucket orders by creation month: units finished + value earned so far (integer maths). */
function buildTrend(orders: DashboardOrderSummaryDto[]): TrendPoint[] {
  if (orders.length === 0) return [];
  const buckets = new Map<string, { units: number; valuePaise: number }>();
  let latest = 0;
  for (const o of orders) {
    const d = new Date(o.created_at);
    if (Number.isNaN(d.getTime())) continue;
    latest = Math.max(latest, o.created_at);
    const key = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
    const cur = buckets.get(key) ?? { units: 0, valuePaise: 0 };
    cur.units += o.completed_units;
    cur.valuePaise += o.quantity > 0 ? Math.trunc((o.order_value_paise * o.completed_units) / o.quantity) : 0;
    buckets.set(key, cur);
  }
  const anchor = new Date(latest);
  const points: TrendPoint[] = [];
  for (let i = TREND_MONTHS - 1; i >= 0; i -= 1) {
    const d = new Date(anchor.getFullYear(), anchor.getMonth() - i, 1);
    const key = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
    const b = buckets.get(key);
    points.push({
      key,
      label: d.toLocaleDateString('en-IN', { month: 'short' }),
      units: b?.units ?? 0,
      revenue: paiseToRupees(b?.valuePaise ?? 0),
    });
  }
  return points;
}

function CardHead({
  icon,
  title,
  action,
}: {
  icon: ReactNode;
  title: string;
  action?: { label: string; onClick: () => void };
}) {
  return (
    <div className="k-card-head">
      <h2 className="k-card-title">
        {icon}
        {title}
      </h2>
      {action && (
        <button type="button" onClick={action.onClick} className="k-link">
          {action.label}
          <ArrowRight className="h-3.5 w-3.5" aria-hidden="true" />
        </button>
      )}
    </div>
  );
}

export function DashboardPage() {
  const { api, session, isOperator, locale, isOnline, pollingIntervalMs } = useApp();
  const { openAi } = useOutletContext<ShellOutletContext>();
  const t = getTranslations(locale);
  const navigate = useNavigate();
  const isTa = locale === 'ta';
  const [sorting, setSorting] = useState<SortingState>([]);

  const { data, isLoading, error, refetch, isFetching } = useQuery({
    queryKey: ['dashboard-summary'],
    queryFn: () => api.getSummary(),
    enabled: Boolean(session) && isOnline,
    refetchInterval: isOnline ? pollingIntervalMs : false,
  });

  const { data: orders = [] } = useQuery({
    queryKey: ['dashboard-orders'],
    queryFn: () => api.getOrders(),
    enabled: Boolean(session),
  });

  const { data: ledgers } = useQuery({
    queryKey: ['dashboard-ledgers'],
    queryFn: () => api.getLedgers(),
    enabled: Boolean(session) && !isOperator,
  });

  const rows = useMemo(() => data?.production_progress ?? [], [data]);
  const trend = useMemo(() => buildTrend(orders), [orders]);
  const hasTrend = trend.some((p) => p.units > 0 || p.revenue > 0);

  const dueSoon = useMemo(
    () =>
      orders
        .filter((o) => o.status !== 'paid' && o.status !== 'completed')
        .sort((a, b) => a.deadline.localeCompare(b.deadline))
        .slice(0, 4),
    [orders],
  );

  const awaitingPayout = useMemo(
    () => (ledgers?.items ?? []).filter((l) => l.payout_batch?.status !== 'done').slice(0, 4),
    [ledgers],
  );

  const totals = useMemo(() => {
    const assigned = rows.reduce((sum, r) => sum + r.assigned_units, 0);
    const done = rows.reduce((sum, r) => sum + r.completed_units, 0);
    const members = new Set(rows.map((r) => r.member_id)).size;
    const behind = rows.filter((r) => r.risk !== 'on_track').length;
    const slowest = rows.reduce<number | null>(
      (max, r) => (r.eta_days !== null && (max === null || r.eta_days > max) ? r.eta_days : max),
      null,
    );
    const pct = assigned > 0 ? Math.min(100, Math.round((done * 100) / assigned)) : 0;
    return { assigned, done, members, behind, slowest, pct };
  }, [rows]);

  const columns = useMemo(
    () => [
      columnHelper.accessor((r) => (isTa ? r.display_name_ta : r.display_name), {
        id: 'member',
        header: 'Member',
        cell: (info) => {
          const r = info.row.original;
          return (
            <div>
              <div className="font-semibold" style={{ color: 'var(--text-primary)' }}>
                {isTa ? r.display_name_ta : r.display_name}
              </div>
              <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                {r.product_name}
              </div>
            </div>
          );
        },
      }),
      columnHelper.accessor('completed_units', {
        header: 'Done / Assigned',
        cell: (info) => {
          const r = info.row.original;
          const pct = r.assigned_units > 0 ? Math.min(100, Math.round((r.completed_units * 100) / r.assigned_units)) : 0;
          return (
            <div className="flex min-w-[140px] items-center gap-3">
              <span className="font-display w-16 text-sm font-bold">
                {r.completed_units} / {r.assigned_units}
              </span>
              <div className="k-progress flex-1">
                <span style={{ width: `${pct}%` }} />
              </div>
            </div>
          );
        },
      }),
      columnHelper.accessor((r) => r.eta_days ?? 999, {
        id: 'eta',
        header: 'Forecast ETA',
        cell: (info) => {
          const r = info.row.original;
          return <span>{r.eta_days === null ? '—' : `${r.eta_days}d (due ${r.days_remaining}d)`}</span>;
        },
      }),
      columnHelper.accessor('risk', {
        header: 'Status',
        cell: (info) => <StatusChip kind={info.getValue() === 'on_track' ? 'onTrack' : 'behind'} />,
      }),
    ],
    [isTa],
  );

  const table = useReactTable({
    data: rows,
    columns,
    state: { sorting },
    onSortingChange: setSorting,
    getCoreRowModel: getCoreRowModel(),
    getSortedRowModel: getSortedRowModel(),
  });

  if (isLoading && !data) {
    return (
      <div className="k-page" aria-busy="true" aria-label="Loading dashboard summary">
        <div className="k-skeleton h-12 w-72" />
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
          {[0, 1, 2, 3].map((i) => (
            <div key={i} className="k-skeleton h-28" />
          ))}
        </div>
        <div className="k-skeleton h-72" />
      </div>
    );
  }

  if (error && !data) {
    return (
      <div className="k-card mx-auto max-w-md p-6 text-center">
        <p className="text-sm" style={{ color: 'var(--text-primary)' }}>
          Unable to load dashboard: {error instanceof Error ? error.message : String(error)}
        </p>
        <button type="button" onClick={() => void refetch()} className="k-btn k-btn-primary mt-4">
          Retry
        </button>
      </div>
    );
  }

  const kpis = data?.kpis;
  const firstName = (session?.displayName ?? '').replace(/\(.*?\)/g, '').trim().split(/\s+/)[0] ?? '';
  const todayLabel = new Date().toLocaleDateString('en-IN', {
    weekday: 'short',
    day: '2-digit',
    month: 'short',
    year: 'numeric',
  });

  const aiLine =
    rows.length === 0
      ? 'No active assignments yet. Create an order to get a forecast.'
      : totals.behind > 0
        ? `${totals.behind} of ${rows.length} assignments are behind. Ask for a reassignment plan.`
        : totals.slowest !== null
          ? `Everyone is on pace. The slowest assignment finishes in about ${totals.slowest} days.`
          : 'Everyone is on pace.';

  return (
    <div className="k-page">
      <div className="flex flex-wrap items-end justify-between gap-3">
        <div>
          <h1 className="k-h1">
            {t.w02.title}, {firstName || (isTa ? 'தலைவர்' : 'Leader')}!
          </h1>
          <p className="k-sub">
            Here&apos;s how <strong style={{ color: 'var(--text-primary)' }}>{data?.group.name ?? 'your group'}</strong> is
            doing today.
          </p>
        </div>
        <div className="flex items-center gap-2">
          <span className="k-btn k-btn-ghost pointer-events-none">
            <CalendarDays className="h-4 w-4" aria-hidden="true" />
            {todayLabel}
          </span>
          <button
            type="button"
            onClick={() => void refetch()}
            disabled={!isOnline || isFetching}
            title={t.w02.refreshLabel}
            aria-label={t.w02.refreshLabel}
            className="k-btn k-btn-ghost w-10 px-0"
          >
            <RefreshCw className={`h-4 w-4 ${isFetching ? 'animate-spin' : ''}`} aria-hidden="true" />
          </button>
        </div>
      </div>

      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <KpiTile
          data-testid="w02-kpi-active-orders"
          tone="mint"
          label={t.w02.kpiActiveOrders}
          value={String(kpis?.active_orders_count ?? 0)}
          subline={`${totals.members} members working`}
          icon={<Package className="h-6 w-6" aria-hidden="true" />}
          onClick={() => navigate('/orders')}
        />
        <KpiTile
          data-testid="w02-kpi-progress"
          tone="aqua"
          label={t.w02.kpiProgress}
          value={`${kpis?.group_progress_pct ?? 0}%`}
          subline={`${totals.done} of ${totals.assigned} units done`}
          icon={<TrendingUp className="h-6 w-6" aria-hidden="true" />}
          onClick={() => navigate('/orders')}
        />
        <KpiTile
          data-testid="w02-kpi-pending"
          tone="peach"
          label={t.w02.kpiPending}
          value={formatPaiseInr(kpis?.pending_payments_paise ?? 0)}
          valueColor="var(--money-pending)"
          subline="Waiting for group approval"
          icon={<Wallet className="h-6 w-6" aria-hidden="true" />}
          onClick={isOperator ? undefined : () => navigate('/approvals')}
        />
        <KpiTile
          data-testid="w02-kpi-earnings"
          tone="cream"
          label={t.w02.kpiEarnings}
          value={formatPaiseInr(kpis?.total_earnings_month_paise ?? 0)}
          subline={`${orders.length} orders on record`}
          icon={<BarChart3 className="h-6 w-6" aria-hidden="true" />}
          onClick={isOperator ? undefined : () => navigate('/finance')}
        />
      </div>

      <div className="grid grid-cols-1 gap-4 xl:grid-cols-[minmax(0,1fr)_340px]">
        <section className="k-card pb-4" aria-label="Production and revenue trend">
          <CardHead
            icon={<BarChart3 className="h-5 w-5" aria-hidden="true" />}
            title="Production & revenue trend"
            action={{ label: 'Analytics', onClick: () => navigate('/reports') }}
          />
          <div className="mt-2 h-64 px-2">
            {hasTrend ? (
              <ResponsiveContainer width="100%" height="100%">
                <ComposedChart data={trend} margin={{ top: 12, right: 8, left: 0, bottom: 0 }}>
                  <CartesianGrid vertical={false} stroke="#efe9de" />
                  <XAxis dataKey="label" tickLine={false} axisLine={false} tick={{ fontSize: 12 }} />
                  <YAxis yAxisId="u" tickLine={false} axisLine={false} tick={{ fontSize: 12 }} width={44} />
                  <YAxis
                    yAxisId="r"
                    orientation="right"
                    tickLine={false}
                    axisLine={false}
                    tick={{ fontSize: 12 }}
                    width={64}
                    tickFormatter={(v: number) => formatPaiseInr(v * 100)}
                  />
                  <Tooltip
                    formatter={(v, name) =>
                      name === 'Revenue earned' ? formatPaiseInr(Number(v) * 100) : `${v} units`
                    }
                  />
                  <Legend iconType="circle" />
                  <Bar yAxisId="u" dataKey="units" name="Units finished" fill="#2e8a63" radius={[8, 8, 0, 0]} maxBarSize={44} />
                  <Line
                    yAxisId="r"
                    dataKey="revenue"
                    name="Revenue earned"
                    stroke="#ee5f57"
                    strokeWidth={2.5}
                    dot={{ r: 4, fill: '#fff', stroke: '#ee5f57', strokeWidth: 2 }}
                  />
                </ComposedChart>
              </ResponsiveContainer>
            ) : (
              <div className="flex h-full flex-col items-center justify-center gap-2 text-center text-sm" style={{ color: 'var(--text-secondary)' }}>
                <BarChart3 className="h-8 w-8 opacity-40" aria-hidden="true" />
                No finished units yet. The trend appears after the first progress report.
              </div>
            )}
          </div>
        </section>

        <div className="flex flex-col gap-4">
          <section className="k-card p-5">
            <h2 className="k-card-title">
              <Target className="h-5 w-5" aria-hidden="true" />
              Team goal
            </h2>
            <div className="font-display mt-2 text-3xl font-bold">{totals.assigned.toLocaleString('en-IN')} units</div>
            <div className="k-progress k-progress-lg mt-3">
              <span style={{ width: `${totals.pct}%` }} />
            </div>
            <div className="mt-2 text-sm" style={{ color: 'var(--text-secondary)' }}>
              {totals.done.toLocaleString('en-IN')} / {totals.assigned.toLocaleString('en-IN')} units ({totals.pct}%)
            </div>
          </section>

          <button
            type="button"
            onClick={openAi}
            className="k-card flex items-start gap-3 p-5 text-left transition-colors hover:bg-[#f2faf6]"
            style={{ backgroundColor: 'var(--tile-mint)' }}
          >
            <Sparkles className="mt-0.5 h-5 w-5 shrink-0" style={{ color: 'var(--primary-600)' }} aria-hidden="true" />
            <span className="flex-1">
              <span className="block text-base font-bold">AI Coordinator</span>
              <span className="mt-1 block text-sm" style={{ color: 'var(--text-secondary)' }}>
                {aiLine}
              </span>
            </span>
            <ChevronRight className="mt-1 h-5 w-5 shrink-0 opacity-60" aria-hidden="true" />
          </button>
        </div>
      </div>

      <div className="grid grid-cols-1 gap-4 xl:grid-cols-3">
        <section className="k-card pb-2" aria-label="Orders due soon">
          <CardHead
            icon={<CalendarRange className="h-5 w-5" aria-hidden="true" />}
            title="Orders due soon"
            action={{ label: 'View all', onClick: () => navigate('/orders') }}
          />
          <div className="mt-3 overflow-x-auto">
            <table className="k-table">
              <thead>
                <tr>
                  <th>Client &amp; order</th>
                  <th>Qty</th>
                  <th>Deadline</th>
                  <th>Status</th>
                </tr>
              </thead>
              <tbody>
                {dueSoon.map((o) => {
                  const st = orderStatusKind(o);
                  return (
                    <tr key={o.id} data-clickable="true" onClick={() => navigate(`/orders/${o.id}`)}>
                      <td>
                        <div className="font-semibold">{o.buyer_name}</div>
                        <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                          {isTa ? o.product_name_ta : o.product_name}
                        </div>
                      </td>
                      <td>{o.quantity}</td>
                      <td>
                        <div>{formatDeadline(o.deadline)}</div>
                        <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                          {daysLeftLabel(o.deadline)}
                        </div>
                      </td>
                      <td>
                        <StatusChip kind={st.kind} label={st.label} />
                      </td>
                    </tr>
                  );
                })}
                {dueSoon.length === 0 && (
                  <tr>
                    <td colSpan={4} className="py-8 text-center" style={{ color: 'var(--text-secondary)' }}>
                      No open orders. Create one from the Clients &amp; Orders page.
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        </section>

        <section className="k-card pb-2" aria-label="Pending payments">
          <CardHead
            icon={<Wallet className="h-5 w-5" aria-hidden="true" />}
            title="Pending payments"
            action={isOperator ? undefined : { label: 'View all', onClick: () => navigate('/finance') }}
          />
          <div className="mt-3 overflow-x-auto">
            <table className="k-table">
              <thead>
                <tr>
                  <th>For order</th>
                  <th>Amount</th>
                  <th>Action</th>
                </tr>
              </thead>
              <tbody>
                {awaitingPayout.map((l) => (
                  <tr key={l.ledger_id}>
                    <td>
                      <div className="font-semibold">{l.product_name}</div>
                      <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                        {l.quorum.allowed ? 'Approved by group' : `Missing: ${l.quorum.missing.join(', ') || 'checks'}`}
                      </div>
                    </td>
                    <td className="font-display font-bold">{formatPaiseInr(l.total_net_paise)}</td>
                    <td>
                      <button
                        type="button"
                        className="k-btn k-btn-primary k-btn-sm"
                        onClick={() => navigate(l.quorum.allowed ? '/approvals' : `/finance/${l.ledger_id}`)}
                      >
                        {l.quorum.allowed ? 'Pay now' : 'Review'}
                      </button>
                    </td>
                  </tr>
                ))}
                {awaitingPayout.length === 0 && (
                  <tr>
                    <td colSpan={3} className="py-8 text-center" style={{ color: 'var(--text-secondary)' }}>
                      {isOperator ? 'Payments are managed by the leader.' : 'Nothing waiting. Every ledger is paid.'}
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        </section>

        <section className="k-card pb-3" aria-label="Recent activity">
          <CardHead
            icon={<Activity className="h-5 w-5" aria-hidden="true" />}
            title={t.w02.recentActivity}
            action={{ label: 'View all', onClick: () => navigate('/audit') }}
          />
          {(data?.recent_activity ?? []).length === 0 ? (
            <p className="px-5 py-8 text-center text-sm" style={{ color: 'var(--text-secondary)' }}>
              {t.w02.noAudit}
            </p>
          ) : (
            <ul className="mt-3 space-y-1 px-3">
              {data!.recent_activity.slice(0, 5).map((act) => (
                <li key={act.id} className="flex items-start gap-3 rounded-xl px-2 py-2.5">
                  <span
                    className="mt-0.5 inline-flex h-8 w-8 shrink-0 items-center justify-center rounded-full"
                    style={{ backgroundColor: 'var(--primary-50)', color: 'var(--primary-600)' }}
                  >
                    {act.actor_kind === 'agent' ? (
                      <Bot className="h-4 w-4" aria-hidden="true" />
                    ) : (
                      <CheckCircle2 className="h-4 w-4" aria-hidden="true" />
                    )}
                  </span>
                  <div className="min-w-0 flex-1">
                    <div className="truncate text-sm font-semibold">
                      {act.actor_name} · {act.action}
                    </div>
                    <div className="truncate text-xs" style={{ color: 'var(--text-secondary)' }}>
                      {act.entity} {act.entity_id} · {formatTimeHms(act.at)}
                    </div>
                  </div>
                </li>
              ))}
            </ul>
          )}
        </section>
      </div>

      <section className="k-card overflow-hidden">
        <div className="flex items-center justify-between pr-5">
          <CardHead icon={<Users className="h-5 w-5" aria-hidden="true" />} title={t.w02.productionTitle} />
          <span className="mt-4 text-xs" style={{ color: 'var(--text-secondary)' }}>
            {rows.length} assignments
          </span>
        </div>
        <div className="mt-3 max-h-96 overflow-auto">
          <table className="k-table">
            <thead className="sticky top-0 z-10">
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
                <tr key={row.id} data-clickable="true" onClick={() => navigate(`/orders/${row.original.order_id}`)}>
                  {row.getVisibleCells().map((cell) => (
                    <td key={cell.id}>{flexRender(cell.column.columnDef.cell, cell.getContext())}</td>
                  ))}
                </tr>
              ))}
              {rows.length === 0 && (
                <tr>
                  <td colSpan={4} className="py-8 text-center" style={{ color: 'var(--text-secondary)' }}>
                    No active production assignments.
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </section>

      {(data?.agent_inbox ?? []).length > 0 && (
        <section className="k-card p-5" aria-label={t.w02.agentInbox}>
          <h2 className="k-card-title mb-3">
            <Bot className="h-5 w-5" aria-hidden="true" />
            {t.w02.agentInbox}
          </h2>
          <ul className="grid gap-2.5 md:grid-cols-2">
            {data!.agent_inbox.map((prop) => (
              <li
                key={prop.id}
                className="flex items-center justify-between gap-3 rounded-xl border p-3"
                style={{ backgroundColor: 'var(--primary-50)', borderColor: 'var(--border)' }}
              >
                <div className="min-w-0">
                  <div className="text-sm font-semibold">{isTa ? prop.reason_ta : prop.reason_en}</div>
                  <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                    {prop.kind} · Suggested by Kuralvi ({prop.status})
                  </div>
                </div>
                {prop.order_id && (
                  <button
                    type="button"
                    onClick={() => navigate(`/orders/${prop.order_id}`)}
                    className="k-btn k-btn-ghost k-btn-sm shrink-0"
                  >
                    <Clock className="h-3.5 w-3.5" aria-hidden="true" />
                    Inspect
                  </button>
                )}
              </li>
            ))}
          </ul>
        </section>
      )}

      <p className="flex items-center gap-2 text-xs" style={{ color: 'var(--text-secondary)' }}>
        <User className="h-3.5 w-3.5" aria-hidden="true" />
        Data as of {formatTimeHms(data?.last_synced_at_ms)}. Updates every {Math.round(pollingIntervalMs / 1000)} seconds.
      </p>
    </div>
  );
}
