import { CheckCircle2, Circle, Lock } from 'lucide-react';

export interface QuorumChecklistItem {
  label: string;
  actor: string;
  completed: boolean;
}

export interface QuorumChecklistProps {
  items: QuorumChecklistItem[];
  primaryLabel: string;
  disabledReason: string | null;
  onPrimaryPressed: (() => void) | null;
  busy?: boolean;
}

export function QuorumChecklist({
  items,
  primaryLabel,
  disabledReason,
  onPrimaryPressed,
  busy = false,
}: QuorumChecklistProps) {
  return (
    <div className="kuralvi-card p-5">
      <h2
        className="mb-3 text-base font-bold"
        style={{ color: 'var(--text-primary)' }}
      >
        Group Approval Quorum
      </h2>
      <ul className="divide-y" style={{ borderColor: 'var(--border)' }}>
        {items.map((item) => (
          <li
            key={item.label}
            className="flex items-center justify-between gap-4 py-3"
          >
            <div className="flex items-center gap-3">
              {item.completed ? (
                <CheckCircle2
                  className="h-5 w-5 shrink-0"
                  style={{ color: 'var(--success-500)' }}
                  aria-hidden="true"
                />
              ) : (
                <Circle
                  className="h-5 w-5 shrink-0"
                  style={{ color: 'var(--text-disabled)' }}
                  aria-hidden="true"
                />
              )}
              <div>
                <div
                  className="text-sm font-semibold"
                  style={{ color: 'var(--text-primary)' }}
                >
                  {item.label}
                </div>
                <div
                  className="text-xs"
                  style={{ color: 'var(--text-secondary)' }}
                >
                  {item.actor}
                </div>
              </div>
            </div>
            <span
              className="rounded-full px-2.5 py-0.5 text-xs font-semibold"
              style={{
                backgroundColor: item.completed
                  ? 'var(--success-100)'
                  : 'var(--warning-100)',
                color: item.completed
                  ? 'var(--success-500)'
                  : 'var(--warning-500)',
              }}
            >
              {item.completed ? 'Done' : 'Pending'}
            </span>
          </li>
        ))}
      </ul>

      {disabledReason && (
        <div
          className="mt-4 flex items-center gap-2 rounded-xl px-3.5 py-2.5 text-xs font-semibold"
          style={{
            backgroundColor: 'var(--warning-100)',
            color: 'var(--warning-500)',
          }}
        >
          <Lock className="h-4 w-4 shrink-0" aria-hidden="true" />
          <span>{disabledReason}</span>
        </div>
      )}

      <div className="mt-4 flex justify-end">
        <button
          type="button"
          disabled={!onPrimaryPressed || busy}
          onClick={onPrimaryPressed ?? undefined}
          className="inline-flex h-11 items-center justify-center gap-2 rounded-full px-6 text-sm font-bold text-white transition-opacity disabled:opacity-45"
          style={{ backgroundColor: 'var(--primary-500)' }}
        >
          {primaryLabel}
        </button>
      </div>
    </div>
  );
}
