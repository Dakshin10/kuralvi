import { ChevronRight } from 'lucide-react';
import type { ReactNode } from 'react';

export type TileTone = 'mint' | 'aqua' | 'peach' | 'cream';

const TONE_BG: Record<TileTone, string> = {
  mint: 'var(--tile-mint)',
  aqua: 'var(--tile-aqua)',
  peach: 'var(--tile-peach)',
  cream: 'var(--tile-cream)',
};

export interface KpiTileProps {
  label: string;
  value: string;
  icon: ReactNode;
  tone?: TileTone;
  subline?: string;
  onClick?: () => void;
  valueColor?: string;
  'data-testid'?: string;
}

export function KpiTile({
  label,
  value,
  icon,
  tone = 'mint',
  subline,
  onClick,
  valueColor,
  'data-testid': testId,
}: KpiTileProps) {
  const content = (
    <div className="flex flex-col gap-2 text-left">
      <div className="flex items-center justify-between gap-2">
        <div className="flex items-center gap-2">
          <span
            className="inline-flex h-8 w-8 items-center justify-center rounded-xl bg-white/80"
            style={{ color: 'var(--primary-700)' }}
          >
            {icon}
          </span>
          <span
            className="text-xs font-semibold"
            style={{ color: 'var(--text-secondary)' }}
          >
            {label}
          </span>
        </div>
        {onClick && (
          <ChevronRight
            className="h-4 w-4 shrink-0"
            style={{ color: 'var(--text-secondary)' }}
            aria-hidden="true"
          />
        )}
      </div>
      <div
        className="font-display text-3xl font-bold tracking-tight"
        style={{ color: valueColor ?? 'var(--text-primary)' }}
      >
        {value}
      </div>
      {subline && (
        <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
          {subline}
        </div>
      )}
    </div>
  );

  const baseClass =
    'rounded-2xl border p-4 transition-transform duration-150 focus:outline-none focus-visible:ring-2';
  const style = {
    backgroundColor: TONE_BG[tone],
    borderColor: 'var(--border)',
    boxShadow: 'var(--shadow-card)',
  };

  if (onClick) {
    return (
      <button
        type="button"
        data-testid={testId}
        onClick={onClick}
        className={`${baseClass} w-full hover:-translate-y-0.5`}
        style={style}
      >
        {content}
      </button>
    );
  }

  return (
    <div data-testid={testId} className={baseClass} style={style}>
      {content}
    </div>
  );
}
