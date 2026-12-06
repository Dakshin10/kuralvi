import { ArrowDownRight, ArrowUpRight, ChevronRight } from 'lucide-react';
import type { ReactNode } from 'react';

export type TileTone = 'mint' | 'aqua' | 'peach' | 'cream' | 'blush' | 'lilac';

const TONE_BG: Record<TileTone, string> = {
  mint: 'var(--tile-mint)',
  aqua: 'var(--tile-aqua)',
  peach: 'var(--tile-peach)',
  cream: 'var(--tile-cream)',
  blush: 'var(--tile-blush)',
  lilac: 'var(--tile-lilac)',
};

export interface KpiTileProps {
  label: string;
  value: string;
  icon: ReactNode;
  tone?: TileTone;
  subline?: string;
  /** Change vs previous period, e.g. "+18%". Prefix decides the arrow. */
  delta?: string;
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
  delta,
  onClick,
  valueColor,
  'data-testid': testId,
}: KpiTileProps) {
  const down = delta?.trim().startsWith('-') ?? false;
  const content = (
    <>
      <span className="k-tile-icon">{icon}</span>
      <span className="min-w-0 flex-1">
        <span className="flex items-center justify-between gap-2">
          <span className="k-tile-label">{label}</span>
          {onClick && <ChevronRight className="h-4 w-4 shrink-0 opacity-60" aria-hidden="true" />}
        </span>
        <span className="k-tile-value block" style={valueColor ? { color: valueColor } : undefined}>
          {value}
        </span>
        {(subline || delta) && (
          <span className="k-tile-sub flex items-center gap-1.5">
            {delta && (
              <span
                className="inline-flex items-center gap-0.5 font-bold"
                style={{ color: down ? 'var(--danger-500)' : 'var(--success-500)' }}
              >
                {down ? (
                  <ArrowDownRight className="h-3.5 w-3.5" aria-hidden="true" />
                ) : (
                  <ArrowUpRight className="h-3.5 w-3.5" aria-hidden="true" />
                )}
                {delta}
              </span>
            )}
            {subline && <span>{subline}</span>}
          </span>
        )}
      </span>
    </>
  );

  const style = { backgroundColor: TONE_BG[tone] };

  if (onClick) {
    return (
      <button type="button" data-testid={testId} onClick={onClick} className="k-tile" style={style}>
        {content}
      </button>
    );
  }

  return (
    <div data-testid={testId} className="k-tile" style={style}>
      {content}
    </div>
  );
}
