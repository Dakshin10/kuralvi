import { ShieldCheck, Sparkles } from 'lucide-react';
import { useState, type FormEvent } from 'react';
import { useNavigate } from 'react-router-dom';
import { ApiError } from '../api/types';
import { useApp } from '../context/AppContext';
import { getTranslations } from '../i18n/translations';

export function LoginPage() {
  const { api, setSession, enterDemoMode, locale } = useApp();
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
      if (res.role !== 'leader') {
        setError('This web dashboard is for the Group Leader only.');
        return;
      }
      setSession({
        accessToken: res.access_token,
        profileId: res.profile_id,
        groupId: res.group_id,
        role: res.role,
        displayName: 'Kavitha',
      });
      navigate('/', { replace: true });
    } catch (err) {
      setError(err instanceof ApiError ? err.message : String(err));
    } finally {
      setBusy(false);
    }
  }

  function handleDemoLaunch() {
    enterDemoMode();
    navigate('/', { replace: true });
  }

  return (
    <div
      className="flex min-h-screen items-center justify-center p-4"
      style={{ background: 'linear-gradient(155deg, #EEF7F2 0%, #F6F7F4 60%, #FDEDE4 100%)' }}
    >
      <div className="kuralvi-card w-full max-w-md p-6 sm:p-8">
        <div className="mb-1 flex items-center gap-3">
          <span
            className="inline-flex h-10 w-10 items-center justify-center rounded-2xl text-lg font-bold text-white"
            style={{ backgroundColor: 'var(--coral-500)' }}
          >
            கு
          </span>
          <div>
            <h1 className="font-display text-2xl font-bold" style={{ color: 'var(--text-primary)' }}>
              {t.w01.title}
            </h1>
            <p className="text-xs" style={{ color: 'var(--text-secondary)' }}>
              {t.w01.subtitle}
            </p>
          </div>
        </div>

        <div
          className="mt-4 flex items-center gap-2 rounded-xl px-3.5 py-2.5 text-xs font-bold"
          style={{ backgroundColor: 'var(--tile-mint)', color: 'var(--primary-700)' }}
        >
          <ShieldCheck className="h-4 w-4 shrink-0" aria-hidden="true" />
          <span>Group Leader Portal · Full SHG Management</span>
        </div>

        <div
          data-testid="w01-simulated-otp-banner"
          className="mt-3 rounded-xl px-3.5 py-2.5 text-xs font-bold"
          style={{
            backgroundColor: 'var(--warning-100)',
            color: 'var(--warning-500)',
          }}
        >
          {otpBanner ?? t.w01.simulatedBanner}
        </div>

        <div className="mt-4 flex flex-wrap items-center gap-2">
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
            Kavitha (Group Leader)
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
              className="k-input h-11 w-full"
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
                className="k-input h-11 flex-1"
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
            className="k-btn k-btn-primary h-11 w-full"
          >
            {busy ? t.w01.signingIn : t.w01.signIn}
          </button>
        </form>

        <div className="my-4 flex items-center gap-3 text-xs" style={{ color: 'var(--text-secondary)' }}>
          <span className="h-px flex-1" style={{ backgroundColor: 'var(--border)' }} />
          <span>or explore offline</span>
          <span className="h-px flex-1" style={{ backgroundColor: 'var(--border)' }} />
        </div>

        <button
          type="button"
          data-testid="w01-demo-btn"
          onClick={handleDemoLaunch}
          className="k-btn k-btn-coral h-11 w-full"
        >
          <Sparkles className="h-4 w-4" aria-hidden="true" />
          Launch Interactive Leader Demo
        </button>
      </div>
    </div>
  );
}
