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
  ArrowUpDown,
  Bot,
  Clock,
  ClipboardCheck,
  ListOrdered,
  Package,
  RefreshCw,
  ShieldCheck,
  TrendingUp,
  User,
  Wallet,
} from 'lucide-react';
import { useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import type { DashboardProgressRowDto } from '../api/types';
import { KpiTile } from '../components/KpiTile';
import { StatusChip } from '../components/StatusChip';
import { useApp } from '../context/AppContext';
import { formatPaiseInr, formatTimeHms } from '../domain/money';
import { getTranslations } from '../i18n/translations';

const columnHelper = createColumnHelper<DashboardProgressRowDto>();

export function DashboardPage() {
  const { api, session, isOperator, locale, isOnline, pollingIntervalMs } = useApp();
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

  const rows = useMemo(() => data?.production_progress ?? [], [data]);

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
          const pct =
            r.assigned_units > 0
              ? Math.min(100, Math.round((r.completed_units / r.assigned_units) * 100))
              : 0;
          return (
            <div className="flex flex-col items-end gap-1">
              <span className="font-display text-sm font-bold">
                {r.completed_units} / {r.assigned_units}
              </span>
              <div
                className="h-2 w-24 overflow-hidden rounded-full"
                style={{ backgroundColor: 'var(--primary-100)' }}
              >
                <div
                  className="h-full rounded-full"
                  style={{
                    width: `${pct}%`,
                    backgroundColor: 'var(--primary-500)',
                  }}
                />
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
          return (
            <span className="text-sm">
              {r.eta_days === null ? '—' : `${r.eta_days}d (due ${r.days_remaining}d)`}
            </span>
          );
        },
      }),
      columnHelper.accessor('risk', {
        header: 'Status',
        cell: (info) => (
          <StatusChip
            kind={info.getValue() === 'on_track' ? 'onTrack' : 'behind'}
          />
        ),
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
      <div className="flex h-64 items-center justify-center text-sm" style={{ color: 'var(--text-secondary)' }}>
        Loading dashboard summary…
      </div>
    );
  }

  if (error && !data) {
    return (
      <div className="kuralvi-card mx-auto max-w-md p-6 text-center">
        <p className="text-sm" style={{ color: 'var(--text-primary)' }}>
          Unable to load dashboard: {error instanceof Error ? error.message : String(error)}
        </p>
        <button
          type="button"
          onClick={() => void refetch()}
          className="mt-4 rounded-full px-5 py-2 text-xs font-bold text-white"
          style={{ backgroundColor: 'var(--primary-500)' }}
        >
          Retry
        </button>
      </div>
    );
  }

  const kpis = data?.kpis;

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-bold" style={{ color: 'var(--text-primary)' }}>
            {t.w02.title}
          </h1>
          <p className="text-xs" style={{ color: 'var(--text-secondary)' }}>
            {data?.group.name ?? 'Mullai SHG'} · {data?.group.village ?? ''}
          </p>
        </div>

        <button
          type="button"
          onClick={() => void refetch()}
          disabled={!isOnline || isFetching}
          className="inline-flex items-center gap-1.5 rounded-full border bg-white px-4 py-2 text-xs font-semibold transition-colors hover:bg-[#EEF7F2] disabled:opacity-50"
          style={{ borderColor: 'var(--border)', color: 'var(--primary-700)' }}
        >
          <RefreshCw
            className={`h-3.5 w-3.5 ${isFetching ? 'animate-spin' : ''}`}
            aria-hidden="true"
          />
          <span>{t.w02.refreshLabel}</span>
        </button>
      </div>

      {/* 4 Pastel KPI Tiles */}
      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <KpiTile
          data-testid="w02-kpi-active-orders"
          tone="mint"
          label={t.w02.kpiActiveOrders}
          value={String(kpis?.active_orders_count ?? 0)}
          icon={<Package className="h-4 w-4" aria-hidden="true" />}
          onClick={() => navigate('/orders')}
        />
        <KpiTile
          data-testid="w02-kpi-progress"
          tone="aqua"
          label={t.w02.kpiProgress}
          value={`${kpis?.group_progress_pct ?? 0}%`}
          icon={<TrendingUp className="h-4 w-4" aria-hidden="true" />}
          onClick={() => navigate('/orders')}
        />
        <KpiTile
          data-testid="w02-kpi-earnings"
          tone="cream"
          label={t.w02.kpiEarnings}
          value={formatPaiseInr(kpis?.total_earnings_month_paise ?? 0)}
          icon={<Wallet className="h-4 w-4" aria-hidden="true" />}
          onClick={isOperator ? undefined : () => navigate('/finance')}
        />
        <KpiTile
          data-testid="w02-kpi-pending"
          tone="peach"
          label={t.w02.kpiPending}
          value={formatPaiseInr(kpis?.pending_payments_paise ?? 0)}
          valueColor="var(--money-pending)"
          icon={<Clock className="h-4 w-4" aria-hidden="true" />}
          onClick={isOperator ? undefined : () => navigate('/approvals')}
        />
      </div>

      {/* Quick Action Buttons */}
      <div className="flex flex-wrap gap-2">
        <button
          type="button"
          onClick={() => navigate('/orders')}
          className="inline-flex items-center gap-2 rounded-full px-4 py-2 text-xs font-bold text-white"
          style={{ backgroundColor: 'var(--primary-500)' }}
        >
          <ListOrdered className="h-4 w-4" aria-hidden="true" />
          <span>View Orders</span>
        </button>
        {!isOperator && (
          <button
            type="button"
            onClick={() => navigate('/finance')}
            className="inline-flex items-center gap-2 rounded-full border bg-white px-4 py-2 text-xs font-bold hover:bg-[#EEF7F2]"
            style={{ borderColor: 'var(--border)', color: 'var(--primary-700)' }}
          >
            <ShieldCheck className="h-4 w-4" aria-hidden="true" />
            <span>Finance &amp; Verify</span>
          </button>
        )}
        {!isOperator && (
          <button
            type="button"
            onClick={() => navigate('/approvals')}
            className="inline-flex items-center gap-2 rounded-full border bg-white px-4 py-2 text-xs font-bold hover:bg-[#EEF7F2]"
            style={{ borderColor: 'var(--border)', color: 'var(--primary-700)' }}
          >
            <ClipboardCheck className="h-4 w-4" aria-hidden="true" />
            <span>Quorum &amp; Payout</span>
          </button>
        )}
        <button
          type="button"
          onClick={() => navigate('/reports')}
          className="inline-flex items-center gap-2 rounded-full border bg-white px-4 py-2 text-xs font-bold hover:bg-[#EEF7F2]"
          style={{ borderColor: 'var(--border)', color: 'var(--primary-700)' }}
        >
          <span>Group Summary</span>
        </button>
      </div>

      {/* Production Progress & Forecast Table */}
      <section className="kuralvi-card overflow-hidden">
        <div
          className="flex items-center justify-between border-b px-5 py-3.5"
          style={{ borderColor: 'var(--border)' }}
        >
          <h2 className="text-base font-bold" style={{ color: 'var(--text-primary)' }}>
            {t.w02.productionTitle}
          </h2>
          <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>
            {rows.length} assignments
          </span>
        </div>
        <div className="max-h-96 overflow-auto">
          <table className="w-full border-collapse text-left text-sm">
            <thead
              className="sticky top-0 z-10 text-xs font-bold"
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
                  onClick={() => navigate(`/orders/${row.original.order_id}`)}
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
              {rows.length === 0 && (
                <tr>
                  <td
                    colSpan={4}
                    className="px-4 py-8 text-center text-sm"
                    style={{ color: 'var(--text-secondary)' }}
                  >
                    No active production assignments.
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </section>

      {/* Two-column Agent Inbox + Recent Activity */}
      <div className="grid grid-cols-1 gap-4 lg:grid-cols-2">
        <section className="kuralvi-card p-5">
          <h2 className="mb-3 text-base font-bold" style={{ color: 'var(--text-primary)' }}>
            {t.w02.agentInbox}
          </h2>
          {(data?.agent_inbox ?? []).length === 0 ? (
            <p className="text-xs" style={{ color: 'var(--text-secondary)' }}>
              {t.w02.noProposals}
            </p>
          ) : (
            <ul className="space-y-2.5">
              {data!.agent_inbox.map((prop) => (
                <li
                  key={prop.id}
                  className="flex items-center justify-between gap-3 rounded-xl border p-3"
                  style={{
                    backgroundColor: 'var(--primary-50)',
                    borderColor: 'var(--border)',
                  }}
                >
                  <div>
                    <div className="text-sm font-semibold" style={{ color: 'var(--text-primary)' }}>
                      {isTa ? prop.reason_ta : prop.reason_en}
                    </div>
                    <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                      {prop.kind} · Suggested by Kuralvi ({prop.status})
                    </div>
                  </div>
                  {prop.order_id && (
                    <button
                      type="button"
                      onClick={() => navigate(`/orders/${prop.order_id}`)}
                      className="shrink-0 rounded-full border bg-white px-3 py-1.5 text-xs font-bold hover:bg-[#EEF7F2]"
                      style={{
                        borderColor: 'var(--primary-500)',
                        color: 'var(--primary-700)',
                      }}
                    >
                      Inspect
                    </button>
                  )}
                </li>
              ))}
            </ul>
          )}
        </section>

        <section className="kuralvi-card p-5">
          <div className="mb-3 flex items-center justify-between">
            <h2 className="text-base font-bold" style={{ color: 'var(--text-primary)' }}>
              {t.w02.recentActivity}
            </h2>
            <button
              type="button"
              onClick={() => navigate('/audit')}
              className="text-xs font-bold hover:underline"
              style={{ color: 'var(--primary-600)' }}
            >
              {t.w02.fullAudit}
            </button>
          </div>
          {(data?.recent_activity ?? []).length === 0 ? (
            <p className="text-xs" style={{ color: 'var(--text-secondary)' }}>
              {t.w02.noAudit}
            </p>
          ) : (
            <ul className="divide-y" style={{ borderColor: 'var(--border)' }}>
              {data!.recent_activity.slice(0, 6).map((act) => (
                <li key={act.id} className="flex items-start gap-3 py-2.5">
                  <span
                    className="mt-0.5 inline-flex h-7 w-7 shrink-0 items-center justify-center rounded-full"
                    style={{
                      backgroundColor: 'var(--primary-50)',
                      color: 'var(--primary-600)',
                    }}
                  >
                    {act.actor_kind === 'agent' ? (
                      <Bot className="h-3.5 w-3.5" aria-hidden="true" />
                    ) : (
                      <User className="h-3.5 w-3.5" aria-hidden="true" />
                    )}
                  </span>
                  <div className="min-w-0 flex-1">
                    <div className="truncate text-sm font-medium" style={{ color: 'var(--text-primary)' }}>
                      {act.action} · {act.entity} {act.entity_id}
                    </div>
                    <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                      {act.actor_name} ({act.actor_kind}) · {formatTimeHms(act.at)}
                    </div>
                  </div>
                </li>
              ))}
            </ul>
          )}
        </section>
      </div>
    </div>
  );
}
