import { useQuery } from '@tanstack/react-query';
import {
  createColumnHelper,
  flexRender,
  getCoreRowModel,
  getSortedRowModel,
  type SortingState,
  useReactTable,
} from '@tanstack/react-table';
import { ArrowUpDown } from 'lucide-react';
import { useMemo, useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import type { DashboardMemberItemDto } from '../api/types';
import { MemberAvatar } from '../components/MemberAvatar';
import { useApp } from '../context/AppContext';
import { formatPaiseInr } from '../domain/money';
import { getTranslations } from '../i18n/translations';

const columnHelper = createColumnHelper<DashboardMemberItemDto>();

export function MembersPage() {
  const { memberId } = useParams<{ memberId?: string }>();
  const { api, locale, session } = useApp();
  const t = getTranslations(locale);
  const navigate = useNavigate();
  const isTa = locale === 'ta';
  const [sorting, setSorting] = useState<SortingState>([]);

  const { data: members = [], isLoading, error } = useQuery({
    queryKey: ['dashboard-members'],
    queryFn: () => api.getMembers(),
    enabled: Boolean(session),
  });

  const selected = useMemo(
    () => (memberId ? members.find((m) => m.id === memberId) ?? null : null),
    [members, memberId],
  );

  const columns = useMemo(
    () => [
      columnHelper.accessor((m) => (isTa ? m.display_name_ta : m.display_name), {
        id: 'name',
        header: 'Member',
        cell: (info) => {
          const m = info.row.original;
          return (
            <div className="flex items-center gap-3">
              <MemberAvatar id={m.id} name={m.display_name} />
              <div>
                <div className="font-semibold" style={{ color: 'var(--text-primary)' }}>
                  {isTa ? m.display_name_ta : m.display_name}
                </div>
                <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                  {isTa ? m.display_name : m.display_name_ta}
                </div>
              </div>
            </div>
          );
        },
      }),
      columnHelper.accessor('role', {
        header: 'Role',
        cell: (info) => (
          <span
            className="rounded-full px-2.5 py-0.5 text-xs font-bold capitalize"
            style={{
              backgroundColor: 'var(--primary-50)',
              color: 'var(--primary-700)',
            }}
          >
            {info.getValue()}
          </span>
        ),
      }),
      columnHelper.accessor('daily_rate_units', {
        header: 'Daily Rate',
        cell: (info) => `${info.getValue()}/d`,
      }),
      columnHelper.accessor('completed_units', {
        header: 'Assigned / Done',
        cell: (info) => {
          const m = info.row.original;
          return `${m.completed_units}/${m.assigned_units}`;
        },
      }),
      columnHelper.accessor('total_earned_paise', {
        header: 'Total Earned',
        cell: (info) => (
          <span className="font-display font-bold">
            {formatPaiseInr(info.getValue())}
          </span>
        ),
      }),
      columnHelper.accessor('cloud_ai_consented', {
        header: 'Cloud AI Consent',
        cell: (info) => (
          <span
            className="rounded-full px-2.5 py-0.5 text-xs font-semibold"
            style={{
              backgroundColor: info.getValue()
                ? 'var(--success-100)'
                : 'var(--warning-100)',
              color: info.getValue() ? 'var(--success-500)' : 'var(--warning-500)',
            }}
          >
            {info.getValue() ? 'Consented' : 'Off'}
          </span>
        ),
      }),
    ],
    [isTa],
  );

  const table = useReactTable({
    data: members,
    columns,
    state: { sorting },
    onSortingChange: setSorting,
    getCoreRowModel: getCoreRowModel(),
    getSortedRowModel: getSortedRowModel(),
  });

  if (isLoading) {
    return (
      <div className="flex h-64 items-center justify-center text-sm" style={{ color: 'var(--text-secondary)' }}>
        Loading members…
      </div>
    );
  }

  if (error) {
    return (
      <div className="kuralvi-card p-6 text-sm" style={{ color: 'var(--danger-500)' }}>
        Error loading members: {error instanceof Error ? error.message : String(error)}
      </div>
    );
  }

  return (
    <div className="space-y-4">
      <h1 className="text-2xl font-bold" style={{ color: 'var(--text-primary)' }}>
        {t.w05.title}
      </h1>

      {selected && (
        <div
          className="kuralvi-card flex flex-wrap items-center justify-between gap-3 p-4"
          style={{ backgroundColor: 'var(--primary-50)' }}
        >
          <div className="flex items-center gap-3">
            <MemberAvatar id={selected.id} name={selected.display_name} />
            <div>
              <div className="text-base font-bold">
                {isTa ? selected.display_name_ta : selected.display_name}
              </div>
              <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                Role: {selected.role} · Daily rate: {selected.daily_rate_units}/day · Earned:{' '}
                {formatPaiseInr(selected.total_earned_paise)}
              </div>
            </div>
          </div>
          <button
            type="button"
            onClick={() => navigate('/members')}
            className="rounded-full border bg-white px-3 py-1.5 text-xs font-bold"
            style={{ borderColor: 'var(--border)', color: 'var(--primary-700)' }}
          >
            {t.w05.allMembers}
          </button>
        </div>
      )}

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
              {table.getHeaderGroups().map((hg) => (
                <tr key={hg.id}>
                  {hg.headers.map((header) => (
                    <th key={header.id} className="px-4 py-3">
                      <button
                        type="button"
                        onClick={header.column.getToggleSortingHandler()}
                        className="inline-flex items-center gap-1 font-bold"
                      >
                        {flexRender(header.column.columnDef.header, header.getContext())}
                        <ArrowUpDown className="h-3 w-3 opacity-60" aria-hidden="true" />
                      </button>
                    </th>
                  ))}
                </tr>
              ))}
            </thead>
            <tbody className="divide-y" style={{ borderColor: 'var(--border)' }}>
              {table.getRowModel().rows.map((row, idx) => (
                <tr
                  key={row.id}
                  onClick={() => navigate(`/members/${row.original.id}`)}
                  className="cursor-pointer transition-colors hover:bg-[#EEF7F2]"
                  style={{
                    backgroundColor: idx % 2 === 0 ? 'var(--surface)' : '#FCFBF8',
                  }}
                >
                  {row.getVisibleCells().map((cell) => (
                    <td key={cell.id} className="px-4 py-3">
                      {flexRender(cell.column.columnDef.cell, cell.getContext())}
                    </td>
                  ))}
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
