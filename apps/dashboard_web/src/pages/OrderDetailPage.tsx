import { useQuery } from '@tanstack/react-query';
import { ArrowLeft } from 'lucide-react';
import { useMemo, useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import {
  CartesianGrid,
  Legend,
  Line,
  LineChart,
  ReferenceLine,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import { StatusChip } from '../components/StatusChip';
import { useApp } from '../context/AppContext';
import { costOrder, formatPaiseInr, formatTimeHms } from '../domain/money';

type OrderTab = 'overview' | 'allocation' | 'progress' | 'ledger' | 'activity';

export function OrderDetailPage() {
  const { orderId = '' } = useParams<{ orderId: string }>();
  const { api, locale, session } = useApp();
  const navigate = useNavigate();
  const isTa = locale === 'ta';
  const [activeTab, setActiveTab] = useState<OrderTab>('overview');

  const detailQuery = useQuery({
    queryKey: ['order-detail', orderId],
    queryFn: () => api.getOrderDetail(orderId),
    enabled: Boolean(session && orderId),
  });

  const ledgerQuery = useQuery({
    queryKey: ['order-ledger', orderId],
    queryFn: async () => {
      try {
        return await api.getOrderLedger(orderId);
      } catch {
        return null;
      }
    },
    enabled: Boolean(session && orderId),
  });

  const costing = useMemo(() => {
    const d = detailQuery.data;
    if (!d) return null;
    const o = d.order;
    if (o.quantity <= 0) return null;
    const matPerUnit = Math.trunc(d.materials_paise / o.quantity);
    return costOrder({
      orderValuePaise: o.order_value_paise,
      quantity: o.quantity,
      bomLines: [{ item: 'Materials', qtyPerUnitMilli: 1000, unitPricePaise: matPerUnit }],
      ratePaisePerUnit: o.rate_paise_per_unit,
      otherFixedPaise: d.other_expenses_paise,
    });
  }, [detailQuery.data]);

  const chartData = useMemo(() => {
    const d = detailQuery.data;
    if (!d) return [];
    const points = d.daily_progress;
    if (points.length === 0) return [];
    const base = points.map((p, i) => ({
      label: p.work_date,
      dayIndex: i + 1,
      actual: p.cumulative_units,
      forecast: i === points.length - 1 ? p.cumulative_units : (null as number | null),
    }));
    const last = points[points.length - 1];
    const slope = last.cumulative_units / Math.max(1, d.days_elapsed);
    const projected = Math.min(
      Math.round(d.order.quantity * 1.15),
      Math.round(last.cumulative_units + slope * d.days_remaining),
    );
    if (d.days_remaining > 0) {
      base.push({
        label: 'Deadline',
        dayIndex: points.length + d.days_remaining,
        actual: null as unknown as number,
        forecast: projected,
      });
    }
    return base;
  }, [detailQuery.data]);

  if (detailQuery.isLoading) {
    return (
      <div className="flex h-64 items-center justify-center text-sm" style={{ color: 'var(--text-secondary)' }}>
        Loading order detail…
      </div>
    );
  }

  if (detailQuery.error || !detailQuery.data) {
    return (
      <div className="kuralvi-card p-6 text-sm" style={{ color: 'var(--danger-500)' }}>
        Error loading order:{' '}
        {detailQuery.error instanceof Error
          ? detailQuery.error.message
          : 'Not found'}
      </div>
    );
  }

  const detail = detailQuery.data;
  const order = detail.order;
  const ledger = ledgerQuery.data;

  const tabs: Array<{ id: OrderTab; label: string }> = [
    { id: 'overview', label: 'Overview' },
    { id: 'allocation', label: 'Allocation' },
    { id: 'progress', label: 'Progress' },
    { id: 'ledger', label: 'Ledger' },
    { id: 'activity', label: 'Activity' },
  ];

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center gap-3">
        <button
          type="button"
          onClick={() => navigate('/orders')}
          className="inline-flex items-center gap-1.5 rounded-full border bg-white px-3 py-1.5 text-xs font-semibold hover:bg-[#EEF7F2]"
          style={{ borderColor: 'var(--border)' }}
        >
          <ArrowLeft className="h-3.5 w-3.5" aria-hidden="true" />
          <span>Orders</span>
        </button>
        <h1 className="text-2xl font-bold" style={{ color: 'var(--text-primary)' }}>
          W04 · {isTa ? order.product_name_ta : order.product_name} ({order.id})
        </h1>
      </div>

      {/* Tab Bar */}
      <div
        role="tablist"
        aria-label="Order detail tabs"
        className="flex flex-wrap gap-1 border-b pb-2"
        style={{ borderColor: 'var(--border)' }}
      >
        {tabs.map((tab) => (
          <button
            key={tab.id}
            type="button"
            role="tab"
            aria-selected={activeTab === tab.id}
            onClick={() => setActiveTab(tab.id)}
            className={`rounded-full px-4 py-1.5 text-xs font-bold transition-colors ${
              activeTab === tab.id
                ? 'bg-[#2E8A63] text-white'
                : 'bg-white text-[#5E6862] hover:bg-[#EEF7F2]'
            }`}
          >
            {tab.label}
          </button>
        ))}
      </div>

      {activeTab === 'overview' && (
        <div className="grid grid-cols-1 gap-4 lg:grid-cols-2">
          <div className="kuralvi-card space-y-2 p-5">
            <h2 className="text-base font-bold" style={{ color: 'var(--text-primary)' }}>
              Buyer: {order.buyer_name}
            </h2>
            <p className="text-sm">
              Quantity: <strong className="font-display">{order.completed_units} / {order.quantity}</strong> ({order.progress_pct}%)
            </p>
            <p className="text-sm">
              Order Value:{' '}
              <strong className="font-display">{formatPaiseInr(order.order_value_paise)}</strong>{' '}
              (Rate: {formatPaiseInr(order.rate_paise_per_unit)}/unit)
            </p>
            <p className="text-xs" style={{ color: 'var(--text-secondary)' }}>
              Materials: {formatPaiseInr(detail.materials_paise)} · Other Expenses:{' '}
              {formatPaiseInr(detail.other_expenses_paise)}
            </p>
            <p className="text-xs" style={{ color: 'var(--text-secondary)' }}>
              Deadline: {order.deadline} ({detail.days_remaining}d remaining)
            </p>
          </div>

          {costing && (
            <div className="kuralvi-card space-y-2 p-5">
              <div className="flex items-center justify-between">
                <h2 className="text-base font-bold" style={{ color: 'var(--text-primary)' }}>
                  Deterministic Profitability
                </h2>
                <StatusChip
                  kind={
                    costing.status === 'OK'
                      ? 'ok'
                      : costing.status === 'THIN'
                        ? 'thin'
                        : 'loss'
                  }
                />
              </div>
              <div className="grid grid-cols-2 gap-2 pt-1 text-sm">
                <div>
                  <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                    Total Cost (Est.)
                  </div>
                  <div className="font-display text-lg font-bold">
                    {formatPaiseInr(costing.totalCostPaise)}
                  </div>
                </div>
                <div>
                  <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                    Margin / Unit
                  </div>
                  <div className="font-display text-lg font-bold">
                    {formatPaiseInr(costing.marginPerUnitPaise)}
                  </div>
                </div>
              </div>
            </div>
          )}
        </div>
      )}

      {activeTab === 'allocation' && (
        <div className="space-y-4">
          {detail.allocation_versions.length === 0 ? (
            <div className="kuralvi-card p-6 text-center text-sm" style={{ color: 'var(--text-secondary)' }}>
              No allocation versions recorded.
            </div>
          ) : (
            detail.allocation_versions.map((v) => (
              <div key={v.version} className="kuralvi-card p-5">
                <h2 className="mb-3 text-base font-bold" style={{ color: 'var(--text-primary)' }}>
                  Version v{v.version} · Approved by {v.approved_by_name}
                </h2>
                <ul className="divide-y" style={{ borderColor: 'var(--border)' }}>
                  {v.lines.map((ln) => (
                    <li
                      key={`${v.version}-${ln.member_id}`}
                      className="flex items-center justify-between py-2.5"
                    >
                      <div>
                        <div className="text-sm font-semibold">
                          {ln.member_name} — {ln.units} units
                        </div>
                        <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                          {isTa ? ln.reason_ta : ln.reason_en}
                        </div>
                      </div>
                      {v.version > 1 && ln.delta !== 0 && (
                        <span
                          className="rounded-full px-3 py-0.5 text-xs font-bold"
                          style={{
                            backgroundColor:
                              ln.delta > 0 ? 'var(--success-100)' : 'var(--warning-100)',
                            color: ln.delta > 0 ? 'var(--success-500)' : 'var(--warning-500)',
                          }}
                        >
                          {ln.delta > 0 ? `+${ln.delta}` : String(ln.delta)}
                        </span>
                      )}
                    </li>
                  ))}
                </ul>
              </div>
            ))
          )}
        </div>
      )}

      {activeTab === 'progress' && (
        <div className="space-y-4">
          <div className="kuralvi-card p-5">
            <h2 className="mb-4 text-base font-bold" style={{ color: 'var(--text-primary)' }}>
              Completed (Green) vs Forecast (Amber) vs Target (Red)
            </h2>
            {chartData.length === 0 ? (
              <p className="py-12 text-center text-sm" style={{ color: 'var(--text-secondary)' }}>
                No daily progress yet.
              </p>
            ) : (
              <div className="h-64 w-full">
                <ResponsiveContainer width="100%" height="100%">
                  <LineChart data={chartData}>
                    <CartesianGrid strokeDasharray="3 3" stroke="#ECE6DC" />
                    <XAxis dataKey="label" tick={{ fontSize: 12 }} />
                    <YAxis domain={[0, Math.round(order.quantity * 1.1)]} tick={{ fontSize: 12 }} />
                    <Tooltip />
                    <Legend />
                    <ReferenceLine
                      y={order.quantity}
                      stroke="#C62E4A"
                      strokeDasharray="6 4"
                      label="Target"
                    />
                    <Line
                      type="monotone"
                      dataKey="actual"
                      name="Completed"
                      stroke="#2E8A63"
                      strokeWidth={3}
                      connectNulls={false}
                    />
                    <Line
                      type="monotone"
                      dataKey="forecast"
                      name="Forecast"
                      stroke="#D97706"
                      strokeWidth={2}
                      strokeDasharray="5 5"
                      connectNulls
                    />
                  </LineChart>
                </ResponsiveContainer>
              </div>
            )}
          </div>

          <div className="kuralvi-card divide-y p-2" style={{ borderColor: 'var(--border)' }}>
            {detail.member_progress.map((m) => (
              <div
                key={m.member_id}
                className="flex items-center justify-between px-4 py-3"
              >
                <span className="text-sm font-medium">
                  {isTa ? m.display_name_ta : m.display_name} ({m.completed_units}/
                  {m.assigned_units})
                </span>
                <StatusChip kind={m.risk === 'on_track' ? 'onTrack' : 'behind'} />
              </div>
            ))}
          </div>
        </div>
      )}

      {activeTab === 'ledger' && (
        <div className="kuralvi-card p-5">
          {!ledger ? (
            <p className="text-sm" style={{ color: 'var(--text-secondary)' }}>
              Ledger not yet computed for this order.
            </p>
          ) : (
            <div className="space-y-3">
              <div className="flex flex-wrap items-center justify-between gap-2 border-b pb-3" style={{ borderColor: 'var(--border)' }}>
                <div>
                  <div className="text-base font-bold">
                    Ledger {ledger.ledger_id} · Status: {ledger.status}
                  </div>
                  <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                    Net: {formatPaiseInr(ledger.total_net_paise)} · Verified:{' '}
                    {ledger.verified ? 'Yes' : 'Pending/Mismatch'}
                  </div>
                </div>
                <StatusChip kind={ledger.verified ? 'verified' : 'unverified'} />
              </div>
              <ul className="divide-y" style={{ borderColor: 'var(--border)' }}>
                {ledger.lines.map((ln) => (
                  <li key={ln.id} className="py-2.5">
                    <div className="flex justify-between text-sm font-semibold">
                      <span>{ln.member_id ?? ln.kind}</span>
                      <span className="font-display">{formatPaiseInr(ln.amount_paise)}</span>
                    </div>
                    <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                      {isTa ? ln.explanation_ta : ln.explanation_en}
                    </div>
                  </li>
                ))}
              </ul>
            </div>
          )}
        </div>
      )}

      {activeTab === 'activity' && (
        <div className="kuralvi-card p-5">
          {detail.activity.length === 0 ? (
            <p className="text-sm" style={{ color: 'var(--text-secondary)' }}>
              No audit entries for this order.
            </p>
          ) : (
            <ul className="divide-y" style={{ borderColor: 'var(--border)' }}>
              {detail.activity.map((a) => (
                <li key={a.id} className="flex items-center justify-between py-2.5">
                  <div>
                    <div className="text-sm font-semibold">
                      {a.action} · {a.actor_name}
                    </div>
                    <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                      {a.after_json ?? a.entity_id}
                    </div>
                  </div>
                  <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                    {formatTimeHms(a.at)}
                  </span>
                </li>
              ))}
            </ul>
          )}
        </div>
      )}
    </div>
  );
}
