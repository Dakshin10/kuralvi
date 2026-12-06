import { useQuery, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { ApiError } from '../api/types';
import { StatusChip } from '../components/StatusChip';
import { useApp } from '../context/AppContext';
import { formatPaiseInr } from '../domain/money';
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
  const pct =
    maxPaise <= 0
      ? 0
      : Math.max(0, Math.min(100, Math.round((paise / maxPaise) * 100)));

  return (
    <div className="flex flex-wrap items-center gap-3 py-1.5">
      <div className="w-48 text-sm font-medium" style={{ color: 'var(--text-primary)' }}>
        {label}
      </div>
      <div
        className="h-3 flex-1 overflow-hidden rounded-full"
        style={{ backgroundColor: 'var(--primary-50)' }}
      >
        <div
          className="h-full rounded-full transition-all"
          style={{ width: `${pct}%`, backgroundColor: barColor }}
        />
      </div>
      <div className="font-display w-28 text-right text-sm font-bold">
        {formatPaiseInr(paise)}
      </div>
    </div>
  );
}

export function FinancePage() {
  const { ledgerId } = useParams<{ ledgerId?: string }>();
  const { api, locale, session } = useApp();
  const t = getTranslations(locale);
  const navigate = useNavigate();
  const queryClient = useQueryClient();

  const [verifying, setVerifying] = useState(false);
  const [statusMsg, setStatusMsg] = useState<string | null>(null);

  const { data, isLoading, error } = useQuery({
    queryKey: ['dashboard-ledgers'],
    queryFn: () => api.getLedgers(),
    enabled: Boolean(session),
  });

  if (isLoading) {
    return (
      <div className="flex h-64 items-center justify-center text-sm" style={{ color: 'var(--text-secondary)' }}>
        Loading ledgers…
      </div>
    );
  }

  if (error || !data) {
    return (
      <div className="kuralvi-card p-6 text-sm" style={{ color: 'var(--danger-500)' }}>
        Error loading ledgers:{' '}
        {error instanceof Error ? error.message : String(error)}
      </div>
    );
  }

  const item = ledgerId
    ? data.items.find((l) => l.ledger_id === ledgerId) ?? data.items[0] ?? null
    : data.items[0] ?? null;

  async function handleVerify(targetLedgerId: string) {
    if (verifying) return;
    setVerifying(true);
    setStatusMsg(null);
    try {
      const res = await api.verifyLedger(targetLedgerId);
      setStatusMsg(
        res.verified
          ? `Ledger verified ✓ (hash ${res.server_result_hash})`
          : 'Ledger mismatch detected!',
      );
      await queryClient.invalidateQueries({ queryKey: ['dashboard-ledgers'] });
    } catch (err) {
      setStatusMsg(err instanceof ApiError ? err.message : String(err));
    } finally {
      setVerifying(false);
    }
  }

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-bold" style={{ color: 'var(--text-primary)' }}>
            {t.w06.title}
          </h1>
          <p className="text-xs" style={{ color: 'var(--text-secondary)' }}>
            {data.disclaimer}
          </p>
        </div>

        {data.items.length > 1 && item && (
          <select
            aria-label="Select ledger"
            value={item.ledger_id}
            onChange={(e) => navigate(`/finance/${e.target.value}`)}
            className="h-10 rounded-xl border bg-white px-3 text-sm"
            style={{ borderColor: 'var(--border)' }}
          >
            {data.items.map((l) => (
              <option key={l.ledger_id} value={l.ledger_id}>
                {l.product_name} ({l.ledger_id})
              </option>
            ))}
          </select>
        )}
      </div>

      {!item ? (
        <div className="kuralvi-card p-6 text-sm" style={{ color: 'var(--text-secondary)' }}>
          No computed ledgers yet.
        </div>
      ) : (
        <>
          <div className="kuralvi-card flex flex-wrap items-center justify-between gap-4 p-5">
            <div className="space-y-1">
              <h2 className="text-base font-bold" style={{ color: 'var(--text-primary)' }}>
                {item.product_name} · Ledger {item.ledger_id}
              </h2>
              <div className="font-mono text-xs" style={{ color: 'var(--text-secondary)' }}>
                <div>Device hash: {item.device_result_hash}</div>
                <div>Server hash: {item.server_result_hash ?? 'pending'}</div>
              </div>
            </div>

            <div className="flex flex-wrap items-center gap-3">
              <StatusChip
                data-testid="w06-verification-badge"
                kind={item.verified ? 'verified' : 'unverified'}
                label={item.verified ? t.w06.verifiedBadge : t.w06.unverifiedBadge}
              />
              <button
                type="button"
                data-testid="w06-verify-btn"
                disabled={verifying}
                onClick={() => void handleVerify(item.ledger_id)}
                className="h-10 rounded-full px-5 text-xs font-bold text-white disabled:opacity-50"
                style={{ backgroundColor: 'var(--primary-500)' }}
              >
                {verifying ? t.w06.verifying : t.w06.verify}
              </button>
            </div>
          </div>

          {statusMsg && (
            <p className="text-xs font-semibold" style={{ color: 'var(--primary-700)' }}>
              {statusMsg}
            </p>
          )}

          <div className="kuralvi-card p-5">
            <h2 className="mb-3 text-base font-bold" style={{ color: 'var(--text-primary)' }}>
              {t.w06.waterfallTitle}
            </h2>
            <div className="space-y-1">
              <WaterfallRow
                label="Buyer Order Value"
                paise={item.waterfall.order_value_paise}
                maxPaise={item.waterfall.order_value_paise}
                barColor="var(--primary-500)"
              />
              <WaterfallRow
                label="− Materials"
                paise={item.waterfall.materials_paise}
                maxPaise={item.waterfall.order_value_paise}
                barColor="#D97706"
              />
              <WaterfallRow
                label="− Other Expenses"
                paise={item.waterfall.other_expenses_paise}
                maxPaise={item.waterfall.order_value_paise}
                barColor="var(--warning-500)"
              />
              <WaterfallRow
                label="− Group Fund"
                paise={item.waterfall.group_fund_paise}
                maxPaise={item.waterfall.order_value_paise}
                barColor="var(--info-500)"
              />
              <WaterfallRow
                label="− Leader Stipend"
                paise={item.waterfall.leader_stipend_paise}
                maxPaise={item.waterfall.order_value_paise}
                barColor="var(--primary-300)"
              />
              <div className="my-2 border-t" style={{ borderColor: 'var(--border)' }} />
              <WaterfallRow
                label="= Member Payout Pool"
                paise={item.waterfall.pool_paise}
                maxPaise={item.waterfall.order_value_paise}
                barColor="var(--success-500)"
              />
            </div>
          </div>

          <div className="kuralvi-card flex flex-wrap items-center justify-between gap-3 p-5">
            <div>
              <div className="text-sm font-bold">Buyer Payment &amp; Net Settlement</div>
              <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                Total Gross: {formatPaiseInr(item.total_gross_paise)} · Total Net:{' '}
                {formatPaiseInr(item.total_net_paise)} · Residual to Fund:{' '}
                {formatPaiseInr(item.residual_to_fund_paise)}
              </div>
            </div>
            <StatusChip
              kind={item.payout_batch?.status === 'done' ? 'paidSimulated' : 'waiting'}
            />
          </div>
        </>
      )}
    </div>
  );
}
