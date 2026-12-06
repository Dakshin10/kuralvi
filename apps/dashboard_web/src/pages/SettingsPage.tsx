import { Info } from 'lucide-react';
import { useApp } from '../context/AppContext';
import { getTranslations } from '../i18n/translations';

const DISCLOSURES = [
  {
    title: 'OTP Sign-In (Simulated)',
    body: 'Prototype uses fixed demo OTP 123456 instead of SMS carrier OTP.',
  },
  {
    title: 'UPI Payouts (Simulated — no real money moved)',
    body: 'SIMULATED_UPI generates synthetic SIM_UPI_* references and never moves real funds or stores full VPA IDs.',
  },
  {
    title: 'Buyer Notification Sandbox',
    body: 'Buyer deadline-extension messages are stored in Sandbox status and are not sent via WhatsApp/SMS.',
  },
  {
    title: 'LokOS Integration (Simulated / Sandbox)',
    body: 'Federation/MIS sync uses a local Sandbox format and does not transmit live records to SRLM LokOS servers.',
  },
  {
    title: 'Groq Cloud LLM & Whisper STT (USA)',
    body: 'Used strictly when Cloud AI consent is enabled for hard utterances, explanations, and coordinator fallback. Voice is not stored by Kuralvi and Groq API data is not used for model training.',
  },
  {
    title: 'Lyzr Studio Web Coordinator',
    body: 'Receives PII-minimized read-only snapshots (entity IDs, first names, unit counts, totals) excluding phone numbers and PINs; never computes money or writes.',
  },
];

export function SettingsPage() {
  const { isOnline, setIsOnline, apiBaseUrl, locale } = useApp();
  const t = getTranslations(locale);

  return (
    <div className="space-y-6">
      <h1 className="text-2xl font-bold" style={{ color: 'var(--text-primary)' }}>
        {t.w11.title}
      </h1>

      <div className="kuralvi-card divide-y" style={{ borderColor: 'var(--border)' }}>
        <div className="flex items-center justify-between gap-4 p-5">
          <div>
            <div className="text-sm font-bold" style={{ color: 'var(--text-primary)' }}>
              {t.w11.connectivityTitle}
            </div>
            <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
              {isOnline ? t.w11.onlineDesc : t.w11.offlineDesc}
            </div>
          </div>
          <label className="inline-flex cursor-pointer items-center gap-2">
            <input
              type="checkbox"
              role="switch"
              data-testid="w11-online-toggle"
              aria-label={t.w11.connectivityTitle}
              checked={isOnline}
              onChange={(e) => setIsOnline(e.target.checked)}
              className="h-5 w-5 accent-[#2E8A63]"
            />
            <span className="text-xs font-bold">
              {isOnline ? 'Online' : 'Offline'}
            </span>
          </label>
        </div>

        <div className="p-5">
          <div className="text-sm font-bold" style={{ color: 'var(--text-primary)' }}>
            {t.w11.apiBaseUrlLabel}
          </div>
          <div className="mt-1 font-mono text-xs" style={{ color: 'var(--text-secondary)' }}>
            {apiBaseUrl}
          </div>
        </div>
      </div>

      <section className="space-y-3">
        <h2 className="text-base font-bold" style={{ color: 'var(--text-primary)' }}>
          {t.w11.disclosuresHeading}
        </h2>
        <div className="kuralvi-card divide-y" style={{ borderColor: 'var(--border)' }}>
          {DISCLOSURES.map((d) => (
            <div key={d.title} className="flex items-start gap-3 p-4">
              <Info
                className="mt-0.5 h-4 w-4 shrink-0"
                style={{ color: 'var(--primary-600)' }}
                aria-hidden="true"
              />
              <div>
                <div className="text-sm font-semibold" style={{ color: 'var(--text-primary)' }}>
                  {d.title}
                </div>
                <div className="mt-0.5 text-xs" style={{ color: 'var(--text-secondary)' }}>
                  {d.body}
                </div>
              </div>
            </div>
          ))}
        </div>
      </section>
    </div>
  );
}
