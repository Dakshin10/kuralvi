import type { StatusKind } from '../components/StatusChip';
import type { DashboardOrderSummaryDto } from '../api/types';

const MS_PER_DAY = 86_400_000;
export const DUE_SOON_DAYS = 7;

/** Whole days from `today` to a YYYY-MM-DD deadline (negative = overdue). NaN-safe. */
export function daysUntil(deadline: string, now: number = Date.now()): number | null {
  const parsed = Date.parse(`${deadline}T00:00:00`);
  if (Number.isNaN(parsed)) return null;
  const today = new Date(now);
  today.setHours(0, 0, 0, 0);
  return Math.round((parsed - today.getTime()) / MS_PER_DAY);
}

export function daysLeftLabel(deadline: string, now?: number): string {
  const d = daysUntil(deadline, now);
  if (d === null) return '';
  if (d < 0) return `${-d} days overdue`;
  if (d === 0) return 'Due today';
  return `${d} days left`;
}

/** Visual status for an order row: real status, upgraded to overdue / due-soon when still open. */
export function orderStatusKind(
  o: Pick<DashboardOrderSummaryDto, 'status' | 'deadline'>,
  now?: number,
): { kind: StatusKind; label: string } {
  if (o.status === 'paid') return { kind: 'paidSimulated', label: 'Paid' };
  if (o.status === 'delivered') return { kind: 'delivered', label: 'Delivered' };
  if (o.status === 'completed') return { kind: 'completed', label: 'Completed' };
  const d = daysUntil(o.deadline, now);
  if (d !== null && d < 0) return { kind: 'overdue', label: 'Overdue' };
  if (d !== null && d <= DUE_SOON_DAYS) return { kind: 'dueSoon', label: 'Due soon' };
  if (o.status === 'inProgress') return { kind: 'inProgress', label: 'In Progress' };
  return { kind: 'new', label: 'New' };
}

export const ORDER_PIPELINE = ['New', 'In Progress', 'Completed', 'Delivered', 'Paid'] as const;

export function pipelineIndex(status: string): number {
  switch (status) {
    case 'paid':
      return 4;
    case 'delivered':
      return 3;
    case 'completed':
      return 2;
    case 'inProgress':
      return 1;
    default:
      return 0;
  }
}

export function formatDeadline(deadline: string): string {
  const parsed = Date.parse(`${deadline}T00:00:00`);
  if (Number.isNaN(parsed)) return deadline;
  return new Date(parsed).toLocaleDateString('en-IN', { day: '2-digit', month: 'short', year: 'numeric' });
}

/** Integer rupees (display only) from paise, for chart axes. */
export function paiseToRupees(paise: number): number {
  return Math.trunc(paise / 100);
}
