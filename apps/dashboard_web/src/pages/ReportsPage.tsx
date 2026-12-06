import { useQuery } from '@tanstack/react-query';
import { Check, Copy, Download } from 'lucide-react';
import { useMemo, useState } from 'react';
import {
  Bar,
  BarChart,
  CartesianGrid,
  Legend,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import { useApp } from '../context/AppContext';
import { getTranslations } from '../i18n/translations';

export function ReportsPage() {
  const { api, locale, session } = useApp();
  const t = getTranslations(locale);
  const [copied, setCopied] = useState(false);

  const { data: orders = [] } = useQuery({
    queryKey: ['dashboard-orders'],
    queryFn: () => api.getOrders(),
    enabled: Boolean(session),
  });

  const csvLines = useMemo(() => {
    const header = 'order_id,product,quantity,completed,value_inr,deadline,status';
    const rows = orders.map(
      (o) =>
        `${o.id},${o.product_name},${o.quantity},${o.completed_units},${Math.trunc(
          o.order_value_paise / 100,
        )},${o.deadline},${o.status}`,
    );
    return [header, ...rows].join('\n');
  }, [orders]);

  async function handleCopy() {
    try {
      await navigator.clipboard?.writeText(csvLines);
      setCopied(true);
      window.setTimeout(() => setCopied(false), 2000);
    } catch {
      setCopied(true);
    }
  }

  function handleDownload() {
    const blob = new Blob([csvLines], { type: 'text/csv;charset=utf-8' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'kuralvi_orders_report.csv';
    a.click();
    URL.revokeObjectURL(url);
  }

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h1 className="text-2xl font-bold" style={{ color: 'var(--text-primary)' }}>
          {t.w08.title}
        </h1>
        <div className="flex items-center gap-2">
          <button
            type="button"
            onClick={() => void handleCopy()}
            className="inline-flex h-10 items-center gap-1.5 rounded-full px-4 text-xs font-bold text-white"
            style={{ backgroundColor: 'var(--primary-500)' }}
          >
            {copied ? (
              <Check className="h-3.5 w-3.5" aria-hidden="true" />
            ) : (
              <Copy className="h-3.5 w-3.5" aria-hidden="true" />
            )}
            <span>{copied ? t.w08.copied : t.w08.copyCsv}</span>
          </button>
          <button
            type="button"
            onClick={handleDownload}
            className="inline-flex h-10 items-center gap-1.5 rounded-full border bg-white px-4 text-xs font-bold hover:bg-[#EEF7F2]"
            style={{ borderColor: 'var(--border)', color: 'var(--primary-700)' }}
          >
            <Download className="h-3.5 w-3.5" aria-hidden="true" />
            <span>{t.w08.downloadCsv}</span>
          </button>
        </div>
      </div>

      {orders.length > 0 && (
        <div className="kuralvi-card p-5">
          <h2 className="mb-4 text-base font-bold" style={{ color: 'var(--text-primary)' }}>
            Order Production vs Target
          </h2>
          <div className="h-64 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={orders}>
                <CartesianGrid strokeDasharray="3 3" stroke="#ECE6DC" />
                <XAxis dataKey="product_name" tick={{ fontSize: 12 }} />
                <YAxis tick={{ fontSize: 12 }} />
                <Tooltip />
                <Legend />
                <Bar dataKey="quantity" name="Target Qty" fill="#ADDAC3" radius={[6, 6, 0, 0]} />
                <Bar
                  dataKey="completed_units"
                  name="Completed"
                  fill="#2E8A63"
                  radius={[6, 6, 0, 0]}
                />
              </BarChart>
            </ResponsiveContainer>
          </div>
        </div>
      )}

      <div className="kuralvi-card p-5">
        <pre
          data-testid="w08-csv-preview"
          className="overflow-x-auto whitespace-pre-wrap font-mono text-xs"
          style={{ color: 'var(--text-secondary)' }}
        >
          {csvLines}
        </pre>
      </div>
    </div>
  );
}
