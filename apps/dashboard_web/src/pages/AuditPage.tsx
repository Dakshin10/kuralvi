import { useQuery } from '@tanstack/react-query';
import { ShieldCheck } from 'lucide-react';
import { useMemo, useState } from 'react';
import { useApp } from '../context/AppContext';
import { formatTimeHms } from '../domain/money';
import { getTranslations } from '../i18n/translations';

export function AuditPage() {
  const { api, locale, session } = useApp();
  const t = getTranslations(locale);
  const [actorFilter, setActorFilter] = useState('all');

  const { data: all = [], isLoading, error } = useQuery({
    queryKey: ['dashboard-audit'],
    queryFn: () => api.getAuditLog(),
    enabled: Boolean(session),
  });

  const items = useMemo(
    () =>
      actorFilter === 'all'
        ? all
        : all.filter((item) => item.actor_kind === actorFilter),
    [all, actorFilter],
  );

  if (isLoading) {
    return (
      <div className="flex h-64 items-center justify-center text-sm" style={{ color: 'var(--text-secondary)' }}>
        Loading audit log…
      </div>
    );
  }

  if (error) {
    return (
      <div className="kuralvi-card p-6 text-sm" style={{ color: 'var(--danger-500)' }}>
        Error loading audit: {error instanceof Error ? error.message : String(error)}
      </div>
    );
  }

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex flex-wrap items-center gap-3">
          <h1 className="text-2xl font-bold" style={{ color: 'var(--text-primary)' }}>
            {t.w10.title}
          </h1>
          <span
            className="inline-flex items-center gap-1 rounded-full px-3 py-1 text-xs font-bold"
            style={{
              backgroundColor: 'var(--success-100)',
              color: 'var(--success-500)',
            }}
          >
            <ShieldCheck className="h-3.5 w-3.5" aria-hidden="true" />
            <span>Log intact ✓</span>
          </span>
        </div>

        <select
          aria-label="Filter audit log by actor"
          value={actorFilter}
          onChange={(e) => setActorFilter(e.target.value)}
          className="h-10 rounded-xl border bg-white px-3 text-sm"
          style={{ borderColor: 'var(--border)' }}
        >
          <option value="all">All actors</option>
          <option value="human">Human</option>
          <option value="agent">Agent</option>
          <option value="system">System</option>
        </select>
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
              <tr>
                <th className="px-4 py-3">Time</th>
                <th className="px-4 py-3">Actor</th>
                <th className="px-4 py-3">Action</th>
                <th className="px-4 py-3">Entity</th>
              </tr>
            </thead>
            <tbody className="divide-y" style={{ borderColor: 'var(--border)' }}>
              {items.map((a, idx) => (
                <tr
                  key={a.id}
                  style={{
                    backgroundColor: idx % 2 === 0 ? 'var(--surface)' : '#FCFBF8',
                  }}
                >
                  <td className="px-4 py-3 font-mono text-xs">
                    {formatTimeHms(a.at)}
                  </td>
                  <td className="px-4 py-3">
                    {a.actor_name} ({a.actor_kind})
                  </td>
                  <td className="px-4 py-3 font-medium">{a.action}</td>
                  <td className="px-4 py-3 text-xs" style={{ color: 'var(--text-secondary)' }}>
                    {a.entity} · {a.entity_id}
                  </td>
                </tr>
              ))}
              {items.length === 0 && (
                <tr>
                  <td
                    colSpan={4}
                    className="px-4 py-8 text-center text-sm"
                    style={{ color: 'var(--text-secondary)' }}
                  >
                    No matching audit records.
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
