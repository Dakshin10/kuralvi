import { useState, type FormEvent } from 'react';
import { useNavigate } from 'react-router-dom';
import { ApiError } from '../api/types';
import { useApp } from '../context/AppContext';
import { getTranslations } from '../i18n/translations';

export function LoginPage() {
  const { api, setSession, locale } = useApp();
  const t = getTranslations(locale);
  const navigate = useNavigate();

  const [phone, setPhone] = useState('+919000001000');
  const [otp, setOtp] = useState('');
  const [otpBanner, setOtpBanner] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  async function handleRequestOtp() {
    if (busy) return;
    setBusy(true);
    setError(null);
    try {
      const res = await api.requestOtp(phone.trim());
      setOtp(res.demo_otp);
      setOtpBanner(`${res.disclaimer} · Demo code: ${res.demo_otp}`);
    } catch (err) {
      setError(err instanceof ApiError ? err.message : String(err));
    } finally {
      setBusy(false);
    }
  }

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    if (busy) return;
    setBusy(true);
    setError(null);
    try {
      const res = await api.verifyOtp({
        phoneE164: phone.trim(),
        otp: otp.trim() || '123456',
        deviceId: 'web_dashboard_browser',
      });
      const displayName =
        res.role === 'operator'
          ? 'Selvi (Operator)'
          : res.role === 'approver'
            ? 'Selvi (Approver)'
            : 'Kavitha';
      setSession({
        accessToken: res.access_token,
        profileId: res.profile_id,
        groupId: res.group_id,
        role: res.role,
        displayName,
      });
      navigate('/', { replace: true });
    } catch (err) {
      setError(err instanceof ApiError ? err.message : String(err));
    } finally {
      setBusy(false);
    }
  }

  return (
    <div
      className="flex min-h-screen items-center justify-center p-4"
      style={{ backgroundColor: 'var(--primary-50)' }}
    >
      <div className="kuralvi-card w-full max-w-md p-6 sm:p-8">
        <div className="mb-1 flex items-center gap-2.5">
          <span
            className="inline-flex h-9 w-9 items-center justify-center rounded-xl text-base font-bold text-white"
            style={{ backgroundColor: 'var(--coral-500)' }}
          >
            கு
          </span>
          <h1
            className="text-2xl font-bold"
            style={{ color: 'var(--text-primary)' }}
          >
            {t.w01.title}
          </h1>
        </div>
        <p className="text-xs" style={{ color: 'var(--text-secondary)' }}>
          {t.w01.subtitle}
        </p>

        <div
          data-testid="w01-simulated-otp-banner"
          className="mt-4 rounded-xl px-3.5 py-2.5 text-xs font-bold"
          style={{
            backgroundColor: 'var(--warning-100)',
            color: 'var(--warning-500)',
          }}
        >
          {otpBanner ?? t.w01.simulatedBanner}
        </div>

        <div className="mt-4 flex flex-wrap gap-2">
          <button
            type="button"
            data-testid="w01-preset-leader"
            onClick={() => setPhone('+919000001000')}
            className="rounded-full border px-3 py-1.5 text-xs font-semibold transition-colors hover:bg-[#EEF7F2]"
            style={{
              borderColor: 'var(--border)',
              color: 'var(--primary-700)',
            }}
          >
            Kavitha (Leader)
          </button>
          <button
            type="button"
            data-testid="w01-preset-operator"
            onClick={() => setPhone('+919000001014')}
            className="rounded-full border px-3 py-1.5 text-xs font-semibold transition-colors hover:bg-[#EEF7F2]"
            style={{
              borderColor: 'var(--border)',
              color: 'var(--primary-700)',
            }}
          >
            Selvi (Café Operator)
          </button>
        </div>

        <form onSubmit={handleSubmit} className="mt-4 space-y-3.5">
          <div>
            <label
              htmlFor="w01-phone"
              className="mb-1 block text-xs font-semibold"
              style={{ color: 'var(--text-secondary)' }}
            >
              {t.w01.phoneLabel}
            </label>
            <input
              id="w01-phone"
              data-testid="w01-phone-field"
              value={phone}
              onChange={(e) => setPhone(e.target.value)}
              className="h-11 w-full rounded-xl border bg-white px-3 text-sm outline-none focus:border-[#2E8A63]"
              style={{ borderColor: 'var(--border)' }}
            />
          </div>

          <div>
            <label
              htmlFor="w01-otp"
              className="mb-1 block text-xs font-semibold"
              style={{ color: 'var(--text-secondary)' }}
            >
              {t.w01.otpLabel}
            </label>
            <div className="flex gap-2">
              <input
                id="w01-otp"
                data-testid="w01-otp-field"
                value={otp}
                onChange={(e) => setOtp(e.target.value)}
                placeholder="123456"
                className="h-11 flex-1 rounded-xl border bg-white px-3 text-sm outline-none focus:border-[#2E8A63]"
                style={{ borderColor: 'var(--border)' }}
              />
              <button
                type="button"
                data-testid="w01-request-otp-btn"
                disabled={busy}
                onClick={() => void handleRequestOtp()}
                className="h-11 rounded-xl border px-4 text-xs font-bold transition-colors hover:bg-[#EEF7F2] disabled:opacity-50"
                style={{
                  borderColor: 'var(--primary-500)',
                  color: 'var(--primary-700)',
                }}
              >
                {t.w01.requestOtp}
              </button>
            </div>
          </div>

          {error && (
            <p className="text-xs font-semibold" style={{ color: 'var(--danger-500)' }}>
              {error}
            </p>
          )}

          <button
            type="submit"
            data-testid="w01-verify-btn"
            disabled={busy}
            className="h-11 w-full rounded-full text-sm font-bold text-white transition-opacity hover:opacity-95 disabled:opacity-50"
            style={{ backgroundColor: 'var(--primary-500)' }}
          >
            {busy ? t.w01.signingIn : t.w01.signIn}
          </button>
        </form>
      </div>
    </div>
  );
}
