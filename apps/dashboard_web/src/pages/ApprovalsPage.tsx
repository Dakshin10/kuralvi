import { useQuery, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { ApiError, type PayoutBatchDto } from '../api/types';
import { QuorumChecklist } from '../components/QuorumChecklist';
import { StatusChip } from '../components/StatusChip';
import { useApp } from '../context/AppContext';
import { formatPaiseInr } from '../domain/money';
import { getTranslations } from '../i18n/translations';

export function ApprovalsPage() {
  const { api, locale, session, isOnline } = useApp();
  const t = getTranslations(locale);
  const queryClient = useQueryClient();

  const [releasing, setReleasing] = useState(false);
  const [releaseError, setReleaseError] = useState<string | null>(null);
  const [releasedBatch, setReleasedBatch] = useState<PayoutBatchDto | null>(null);

  const isLeader = session?.role === 'leader';

  const { data, isLoading, error } = useQuery({
    queryKey: ['dashboard-ledgers'],
    queryFn: () => api.getLedgers(),
    enabled: Boolean(session),
  });

  if (isLoading) {
    return (
      <div className="flex h-64 items-center justify-center text-sm" style={{ color: 'var(--text-secondary)' }}>
        Loading approvals…
      </div>
    );
  }

  if (error || !data) {
    return (
      <div className="kuralvi-card p-6 text-sm" style={{ color: 'var(--danger-500)' }}>
        Error loading approvals:{' '}
        {error instanceof Error ? error.message : String(error)}
      </div>
    );
  }

  const item = data.items[0] ?? null;
  const batch = releasedBatch ?? item?.payout_batch ?? null;

  async function handleRelease(ledgerId: string) {
    if (releasing || !isOnline) return;
    setReleasing(true);
    setReleaseError(null);
    try {
      const next = await api.releasePayout(ledgerId);
      setReleasedBatch(next);
      await queryClient.invalidateQueries({ queryKey: ['dashboard-ledgers'] });
    } catch (err) {
      if (err instanceof ApiError) {
        setReleaseError(`${err.code}: ${err.message}`);
      } else {
        setReleaseError(String(err));
      }
    } finally {
      setReleasing(false);
    }
  }

  return (
    <div className="space-y-4">
      <h1 className="text-2xl font-bold" style={{ color: 'var(--text-primary)' }}>
        {t.w07.title}
      </h1>

      <div
        data-testid="w07-simulated-disclaimer"
        className="rounded-2xl px-4 py-3 text-sm font-bold"
        style={{
          backgroundColor: 'var(--info-100)',
          color: 'var(--info-500)',
        }}
      >
        {data.disclaimer}
      </div>

      {!item ? (
        <div className="kuralvi-card p-6 text-sm" style={{ color: 'var(--text-secondary)' }}>
          No ledger awaiting approval.
        </div>
      ) : (
        <>
          <QuorumChecklist
            items={[
              {
                label: 'Server verification',
                actor: item.verified ? 'Hash matched' : 'Needs verify',
                completed: item.verified,
              },
              {
                label: 'Leader approval',
                actor: 'Group Leader',
                completed: item.quorum.leader_approved,
              },
              {
                label: 'Second approver (≠ leader)',
                actor: 'Second Approver',
                completed: item.quorum.second_approver_approved,
              },
              {
                label: `Member acknowledgements (${item.quorum.effective_acks}/${item.quorum.required_acks})`,
                actor: `${item.quorum.members_with_lines} members with lines`,
                completed: item.quorum.effective_acks >= item.quorum.required_acks,
              },
              {
                label: 'Dispute window closed & 0 open disputes',
                actor: `${item.quorum.open_disputes} open disputes`,
                completed:
                  item.quorum.dispute_window_closed &&
                  item.quorum.open_disputes === 0,
              },
            ]}
            primaryLabel={releasing ? t.w07.releasing : t.w07.releaseBtn}
            disabledReason={
              !isOnline
                ? 'Payout release is online-only.'
                : !isLeader
                  ? 'Only group leader can trigger payout release.'
                  : item.quorum.missing.length === 0
                    ? null
                    : `Waiting for: ${item.quorum.missing.join(', ')}`
            }
            busy={releasing}
            onPrimaryPressed={
              isOnline && isLeader && item.quorum.allowed && !releasing
                ? () => void handleRelease(item.ledger_id)
                : null
            }
          />

          {releaseError && (
            <p className="text-xs font-semibold" style={{ color: 'var(--danger-500)' }}>
              {releaseError}
            </p>
          )}

          <div className="space-y-3">
            <h2 className="text-base font-bold" style={{ color: 'var(--text-primary)' }}>
              {t.w07.txnsTitle}
            </h2>

            {!batch ? (
              <div className="kuralvi-card p-5 text-sm" style={{ color: 'var(--text-secondary)' }}>
                No payout batch released yet.
              </div>
            ) : (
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
                      <tr>
                        <th className="px-4 py-3">Member</th>
                        <th className="px-4 py-3 text-right">Amount</th>
                        <th className="px-4 py-3">Status</th>
                        <th className="px-4 py-3">Simulated Ref</th>
                        <th className="px-4 py-3 text-right">Attempts</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y" style={{ borderColor: 'var(--border)' }}>
                      {batch.txns.map((txn, idx) => (
                        <tr
                          key={txn.id}
                          style={{
                            backgroundColor: idx % 2 === 0 ? 'var(--surface)' : '#FCFBF8',
                          }}
                        >
                          <td className="px-4 py-3 font-medium">{txn.member_id}</td>
                          <td className="font-display px-4 py-3 text-right font-bold">
                            {formatPaiseInr(txn.amount_paise)}
                          </td>
                          <td className="px-4 py-3">
                            <StatusChip
                              kind={txn.status === 'done' ? 'paidSimulated' : 'waiting'}
                            />
                          </td>
                          <td className="px-4 py-3 font-mono text-xs">
                            {txn.provider_ref ?? '—'}
                          </td>
                          <td className="px-4 py-3 text-right">{txn.attempts}</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              </div>
            )}
          </div>
        </>
      )}
    </div>
  );
}
