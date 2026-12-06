import { useQuery, useQueryClient } from '@tanstack/react-query';
import {
  CheckCircle2,
  Clock,
  Download,
  Hourglass,
  PackageOpen,
  Receipt,
  ShieldCheck,
  Users,
  Wallet,
  Zap,
} from 'lucide-react';
import { useMemo, useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { ApiError, type DashboardLedgerItemDto, type PayoutTxnDto } from '../api/types';
import { KpiTile } from '../components/KpiTile';
import { MemberAvatar } from '../components/MemberAvatar';
import { StatusChip } from '../components/StatusChip';
import { useApp } from '../context/AppContext';
import { formatPaiseInr } from '../domain/money';
import { daysLeftLabel, formatDeadline } from '../domain/orderView';
import { getTranslations } from '../i18n/translations';

function WaterfallRow({
  label,
  paise,
  maxPaise,
  barColor,
}: {
  label: string;
  paise: number;
  maxPaise: number;
  barColor: string;
}) {
  const pct = maxPaise <= 0 ? 0 : Math.max(0, Math.min(100, Math.round((paise * 100) / maxPaise)));
  return (
    <div className="flex flex-wrap items-center gap-3 py-1.5">
      <div className="w-48 text-sm font-medium">{label}</div>
      <div className="k-progress k-progress-lg min-w-[120px] flex-1" style={{ backgroundColor: 'var(--primary-50)' }}>
        <span style={{ width: `${pct}%`, backgroundColor: barColor }} />
      </div>
      <div className="font-display w-28 text-right text-sm font-bold">{formatPaiseInr(paise)}</div>
    </div>
  );
}

function downloadCsv(filename: string, lines: string[]) {
  const blob = new Blob([lines.join('\n')], { type: 'text/csv;charset=utf-8' });
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = filename;
  a.click();
  URL.revokeObjectURL(url);
}

type TxnStatusFilter = 'all' | 'done' | 'other';

export function FinancePage() {
  const { ledgerId } = useParams<{ ledgerId?: string }>();
  const { api, locale, session } = useApp();
  const t = getTranslations(locale);
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const isTa = locale === 'ta';

  const [verifying, setVerifying] = useState(false);
  const [statusMsg, setStatusMsg] = useState<string | null>(null);
  const [txnSearch, setTxnSearch] = useState('');
  const [txnStatus, setTxnStatus] = useState<TxnStatusFilter>('all');

  const { data, isLoading, error } = useQuery({
    queryKey: ['dashboard-ledgers'],
    queryFn: () => api.getLedgers(),
    enabled: Boolean(session),
  });

  const item: DashboardLedgerItemDto | null = data
    ? ledgerId
      ? (data.items.find((l) => l.ledger_id === ledgerId) ?? data.items[0] ?? null)
      : (data.items[0] ?? null)
    : null;

  const { data: members = [] } = useQuery({
    queryKey: ['dashboard-members'],
    queryFn: () => api.getMembers(),
    enabled: Boolean(session),
  });
  const { data: orders = [] } = useQuery({
    queryKey: ['dashboard-orders'],
    queryFn: () => api.getOrders(),
    enabled: Boolean(session),
  });
  const { data: summary } = useQuery({
    queryKey: ['dashboard-summary'],
    queryFn: () => api.getSummary(),
    enabled: Boolean(session),
  });
  const { data: orderLedger } = useQuery({
    queryKey: ['order-ledger', item?.order_id],
    queryFn: async () => {
      try {
        return await api.getOrderLedger(item!.order_id);
      } catch {
        return null;
      }
    },
    enabled: Boolean(session && item),
  });

  const memberById = useMemo(() => new Map(members.map((m) => [m.id, m])), [members]);
  const order = orders.find((o) => o.id === item?.order_id);

  const txnByMember = useMemo(() => {
    const map = new Map<string, PayoutTxnDto>();
    for (const txn of item?.payout_batch?.txns ?? []) map.set(txn.member_id, txn);
    return map;
  }, [item]);

  const allTxns = useMemo(
    () =>
      (data?.items ?? []).flatMap((l) =>
        (l.payout_batch?.txns ?? []).map((txn) => ({ txn, product: l.product_name, provider: l.payout_batch!.provider })),
      ),
    [data],
  );

  const filteredTxns = useMemo(() => {
    const q = txnSearch.trim().toLowerCase();
    return allTxns.filter(({ txn, product }) => {
      if (txnStatus === 'done' && txn.status !== 'done') return false;
      if (txnStatus === 'other' && txn.status === 'done') return false;
      if (!q) return true;
      const name = memberById.get(txn.member_id)?.display_name.toLowerCase() ?? txn.member_id.toLowerCase();
      return name.includes(q) || product.toLowerCase().includes(q) || (txn.provider_ref ?? '').toLowerCase().includes(q);
    });
  }, [allTxns, txnSearch, txnStatus, memberById]);

  const totals = useMemo(() => {
    const lifetime = members.reduce((sum, m) => sum + m.total_earned_paise, 0);
    const paid = allTxns.filter(({ txn }) => txn.status === 'done').reduce((sum, { txn }) => sum + txn.amount_paise, 0);
    return { lifetime, paid };
  }, [members, allTxns]);

  if (isLoading) {
    return (
      <div className="k-page" aria-busy="true" aria-label="Loading ledgers">
        <div className="k-skeleton h-12 w-72" />
        <div className="k-skeleton h-24" />
        <div className="k-skeleton h-80" />
      </div>
    );
  }

  if (error || !data) {
    return (
      <div className="k-card p-6 text-sm" style={{ color: 'var(--danger-500)' }}>
        Error loading ledgers: {error instanceof Error ? error.message : String(error)}
      </div>
    );
  }

  async function handleVerify(targetLedgerId: string) {
    if (verifying) return;
    setVerifying(true);
    setStatusMsg(null);
    try {
      const res = await api.verifyLedger(targetLedgerId);
      setStatusMsg(res.verified ? `Ledger verified ✓ (hash ${res.server_result_hash})` : 'Ledger mismatch detected!');
      await queryClient.invalidateQueries({ queryKey: ['dashboard-ledgers'] });
    } catch (err) {
      setStatusMsg(err instanceof ApiError ? err.message : String(err));
    } finally {
      setVerifying(false);
    }
  }

  const lines = orderLedger?.lines.filter((l) => l.member_id) ?? [];
  const memberName = (id: string) => {
    const m = memberById.get(id);
    return m ? (isTa ? m.display_name_ta : m.display_name) : id;
  };
  const pendingPaise = lines.reduce(
    (sum, l) => (txnByMember.get(l.member_id!)?.status === 'done' ? sum : sum + l.amount_paise),
    0,
  );
  const approved = item?.quorum.allowed ?? false;
  const payTitle = approved
    ? 'Go to Approvals to release the simulated payout'
    : `Waiting for approval: ${item?.quorum.missing.join(', ') || 'ledger checks'}`;

  function exportMembers() {
    downloadCsv('kuralvi_member_payments.csv', [
      'member,units,rate_inr,amount_inr,status',
      ...lines.map((l) => {
        const paid = txnByMember.get(l.member_id!)?.status === 'done';
        return `${memberName(l.member_id!)},${l.units ?? ''},${Math.trunc((l.rate_paise ?? 0) / 100)},${Math.trunc(l.amount_paise / 100)},${paid ? 'Paid' : 'Pending'}`;
      }),
    ]);
  }

  return (
    <div className="k-page">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex items-center gap-4">
          <span
            className="hidden h-14 w-14 items-center justify-center rounded-2xl sm:inline-flex"
            style={{ backgroundColor: 'var(--tile-mint)', color: 'var(--primary-600)' }}
          >
            <Wallet className="h-7 w-7" aria-hidden="true" />
          </span>
          <div>
            <h1 className="k-h1">{t.w06.title}</h1>
            <p className="k-sub">Member earnings, payouts and transaction records. {data.disclaimer}</p>
          </div>
        </div>

        {data.items.length > 1 && item && (
          <select
            aria-label="Select ledger"
            value={item.ledger_id}
            onChange={(e) => navigate(`/finance/${e.target.value}`)}
            className="k-input"
          >
            {data.items.map((l) => (
              <option key={l.ledger_id} value={l.ledger_id}>
                {l.product_name} ({l.ledger_id})
              </option>
            ))}
          </select>
        )}
      </div>

      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <KpiTile tone="mint" label="Lifetime earnings" value={formatPaiseInr(totals.lifetime)} icon={<Wallet className="h-6 w-6" aria-hidden="true" />} />
        <KpiTile tone="blush" label="This month" value={formatPaiseInr(summary?.kpis.total_earnings_month_paise ?? 0)} icon={<Receipt className="h-6 w-6" aria-hidden="true" />} />
        <KpiTile tone="peach" label="Pending amount" value={formatPaiseInr(summary?.kpis.pending_payments_paise ?? 0)} icon={<Hourglass className="h-6 w-6" aria-hidden="true" />} />
        <KpiTile tone="aqua" label="Paid (simulated)" value={formatPaiseInr(totals.paid)} icon={<CheckCircle2 className="h-6 w-6" aria-hidden="true" />} />
      </div>

      {!item ? (
        <div className="k-card p-8 text-center text-sm" style={{ color: 'var(--text-secondary)' }}>
          No computed ledgers yet. A ledger appears after the group finishes an order and the leader publishes it.
        </div>
      ) : (
        <>
          <section className="k-card flex flex-wrap items-center gap-5 p-5" aria-label="Selected order">
            <span
              className="inline-flex h-16 w-16 items-center justify-center rounded-2xl"
              style={{ backgroundColor: 'var(--tile-peach)', color: 'var(--coral-500)' }}
            >
              <PackageOpen className="h-8 w-8" aria-hidden="true" />
            </span>
            <div className="min-w-[220px] flex-1">
              <div className="flex flex-wrap items-center gap-2">
                <h2 className="text-lg font-bold">
                  {item.product_name} · Ledger {item.ledger_id}
                </h2>
                <StatusChip
                  data-testid="w06-verification-badge"
                  kind={item.verified ? 'verified' : 'unverified'}
                  label={item.verified ? t.w06.verifiedBadge : t.w06.unverifiedBadge}
                />
              </div>
              {order && (
                <div className="mt-1 flex flex-wrap items-center gap-x-4 gap-y-1 text-xs" style={{ color: 'var(--text-secondary)' }}>
                  <span>
                    Deadline {formatDeadline(order.deadline)} ({daysLeftLabel(order.deadline)})
                  </span>
                  <span>Client: {order.buyer_name}</span>
                </div>
              )}
              <div className="mt-1.5 font-mono text-[11px]" style={{ color: 'var(--text-secondary)' }}>
                Device hash: {item.device_result_hash} · Server hash: {item.server_result_hash ?? 'pending'}
              </div>
            </div>
            {order && (
              <div className="w-56">
                <div className="mb-1 flex justify-between text-xs font-semibold">
                  <span>
                    Completed {order.completed_units} / {order.quantity}
                  </span>
                  <span>{order.progress_pct}%</span>
                </div>
                <div className="k-progress k-progress-lg">
                  <span style={{ width: `${Math.min(100, order.progress_pct)}%` }} />
                </div>
              </div>
            )}
            <button
              type="button"
              data-testid="w06-verify-btn"
              disabled={verifying}
              onClick={() => void handleVerify(item.ledger_id)}
              className="k-btn k-btn-primary"
            >
              <ShieldCheck className="h-4 w-4" aria-hidden="true" />
              {verifying ? t.w06.verifying : t.w06.verify}
            </button>
          </section>

          {statusMsg && (
            <p role="status" className="text-sm font-semibold" style={{ color: 'var(--primary-700)' }}>
              {statusMsg}
            </p>
          )}

          <section className="k-card overflow-hidden" aria-label="Member payments">
            <div className="k-card-head pb-3">
              <h2 className="k-card-title">
                <Users className="h-5 w-5" aria-hidden="true" />
                Member payments ({lines.length} members)
              </h2>
              <div className="flex items-center gap-2">
                <button type="button" onClick={exportMembers} disabled={lines.length === 0} className="k-btn k-btn-ghost k-btn-sm">
                  <Download className="h-3.5 w-3.5" aria-hidden="true" />
                  Export CSV
                </button>
                <button
                  type="button"
                  disabled={!approved || pendingPaise === 0}
                  title={payTitle}
                  onClick={() => navigate('/approvals')}
                  className="k-btn k-btn-primary k-btn-sm"
                >
                  <Zap className="h-3.5 w-3.5" aria-hidden="true" />
                  Pay all pending ({formatPaiseInr(pendingPaise)})
                </button>
              </div>
            </div>
            <div className="overflow-x-auto">
              <table className="k-table">
                <thead>
                  <tr>
                    <th>Member</th>
                    <th>Completed units</th>
                    <th>Rate per unit</th>
                    <th>Amount owed</th>
                    <th>Status</th>
                    <th>Action</th>
                  </tr>
                </thead>
                <tbody>
                  {lines.map((l) => {
                    const txn = txnByMember.get(l.member_id!);
                    const paid = txn?.status === 'done';
                    return (
                      <tr key={l.id}>
                        <td>
                          <span className="flex items-center gap-2.5">
                            <MemberAvatar id={l.member_id!} name={memberName(l.member_id!)} />
                            <span className="font-semibold">{memberName(l.member_id!)}</span>
                          </span>
                        </td>
                        <td>{l.units ?? '—'}</td>
                        <td>{l.rate_paise != null ? formatPaiseInr(l.rate_paise) : '—'}</td>
                        <td className="font-display font-bold">{formatPaiseInr(l.amount_paise)}</td>
                        <td>
                          <StatusChip kind={paid ? 'paidSimulated' : 'pending'} label={paid ? 'Paid' : 'Pending'} />
                        </td>
                        <td>
                          {paid ? (
                            <span className="text-xs font-semibold" style={{ color: 'var(--text-secondary)' }}>
                              Ref {txn?.provider_ref ?? '—'}
                            </span>
                          ) : (
                            <button
                              type="button"
                              className="k-btn k-btn-primary k-btn-sm"
                              disabled={!approved}
                              title={payTitle}
                              onClick={() => navigate('/approvals')}
                            >
                              <Zap className="h-3.5 w-3.5" aria-hidden="true" />
                              Pay via UPI
                            </button>
                          )}
                        </td>
                      </tr>
                    );
                  })}
                  {lines.length === 0 && (
                    <tr>
                      <td colSpan={6} className="py-10 text-center" style={{ color: 'var(--text-secondary)' }}>
                        Member lines are not available for this ledger yet.
                      </td>
                    </tr>
                  )}
                </tbody>
                {lines.length > 0 && (
                  <tfoot>
                    <tr style={{ backgroundColor: 'var(--tile-mint)' }}>
                      <td className="px-4 py-3 font-bold">Total</td>
                      <td className="font-bold">{lines.reduce((s, l) => s + (l.units ?? 0), 0)}</td>
                      <td />
                      <td className="font-display font-bold">{formatPaiseInr(lines.reduce((s, l) => s + l.amount_paise, 0))}</td>
                      <td colSpan={2} className="font-semibold" style={{ color: 'var(--money-pending)' }}>
                        Pending: {formatPaiseInr(pendingPaise)}
                      </td>
                    </tr>
                  </tfoot>
                )}
              </table>
            </div>
          </section>

          <section className="k-card p-5">
            <h2 className="k-card-title mb-3">
              <Wallet className="h-5 w-5" aria-hidden="true" />
              {t.w06.waterfallTitle}
            </h2>
            <div className="space-y-1">
              <WaterfallRow label="Buyer Order Value" paise={item.waterfall.order_value_paise} maxPaise={item.waterfall.order_value_paise} barColor="var(--primary-500)" />
              <WaterfallRow label="− Materials" paise={item.waterfall.materials_paise} maxPaise={item.waterfall.order_value_paise} barColor="#D97706" />
              <WaterfallRow label="− Other Expenses" paise={item.waterfall.other_expenses_paise} maxPaise={item.waterfall.order_value_paise} barColor="var(--warning-500)" />
              <WaterfallRow label="− Group Fund" paise={item.waterfall.group_fund_paise} maxPaise={item.waterfall.order_value_paise} barColor="var(--info-500)" />
              <WaterfallRow label="− Leader Stipend" paise={item.waterfall.leader_stipend_paise} maxPaise={item.waterfall.order_value_paise} barColor="var(--primary-300)" />
              <div className="my-2 border-t" style={{ borderColor: 'var(--border)' }} />
              <WaterfallRow label="= Member Payout Pool" paise={item.waterfall.pool_paise} maxPaise={item.waterfall.order_value_paise} barColor="var(--success-500)" />
            </div>
            <div className="mt-4 flex flex-wrap items-center justify-between gap-3 rounded-xl p-4" style={{ backgroundColor: 'var(--bg)' }}>
              <div>
                <div className="text-sm font-bold">Buyer Payment &amp; Net Settlement</div>
                <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                  Total Gross: {formatPaiseInr(item.total_gross_paise)} · Total Net: {formatPaiseInr(item.total_net_paise)} ·
                  Residual to Fund: {formatPaiseInr(item.residual_to_fund_paise)}
                </div>
              </div>
              <StatusChip kind={item.payout_batch?.status === 'done' ? 'paidSimulated' : 'waiting'} />
            </div>
          </section>

          <section className="k-card overflow-hidden" aria-label="Transaction ledger">
            <div className="k-card-head pb-3">
              <h2 className="k-card-title">
                <Receipt className="h-5 w-5" aria-hidden="true" />
                Transaction ledger
              </h2>
              <div className="flex flex-wrap items-center gap-2">
                <input
                  value={txnSearch}
                  onChange={(e) => setTxnSearch(e.target.value)}
                  placeholder="Search member, order or reference"
                  aria-label="Search transactions"
                  className="k-input w-64"
                />
                <select
                  value={txnStatus}
                  onChange={(e) => setTxnStatus(e.target.value as TxnStatusFilter)}
                  aria-label="Filter transactions by status"
                  className="k-input"
                >
                  <option value="all">All status</option>
                  <option value="done">Paid</option>
                  <option value="other">Not paid</option>
                </select>
              </div>
            </div>
            <div className="overflow-x-auto">
              <table className="k-table">
                <thead>
                  <tr>
                    <th>Reference</th>
                    <th>Member</th>
                    <th>Order</th>
                    <th>Amount</th>
                    <th>Method</th>
                    <th>Status</th>
                  </tr>
                </thead>
                <tbody>
                  {filteredTxns.map(({ txn, product, provider }) => (
                    <tr key={txn.id}>
                      <td className="font-mono text-xs">{txn.provider_ref ?? '—'}</td>
                      <td className="font-semibold">{memberName(txn.member_id)}</td>
                      <td>{product}</td>
                      <td className="font-display font-bold">{formatPaiseInr(txn.amount_paise)}</td>
                      <td>{provider === 'SIMULATED_UPI' ? 'Simulated UPI' : provider}</td>
                      <td>
                        <StatusChip
                          kind={txn.status === 'done' ? 'paidSimulated' : 'pending'}
                          label={txn.status === 'done' ? 'Paid' : txn.status}
                        />
                      </td>
                    </tr>
                  ))}
                  {filteredTxns.length === 0 && (
                    <tr>
                      <td colSpan={6} className="py-10 text-center" style={{ color: 'var(--text-secondary)' }}>
                        <Clock className="mx-auto mb-2 h-6 w-6 opacity-40" aria-hidden="true" />
                        No transactions yet. Payments appear here after the group approves a payout.
                      </td>
                    </tr>
                  )}
                </tbody>
              </table>
            </div>
          </section>
        </>
      )}
    </div>
  );
}
