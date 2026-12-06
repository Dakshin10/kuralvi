import { useQueryClient } from '@tanstack/react-query';
import { Send, Smartphone, Sparkles, X } from 'lucide-react';
import { useState, type FormEvent } from 'react';
import { ApiError, type DashboardSummaryDto } from '../api/types';
import { useApp } from '../context/AppContext';
import { getTranslations } from '../i18n/translations';

const QUICK_CHIPS = [
  'How is our current order progressing?',
  'Suggest a plan to meet the deadline.',
  "Summarize this month's earnings.",
] as const;

function providerFooterLabel(provider: string | null): string | null {
  switch (provider) {
    case 'lyzr':
      return 'Kuralvi AI - Lyzr';
    case 'groq':
      return 'Groq (fallback)';
    case 'static':
      return 'Static fallback (AI unreachable)';
    default:
      return null;
  }
}

export function AiCoordinatorRail({
  summary,
  onClose,
}: {
  summary?: DashboardSummaryDto;
  onClose?: () => void;
}) {
  const {
    api,
    locale,
    isOnline,
    chatMessages,
    addChatMessage,
    markSentToPhone,
    lastAiProvider,
    setLastAiProvider,
  } = useApp();
  const t = getTranslations(locale);
  const queryClient = useQueryClient();
  const [input, setInput] = useState('');
  const [sending, setSending] = useState(false);
  const [errorText, setErrorText] = useState<string | null>(null);

  const isTa = locale === 'ta';
  const consented = summary?.group.cloud_ai_consented ?? false;
  const canQueryAi = isOnline && consented && !sending;
  const footer = providerFooterLabel(lastAiProvider);

  async function sendPrompt(raw: string) {
    const text = raw.trim();
    if (!text || sending || !isOnline || !consented) return;

    const now = Date.now();
    addChatMessage({
      id: `u_${now}_${Math.random().toString(36).slice(2, 6)}`,
      isUser: true,
      textTa: text,
      textEn: text,
      timestampMs: now,
      citations: [],
      suggestPlan: null,
      proposalId: null,
      sentToPhone: false,
    });
    setInput('');
    setSending(true);
    setErrorText(null);

    try {
      const res = await api.aiChat({ message: text });
      setLastAiProvider(res.provider);
      addChatMessage({
        id: `a_${Date.now()}_${Math.random().toString(36).slice(2, 6)}`,
        isUser: false,
        textTa: res.answer_ta,
        textEn: res.answer_en,
        timestampMs: Date.now(),
        citations: res.citations,
        suggestPlan: res.suggest_plan,
        proposalId: res.proposal_id,
        provider: res.provider,
        sentToPhone: false,
      });
      if (res.proposal_id) {
        void queryClient.invalidateQueries({ queryKey: ['dashboard-summary'] });
      }
    } catch (err) {
      if (err instanceof ApiError) {
        setErrorText(isTa ? err.messageTa : err.message);
      } else {
        setErrorText(err instanceof Error ? err.message : String(err));
      }
    } finally {
      setSending(false);
    }
  }

  function handleSubmit(e: FormEvent) {
    e.preventDefault();
    void sendPrompt(input);
  }

  return (
    <aside
      aria-label={t.w09.title}
      className="flex h-full w-full flex-col border-l bg-white lg:w-[348px]"
      style={{ borderColor: 'var(--border)' }}
    >
      <div
        className="flex items-center justify-between border-b px-4 py-3.5"
        style={{
          backgroundColor: 'var(--primary-50)',
          borderColor: 'var(--border)',
        }}
      >
        <div className="flex items-center gap-2">
          <Sparkles
            className="h-5 w-5"
            style={{ color: 'var(--primary-700)' }}
            aria-hidden="true"
          />
          <h2
            className="text-base font-bold"
            style={{ color: 'var(--text-primary)' }}
          >
            {t.w09.title}
          </h2>
        </div>
        {onClose && (
          <button
            type="button"
            onClick={onClose}
            aria-label="Close AI Coordinator"
            className="rounded-lg p-1 hover:bg-black/5 lg:hidden"
          >
            <X className="h-4 w-4" />
          </button>
        )}
      </div>

      {(!isOnline || !consented) && (
        <div
          data-testid="w09-disabled-banner"
          className="mx-3 mt-3 rounded-xl px-3 py-2.5 text-xs font-semibold"
          style={{
            backgroundColor: 'var(--warning-100)',
            color: 'var(--warning-500)',
          }}
        >
          {!isOnline ? t.w09.disabledOffline : t.w09.disabledConsent}
        </div>
      )}

      <div className="flex flex-wrap gap-1.5 border-b p-3" style={{ borderColor: 'var(--border)' }}>
        {QUICK_CHIPS.map((chip) => (
          <button
            key={chip}
            type="button"
            disabled={!canQueryAi}
            onClick={() => void sendPrompt(chip)}
            className="rounded-full border px-3 py-1.5 text-left text-xs font-medium transition-colors hover:bg-[#EEF7F2] disabled:opacity-45"
            style={{
              borderColor: 'var(--border)',
              color: 'var(--text-primary)',
            }}
          >
            {chip}
          </button>
        ))}
      </div>

      <div className="flex-1 space-y-3 overflow-y-auto p-3">
        {chatMessages.length === 0 && (
          <p
            className="rounded-xl border border-dashed p-4 text-center text-xs"
            style={{
              borderColor: 'var(--border)',
              color: 'var(--text-secondary)',
            }}
          >
            {isTa
              ? 'ஆர்டர் நிலை, காலக்கெடு அல்லது வருமானம் குறித்து கேளுங்கள்.'
              : 'Ask about order progress, delay plans, or monthly earnings.'}
          </p>
        )}
        {chatMessages.map((m) => {
          const dt = new Date(m.timestampMs);
          const hhmm = `${String(dt.getHours()).padStart(2, '0')}:${String(dt.getMinutes()).padStart(2, '0')}`;
          const body = isTa ? m.textTa : m.textEn;

          return (
            <div
              key={m.id}
              className="rounded-2xl border p-3 text-sm"
              style={{
                backgroundColor: m.isUser ? 'var(--primary-50)' : 'var(--bg)',
                borderColor: 'var(--border)',
              }}
            >
              <p className="whitespace-pre-wrap" style={{ color: 'var(--text-primary)' }}>
                {body}
              </p>
              <div
                className="mt-1.5 text-[11px]"
                style={{ color: 'var(--text-secondary)' }}
              >
                {m.citations.length > 0
                  ? `Data cited: ${m.citations.join(', ')} · ${hhmm}`
                  : hhmm}
              </div>

              {m.suggestPlan && (
                <div
                  className="mt-2.5 rounded-xl border bg-white p-2.5"
                  style={{ borderColor: 'var(--primary-200)' }}
                >
                  <div
                    className="text-xs font-bold"
                    style={{ color: 'var(--primary-700)' }}
                  >
                    {`Proposal ${m.proposalId ?? ''}`.trim()}
                  </div>
                  <button
                    type="button"
                    data-testid={`w09-send-phone-btn-${m.id}`}
                    disabled={m.sentToPhone}
                    onClick={() => markSentToPhone(m.id)}
                    className="mt-2 flex w-full items-center justify-center gap-1.5 rounded-full px-3 py-1.5 text-xs font-semibold transition-colors disabled:opacity-70"
                    style={{
                      backgroundColor: m.sentToPhone
                        ? 'var(--success-100)'
                        : 'var(--primary-100)',
                      color: m.sentToPhone
                        ? 'var(--success-500)'
                        : 'var(--primary-800)',
                    }}
                  >
                    <Smartphone className="h-3.5 w-3.5" aria-hidden="true" />
                    <span>
                      {m.sentToPhone ? t.w09.sentToPhone : t.w09.sendToPhone}
                    </span>
                  </button>
                </div>
              )}
            </div>
          );
        })}
      </div>

      {errorText && (
        <div
          className="px-3 pb-1 text-xs font-medium"
          style={{ color: 'var(--danger-500)' }}
        >
          {errorText}
        </div>
      )}

      <form
        onSubmit={handleSubmit}
        className="flex items-center gap-2 border-t p-3"
        style={{ borderColor: 'var(--border)' }}
      >
        <input
          data-testid="w09-input-field"
          value={input}
          disabled={!canQueryAi}
          onChange={(e) => setInput(e.target.value)}
          placeholder={t.w09.askPlaceholder}
          className="h-10 flex-1 rounded-xl border bg-white px-3 text-sm outline-none focus:border-[#2E8A63] disabled:bg-black/5"
          style={{ borderColor: 'var(--border)' }}
        />
        <button
          type="submit"
          data-testid="w09-send-btn"
          disabled={!canQueryAi || !input.trim()}
          aria-label="Send message"
          className="inline-flex h-10 w-10 items-center justify-center rounded-xl text-white disabled:opacity-45"
          style={{ backgroundColor: 'var(--primary-500)' }}
        >
          <Send className="h-4 w-4" aria-hidden="true" />
        </button>
      </form>

      {footer && (
        <div
          data-testid="w09-provider-footer"
          className="px-3 pb-3 text-[11px] font-medium"
          style={{ color: 'var(--text-secondary)' }}
        >
          {footer}
        </div>
      )}
    </aside>
  );
}
