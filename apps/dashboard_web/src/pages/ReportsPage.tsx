import { useQueries, useQuery } from '@tanstack/react-query';
import { BarChart3, Boxes, Check, CheckCircle2, Copy, Download, FileText, Gauge, Package, Users, Wallet } from 'lucide-react';
import { useMemo, useState } from 'react';
import {
  Area,
  AreaChart,
  Bar,
  BarChart,
  CartesianGrid,
  Legend,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import type { DashboardOrderDetailDto } from '../api/types';
import { KpiTile } from '../components/KpiTile';
import { MemberAvatar } from '../components/MemberAvatar';
import { useApp } from '../context/AppContext';
import { formatPaiseInr } from '../domain/money';
import { daysUntil, paiseToRupees } from '../domain/orderView';
import { getTranslations } from '../i18n/translations';

const MS_PER_DAY = 86_400_000;
const SERIES_COLORS = ['#2e8a63', '#ee5f57', '#f4b942', '#7c5cd6', '#2f9bb0', '#a8b3ad'];
type Period = '7' | '30' | '90' | 'all';

interface DayPoint {
  date: string;
  orderId: string;
  units: number;
  valuePaise: number;
}

function toMs(date: string): number {
  return Date.parse(`${date}T00:00:00Z`);
}

function weekStart(date: string): string {
  const ms = toMs(date);
  const dow = (new Date(ms).getUTCDay() + 6) % 7;
  return new Date(ms - dow * MS_PER_DAY).toISOString().slice(0, 10);
}

function pctChange(now: number, before: number): string | undefined {
  if (before <= 0) return undefined;
  const p = Math.round(((now - before) * 100) / before);
  return `${p >= 0 ? '+' : ''}${p}%`;
}

export function ReportsPage() {
  const { api, locale, session } = useApp();
  const t = getTranslations(locale);
  const [copied, setCopied] = useState(false);
  const [period, setPeriod] = useState<Period>('30');

  const { data: orders = [] } = useQuery({
    queryKey: ['dashboard-orders'],
    queryFn: () => api.getOrders(),
    enabled: Boolean(session),
  });
  const { data: members = [] } = useQuery({
    queryKey: ['dashboard-members'],
    queryFn: () => api.getMembers(),
    enabled: Boolean(session),
  });

  const detailQueries = useQueries({
    queries: orders.map((o) => ({
      queryKey: ['order-detail', o.id],
      queryFn: () => api.getOrderDetail(o.id),
      enabled: Boolean(session),
    })),
  });
  const details = detailQueries.map((q) => q.data).filter((d): d is DashboardOrderDetailDto => Boolean(d));
  const detailKey = detailQueries.map((q) => q.dataUpdatedAt).join('|');

  const days = useMemo<DayPoint[]>(
    () =>
      details.flatMap((d) =>
        d.daily_progress.map((p) => ({
          date: p.work_date,
          orderId: d.order.id,
          units: p.daily_units,
          valuePaise:
            d.order.quantity > 0 ? Math.trunc((p.daily_units * d.order.order_value_paise) / d.order.quantity) : 0,
        })),
      ),
    // details is derived from detailQueries; dataUpdatedAt changes whenever it does.
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [detailKey],
  );

  const productOf = useMemo(() => new Map(orders.map((o) => [o.id, o.product_name])), [orders]);
  const products = useMemo(() => [...new Set(orders.map((o) => o.product_name))], [orders]);

  const windowed = useMemo(() => {
    if (days.length === 0) return { cur: [] as DayPoint[], prev: [] as DayPoint[] };
    const latest = Math.max(...days.map((d) => toMs(d.date)));
    if (period === 'all') return { cur: days, prev: [] as DayPoint[] };
    const span = Number(period) * MS_PER_DAY;
    return {
      cur: days.filter((d) => toMs(d.date) > latest - span),
      prev: days.filter((d) => toMs(d.date) <= latest - span && toMs(d.date) > latest - 2 * span),
    };
  }, [days, period]);

  const sums = (pts: DayPoint[]) => ({
    units: pts.reduce((s, p) => s + p.units, 0),
    valuePaise: pts.reduce((s, p) => s + p.valuePaise, 0),
  });
  const cur = sums(windowed.cur);
  const prev = sums(windowed.prev);

  const revenueSeries = useMemo(() => {
    const byDate = new Map<string, Record<string, number>>();
    for (const p of windowed.cur) {
      const row = byDate.get(p.date) ?? {};
      const key = productOf.get(p.orderId) ?? p.orderId;
      row[key] = (row[key] ?? 0) + paiseToRupees(p.valuePaise);
      byDate.set(p.date, row);
    }
    return [...byDate.entries()].sort(([a], [b]) => a.localeCompare(b)).map(([date, row]) => ({ date, ...row }));
  }, [windowed.cur, productOf]);

  const weeklySeries = useMemo(() => {
    const byWeek = new Map<string, Record<string, number>>();
    for (const p of windowed.cur) {
      const wk = weekStart(p.date);
      const row = byWeek.get(wk) ?? {};
      const key = productOf.get(p.orderId) ?? p.orderId;
      row[key] = (row[key] ?? 0) + p.units;
      byWeek.set(wk, row);
    }
    return [...byWeek.entries()]
      .sort(([a], [b]) => a.localeCompare(b))
      .map(([wk, row]) => ({
        week: new Date(toMs(wk)).toLocaleDateString('en-IN', { day: '2-digit', month: 'short', timeZone: 'UTC' }),
        ...row,
      }));
  }, [windowed.cur, productOf]);

  const fulfilment = useMemo(() => {
    const done = orders.filter((o) => o.status === 'completed' || o.status === 'paid').length;
    const open = orders.filter((o) => o.status !== 'completed' && o.status !== 'paid');
    const overdue = open.filter((o) => (daysUntil(o.deadline) ?? 0) < 0).length;
    const onTimePct = done + overdue > 0 ? Math.round((done * 100) / (done + overdue)) : 100;
    return { done, inProgress: open.length - overdue, overdue, onTimePct };
  }, [orders]);

  const memberEarningsPaise = members.reduce((s, m) => s + m.total_earned_paise, 0);
  const leaderboard = useMemo(
    () => [...members].sort((a, b) => b.total_earned_paise - a.total_earned_paise).slice(0, 8),
    [members],
  );

  const csvLines = useMemo(() => {
    const header = 'order_id,product,quantity,completed,value_inr,deadline,status';
    const rows = orders.map(
      (o) =>
        `${o.id},${o.product_name},${o.quantity},${o.completed_units},${Math.trunc(o.order_value_paise / 100)},${o.deadline},${o.status}`,
    );
    return [header, ...rows].join('\n');
  }, [orders]);

  async function handleCopy() {
    try {
      await navigator.clipboard?.writeText(csvLines);
      setCopied(true);
      globalThis.setTimeout(() => setCopied(false), 2000);
    } catch {
      setCopied(true);
    }
  }

  function handleDownload() {
    const blob = new Blob([csvLines], { type: 'text/csv;charset=utf-8' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'kuralvi_orders_report.csv';
    a.click();
    URL.revokeObjectURL(url);
  }

  const color = (i: number) => SERIES_COLORS[i % SERIES_COLORS.length];

  return (
    <div className="k-page">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex items-center gap-4">
          <span
            className="hidden h-14 w-14 items-center justify-center rounded-2xl sm:inline-flex"
            style={{ backgroundColor: 'var(--tile-mint)', color: 'var(--primary-600)' }}
          >
            <BarChart3 className="h-7 w-7" aria-hidden="true" />
          </span>
          <div>
            <h1 className="k-h1">{t.w08.title}</h1>
            <p className="k-sub">Business performance, production and member contributions.</p>
          </div>
        </div>
        <div className="flex flex-wrap items-center gap-2">
          <select
            aria-label="Report period"
            value={period}
            onChange={(e) => setPeriod(e.target.value as Period)}
            className="k-input h-11"
          >
            <option value="7">Last 7 days of reports</option>
            <option value="30">Last 30 days of reports</option>
            <option value="90">Last 90 days of reports</option>
            <option value="all">All time</option>
          </select>
          <button type="button" onClick={() => void handleCopy()} className="k-btn k-btn-primary h-11">
            {copied ? <Check className="h-4 w-4" aria-hidden="true" /> : <Copy className="h-4 w-4" aria-hidden="true" />}
            {copied ? t.w08.copied : t.w08.copyCsv}
          </button>
          <button type="button" onClick={handleDownload} className="k-btn k-btn-ghost h-11">
            <Download className="h-4 w-4" aria-hidden="true" />
            {t.w08.downloadCsv}
          </button>
        </div>
      </div>

      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <KpiTile tone="mint" label="Revenue earned" value={formatPaiseInr(cur.valuePaise)} delta={pctChange(cur.valuePaise, prev.valuePaise)} subline={prev.valuePaise > 0 ? 'vs previous period' : undefined} icon={<Wallet className="h-6 w-6" aria-hidden="true" />} />
        <KpiTile tone="blush" label="Units completed" value={cur.units.toLocaleString('en-IN')} delta={pctChange(cur.units, prev.units)} subline={prev.units > 0 ? 'vs previous period' : undefined} icon={<Package className="h-6 w-6" aria-hidden="true" />} />
        <KpiTile tone="cream" label="Orders fulfilled" value={`${fulfilment.done} of ${orders.length}`} subline={orders.length > 0 ? `${Math.round((fulfilment.done * 100) / orders.length)}% done` : undefined} icon={<CheckCircle2 className="h-6 w-6" aria-hidden="true" />} />
        <KpiTile tone="aqua" label="Member earnings (total)" value={formatPaiseInr(memberEarningsPaise)} subline={`to ${members.length} members`} icon={<Users className="h-6 w-6" aria-hidden="true" />} />
      </div>

      <div className="grid grid-cols-1 gap-4 xl:grid-cols-2">
        <section className="k-card p-5" aria-label="Revenue over time">
          <h2 className="k-card-title">
            <Wallet className="h-5 w-5" aria-hidden="true" />
            Revenue over time
          </h2>
          <p className="k-sub mb-2">Order value earned from daily reports, by product.</p>
          <div className="h-64">
            {revenueSeries.length > 0 ? (
              <ResponsiveContainer width="100%" height="100%">
                <AreaChart data={revenueSeries} margin={{ top: 8, right: 8, left: 0, bottom: 0 }}>
                  <CartesianGrid vertical={false} stroke="#efe9de" />
                  <XAxis dataKey="date" tickLine={false} axisLine={false} tick={{ fontSize: 11 }} />
                  <YAxis tickLine={false} axisLine={false} tick={{ fontSize: 11 }} width={64} tickFormatter={(v: number) => formatPaiseInr(v * 100)} />
                  <Tooltip formatter={(v) => formatPaiseInr(Number(v) * 100)} />
                  <Legend iconType="circle" />
                  {products.map((p, i) => (
                    <Area key={p} type="monotone" dataKey={p} stackId="rev" stroke={color(i)} fill={color(i)} fillOpacity={0.35} />
                  ))}
                </AreaChart>
              </ResponsiveContainer>
            ) : (
              <EmptyChart text="No daily reports in this period yet." />
            )}
          </div>
        </section>

        <section className="k-card p-5" aria-label="Weekly production output">
          <h2 className="k-card-title">
            <Boxes className="h-5 w-5" aria-hidden="true" />
            Weekly production output
          </h2>
          <p className="k-sub mb-2">Units completed per week, by product.</p>
          <div className="h-64">
            {weeklySeries.length > 0 ? (
              <ResponsiveContainer width="100%" height="100%">
                <BarChart data={weeklySeries} margin={{ top: 8, right: 8, left: 0, bottom: 0 }}>
                  <CartesianGrid vertical={false} stroke="#efe9de" />
                  <XAxis dataKey="week" tickLine={false} axisLine={false} tick={{ fontSize: 11 }} />
                  <YAxis tickLine={false} axisLine={false} tick={{ fontSize: 11 }} width={44} />
                  <Tooltip />
                  <Legend iconType="circle" />
                  {products.map((p, i) => (
                    <Bar key={p} dataKey={p} stackId="wk" fill={color(i)} radius={i === products.length - 1 ? [6, 6, 0, 0] : 0} />
                  ))}
                </BarChart>
              </ResponsiveContainer>
            ) : (
              <EmptyChart text="No production reported in this period yet." />
            )}
          </div>
        </section>
      </div>

      <div className="grid grid-cols-1 gap-4 xl:grid-cols-[minmax(0,1.6fr)_minmax(0,1fr)]">
        <section className="k-card overflow-hidden" aria-label="Member contributions">
          <div className="k-card-head pb-3">
            <h2 className="k-card-title">
              <Users className="h-5 w-5" aria-hidden="true" />
              Member contributions
            </h2>
          </div>
          <div className="overflow-x-auto">
            <table className="k-table">
              <thead>
                <tr>
                  <th>Member</th>
                  <th>Earnings</th>
                  <th>Units completed</th>
                  <th>Work done</th>
                </tr>
              </thead>
              <tbody>
                {leaderboard.map((m) => {
                  const pct = m.assigned_units > 0 ? Math.min(100, Math.round((m.completed_units * 100) / m.assigned_units)) : 0;
                  return (
                    <tr key={m.id}>
                      <td>
                        <span className="flex items-center gap-2.5">
                          <MemberAvatar id={m.id} name={locale === 'ta' ? m.display_name_ta : m.display_name} />
                          <span className="font-semibold">{locale === 'ta' ? m.display_name_ta : m.display_name}</span>
                        </span>
                      </td>
                      <td className="font-display font-bold">{formatPaiseInr(m.total_earned_paise)}</td>
                      <td>{m.completed_units}</td>
                      <td>
                        <span className="flex min-w-[120px] items-center gap-2">
                          <span className="k-progress flex-1">
                            <span style={{ width: `${pct}%` }} />
                          </span>
                          <span className="w-9 text-xs font-bold">{pct}%</span>
                        </span>
                      </td>
                    </tr>
                  );
                })}
                {leaderboard.length === 0 && (
                  <tr>
                    <td colSpan={4} className="py-10 text-center" style={{ color: 'var(--text-secondary)' }}>
                      No members yet.
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        </section>

        <section className="k-card p-5" aria-label="Order fulfilment metrics">
          <h2 className="k-card-title">
            <Gauge className="h-5 w-5" aria-hidden="true" />
            Order fulfilment
          </h2>
          <div className="mt-4 flex items-end justify-between">
            <div>
              <div className="text-sm font-semibold">On-time rate</div>
              <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                Finished orders vs overdue open orders
              </div>
            </div>
            <div className="font-display text-3xl font-bold">{fulfilment.onTimePct}%</div>
          </div>
          <div className="k-progress k-progress-lg mt-2">
            <span style={{ width: `${fulfilment.onTimePct}%` }} />
          </div>
          <div className="mt-5 grid grid-cols-3 gap-3 text-center">
            <Count tone="var(--tile-mint)" fg="var(--success-500)" value={fulfilment.done} label="Finished" />
            <Count tone="var(--tile-cream)" fg="var(--warning-500)" value={fulfilment.inProgress} label="In progress" />
            <Count tone="var(--tile-blush)" fg="var(--danger-500)" value={fulfilment.overdue} label="Overdue" />
          </div>
        </section>
      </div>

      <section className="k-card p-5">
        <h2 className="k-card-title mb-3">
          <FileText className="h-5 w-5" aria-hidden="true" />
          Orders export preview
        </h2>
        <pre
          data-testid="w08-csv-preview"
          className="overflow-x-auto rounded-xl p-4 font-mono text-xs whitespace-pre-wrap"
          style={{ color: 'var(--text-secondary)', backgroundColor: 'var(--bg)' }}
        >
          {csvLines}
        </pre>
      </section>
    </div>
  );
}

function EmptyChart({ text }: { text: string }) {
  return (
    <div className="flex h-full flex-col items-center justify-center gap-2 text-center text-sm" style={{ color: 'var(--text-secondary)' }}>
      <BarChart3 className="h-8 w-8 opacity-40" aria-hidden="true" />
      {text}
    </div>
  );
}

function Count({ tone, fg, value, label }: { tone: string; fg: string; value: number; label: string }) {
  return (
    <div className="rounded-2xl px-2 py-3" style={{ backgroundColor: tone }}>
      <div className="font-display text-2xl font-bold" style={{ color: fg }}>
        {value}
      </div>
      <div className="text-xs font-semibold" style={{ color: 'var(--text-secondary)' }}>
        {label}
      </div>
    </div>
  );
}
