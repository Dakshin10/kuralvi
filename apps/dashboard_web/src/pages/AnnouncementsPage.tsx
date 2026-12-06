import { useQuery, useQueryClient } from '@tanstack/react-query';
import { MessageSquare, Send, Sparkles } from 'lucide-react';
import { useState, type FormEvent } from 'react';
import { ApiError } from '../api/types';
import { PageHeader } from '../components/PageHeader';
import { useApp } from '../context/AppContext';
import { formatTimeHms } from '../domain/money';
import { getTranslations } from '../i18n/translations';

const QUICK_TEMPLATES = [
  {
    label: 'Pickup reminder',
    en: 'Please bring completed bags to the SHG center by 4 PM today for buyer pickup.',
    ta: 'முடிந்த பைகளை இன்று மாலை 4 மணிக்குள் குழு மையத்தில் ஒப்படைக்கவும்.',
  },
  {
    label: 'Payout released',
    en: 'Member earnings for this batch have been released via Simulated UPI. Please check My Money.',
    ta: 'இந்த தொகுப்பிற்கான உறுப்பினர் ஊதியம் அனுப்பப்பட்டுள்ளது. உங்கள் பணத்தைச் சரிபார்க்கவும்.',
  },
  {
    label: 'Quality check',
    en: 'Please check seam stitching and handle reinforcement before packing.',
    ta: 'பேக்கிங் செய்வதற்கு முன் கைப்பிடி தையலைச் சரிபார்க்கவும்.',
  },
  {
    label: 'Weekly meeting',
    en: 'Weekly Mullai SHG review meeting is scheduled tomorrow at 10 AM.',
    ta: 'முல்லை மகளிர் குழு வாராந்திர கூட்டம் நாளை காலை 10 மணிக்கு நடைபெறும்.',
  },
] as const;

export function AnnouncementsPage() {
  const { api, locale, session, isOnline } = useApp();
  const t = getTranslations(locale);
  const queryClient = useQueryClient();
  const isTa = locale === 'ta';
  const isLeader = session?.role === 'leader';

  const [topic, setTopic] = useState('');
  const [textTa, setTextTa] = useState('');
  const [textEn, setTextEn] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const { data: items = [], isLoading } = useQuery({
    queryKey: ['dashboard-announcements'],
    queryFn: () => api.getAnnouncements(),
    enabled: Boolean(session),
  });

  async function handleDraftWithAi() {
    if (!topic.trim() || busy || !isOnline) return;
    setBusy(true);
    setError(null);
    try {
      const draft = await api.draftAnnouncement({ topic: topic.trim() });
      setTextTa(draft.text_ta);
      setTextEn(draft.text_en);
    } catch (err) {
      setError(err instanceof ApiError ? err.message : String(err));
    } finally {
      setBusy(false);
    }
  }

  async function handlePublish(e: FormEvent) {
    e.preventDefault();
    if (!textTa.trim() || !textEn.trim() || busy || !isOnline) return;
    setBusy(true);
    setError(null);
    try {
      await api.createAnnouncement({
        textTa: textTa.trim(),
        textEn: textEn.trim(),
      });
      setTopic('');
      setTextTa('');
      setTextEn('');
      await queryClient.invalidateQueries({ queryKey: ['dashboard-announcements'] });
    } catch (err) {
      setError(err instanceof ApiError ? err.message : String(err));
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="k-page">
      <PageHeader
        icon={<MessageSquare className="h-6 w-6" aria-hidden="true" />}
        title={t.nav.announcements}
        subtitle="Send bilingual Tamil + English announcements directly to every member's Kuralvi mobile app."
      />

      {isLeader && (
        <form onSubmit={handlePublish} className="k-card space-y-3.5 p-5">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <h2 className="k-card-title">
              <Sparkles className="h-5 w-5" aria-hidden="true" />
              Broadcast to SHG Member Phones
            </h2>
            <div className="flex flex-wrap gap-1.5">
              {QUICK_TEMPLATES.map((tpl) => (
                <button
                  key={tpl.label}
                  type="button"
                  onClick={() => {
                    setTextEn(tpl.en);
                    setTextTa(tpl.ta);
                  }}
                  className="rounded-full border px-3 py-1 text-xs font-semibold hover:bg-[#EEF7F2]"
                  style={{ borderColor: 'var(--border)', color: 'var(--primary-700)' }}
                >
                  {tpl.label}
                </button>
              ))}
            </div>
          </div>

          <div className="flex flex-wrap gap-2">
            <input
              value={topic}
              onChange={(e) => setTopic(e.target.value)}
              placeholder="Topic for AI draft (e.g. Friday jute bag pickup)"
              className="k-input flex-1"
            />
            <button
              type="button"
              disabled={!isOnline || !topic.trim() || busy}
              onClick={() => void handleDraftWithAi()}
              className="k-btn k-btn-ghost"
            >
              <Sparkles className="h-3.5 w-3.5" aria-hidden="true" />
              Draft with AI
            </button>
          </div>

          <div className="grid grid-cols-1 gap-3 md:grid-cols-2">
            <div>
              <label htmlFor="ann-ta" className="mb-1 block text-xs font-semibold">
                Tamil Message
              </label>
              <textarea
                id="ann-ta"
                rows={3}
                value={textTa}
                onChange={(e) => setTextTa(e.target.value)}
                placeholder="தமிழ் அறிவிப்பு…"
                className="w-full rounded-xl border bg-white p-3 text-sm outline-none focus:border-[#0F6E55]"
                style={{ borderColor: 'var(--border)' }}
              />
            </div>
            <div>
              <label htmlFor="ann-en" className="mb-1 block text-xs font-semibold">
                English Message
              </label>
              <textarea
                id="ann-en"
                rows={3}
                value={textEn}
                onChange={(e) => setTextEn(e.target.value)}
                placeholder="English announcement…"
                className="w-full rounded-xl border bg-white p-3 text-sm outline-none focus:border-[#0F6E55]"
                style={{ borderColor: 'var(--border)' }}
              />
            </div>
          </div>

          {error && (
            <p className="text-xs font-semibold" style={{ color: 'var(--danger-500)' }}>
              {error}
            </p>
          )}

          <div className="flex justify-end">
            <button
              type="submit"
              disabled={!isOnline || busy || !textTa.trim() || !textEn.trim()}
              className="k-btn k-btn-primary"
            >
              <Send className="h-4 w-4" aria-hidden="true" />
              Publish Announcement
            </button>
          </div>
        </form>
      )}

      <div className="space-y-3">
        {isLoading ? (
          <div className="k-skeleton h-28" />
        ) : items.length === 0 ? (
          <div className="k-card p-6 text-sm" style={{ color: 'var(--text-secondary)' }}>
            No announcements published yet.
          </div>
        ) : (
          items.map((a) => (
            <div key={a.id} className="k-card p-4">
              <div className="flex items-start justify-between gap-3">
                <div>
                  <div className="text-sm font-bold" style={{ color: 'var(--text-primary)' }}>
                    {isTa ? a.text_ta : a.text_en}
                  </div>
                  <div className="mt-1 text-xs" style={{ color: 'var(--text-secondary)' }}>
                    {isTa ? a.text_en : a.text_ta}
                  </div>
                </div>
                <span className="shrink-0 rounded-full px-2.5 py-0.5 text-[11px] font-semibold" style={{ backgroundColor: 'var(--tile-mint)', color: 'var(--primary-700)' }}>
                  Sent {formatTimeHms(a.created_at)}
                </span>
              </div>
            </div>
          ))
        )}
      </div>
    </div>
  );
}
