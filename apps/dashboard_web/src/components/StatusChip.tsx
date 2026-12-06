import {
  AlertTriangle,
  CheckCircle2,
  Clock,
  Info,
  PackageCheck,
  ShieldAlert,
  Sparkles,
} from 'lucide-react';
import type { ReactNode } from 'react';

export type StatusKind =
  | 'onTrack'
  | 'behind'
  | 'paidSimulated'
  | 'waiting'
  | 'verified'
  | 'unverified'
  | 'inProgress'
  | 'completed'
  | 'overdue'
  | 'pending'
  | 'ok'
  | 'thin'
  | 'loss'
  | 'new'
  | 'dueSoon'
  | 'delivered';

interface StatusStyle {
  bg: string;
  fg: string;
  defaultLabel: string;
  icon: ReactNode;
}

const STYLES: Record<StatusKind, StatusStyle> = {
  onTrack: {
    bg: 'var(--success-100)',
    fg: 'var(--success-500)',
    defaultLabel: 'On track',
    icon: <CheckCircle2 className="h-3.5 w-3.5" aria-hidden="true" />,
  },
  behind: {
    bg: 'var(--danger-100)',
    fg: 'var(--danger-500)',
    defaultLabel: 'Behind',
    icon: <AlertTriangle className="h-3.5 w-3.5" aria-hidden="true" />,
  },
  paidSimulated: {
    bg: 'var(--success-100)',
    fg: 'var(--success-500)',
    defaultLabel: 'Paid (Simulated)',
    icon: <CheckCircle2 className="h-3.5 w-3.5" aria-hidden="true" />,
  },
  waiting: {
    bg: 'var(--warning-100)',
    fg: 'var(--warning-500)',
    defaultLabel: 'Waiting',
    icon: <Clock className="h-3.5 w-3.5" aria-hidden="true" />,
  },
  verified: {
    bg: 'var(--success-100)',
    fg: 'var(--success-500)',
    defaultLabel: 'Verified ✓',
    icon: <CheckCircle2 className="h-3.5 w-3.5" aria-hidden="true" />,
  },
  unverified: {
    bg: 'var(--warning-100)',
    fg: 'var(--warning-500)',
    defaultLabel: 'Unverified / Mismatch',
    icon: <ShieldAlert className="h-3.5 w-3.5" aria-hidden="true" />,
  },
  inProgress: {
    bg: 'var(--info-100)',
    fg: 'var(--info-500)',
    defaultLabel: 'In Progress',
    icon: <Sparkles className="h-3.5 w-3.5" aria-hidden="true" />,
  },
  completed: {
    bg: 'var(--success-100)',
    fg: 'var(--success-500)',
    defaultLabel: 'Completed',
    icon: <PackageCheck className="h-3.5 w-3.5" aria-hidden="true" />,
  },
  overdue: {
    bg: 'var(--danger-100)',
    fg: 'var(--danger-500)',
    defaultLabel: 'Overdue',
    icon: <AlertTriangle className="h-3.5 w-3.5" aria-hidden="true" />,
  },
  pending: {
    bg: 'var(--warning-100)',
    fg: 'var(--warning-500)',
    defaultLabel: 'Pending',
    icon: <Clock className="h-3.5 w-3.5" aria-hidden="true" />,
  },
  ok: {
    bg: 'var(--success-100)',
    fg: 'var(--success-500)',
    defaultLabel: 'Healthy Margin (OK)',
    icon: <CheckCircle2 className="h-3.5 w-3.5" aria-hidden="true" />,
  },
  thin: {
    bg: 'var(--warning-100)',
    fg: 'var(--warning-500)',
    defaultLabel: 'Thin Margin (THIN)',
    icon: <Info className="h-3.5 w-3.5" aria-hidden="true" />,
  },
  loss: {
    bg: 'var(--danger-100)',
    fg: 'var(--danger-500)',
    defaultLabel: 'Loss (LOSS)',
    icon: <AlertTriangle className="h-3.5 w-3.5" aria-hidden="true" />,
  },
  new: {
    bg: 'var(--info-100)',
    fg: 'var(--info-500)',
    defaultLabel: 'New',
    icon: <Sparkles className="h-3.5 w-3.5" aria-hidden="true" />,
  },
  dueSoon: {
    bg: 'var(--warning-100)',
    fg: 'var(--warning-500)',
    defaultLabel: 'Due soon',
    icon: <Clock className="h-3.5 w-3.5" aria-hidden="true" />,
  },
  delivered: {
    bg: 'var(--tile-lilac)',
    fg: 'var(--tile-lilac-fg)',
    defaultLabel: 'Delivered',
    icon: <PackageCheck className="h-3.5 w-3.5" aria-hidden="true" />,
  },
};

export interface StatusChipProps {
  kind: StatusKind;
  label?: string;
  'data-testid'?: string;
}

export function StatusChip({ kind, label, 'data-testid': testId }: StatusChipProps) {
  const s = STYLES[kind];
  return (
    <span
      data-testid={testId}
      className="k-chip"
      style={{ backgroundColor: s.bg, color: s.fg }}
    >
      {s.icon}
      <span>{label ?? s.defaultLabel}</span>
    </span>
  );
}
