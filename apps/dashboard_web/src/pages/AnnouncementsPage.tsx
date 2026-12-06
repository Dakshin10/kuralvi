import { useQuery, useQueryClient } from '@tanstack/react-query';
import { Megaphone, Sparkles } from 'lucide-react';
import { useState, type FormEvent } from 'react';
import { ApiError } from '../api/types';
import { useApp } from '../context/AppContext';
import { formatTimeHms } from '../domain/money';
import { getTranslations } from '../i18n/translations';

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
    <div className="space-y-5">
      <div className="flex items-center gap-2.5">
        <Megaphone className="h-6 w-6" style={{ color: 'var(--primary-600)' }} aria-hidden="true" />
        <h1 className="text-2xl font-bold" style={{ color: 'var(--text-primary)' }}>
          {t.nav.announcements}
        </h1>
      </div>

      {isLeader && (
        <form onSubmit={handlePublish} className="kuralvi-card space-y-3 p-5">
          <div className="text-sm font-bold" style={{ color: 'var(--text-primary)' }}>
            Broadcast bilingual announcement to member phones
          </div>

          <div className="flex flex-wrap gap-2">
            <input
              value={topic}
              onChange={(e) => setTopic(e.target.value)}
              placeholder="Topic for AI draft (e.g. Friday tote bag pickup)"
              className="h-10 flex-1 rounded-xl border bg-white px-3 text-sm outline-none focus:border-[#2E8A63]"
              style={{ borderColor: 'var(--border)' }}
            />
            <button
              type="button"
              disabled={!isOnline || !topic.trim() || busy}
              onClick={() => void handleDraftWithAi()}
              className="inline-flex h-10 items-center gap-1.5 rounded-xl border px-4 text-xs font-bold hover:bg-[#EEF7F2] disabled:opacity-45"
              style={{ borderColor: 'var(--primary-500)', color: 'var(--primary-700)' }}
            >
              <Sparkles className="h-3.5 w-3.5" aria-hidden="true" />
              <span>Draft with AI</span>
            </button>
          </div>

          <div className="grid grid-cols-1 gap-3 md:grid-cols-2">
            <textarea
              rows={3}
              value={textTa}
              onChange={(e) => setTextTa(e.target.value)}
              placeholder="தமிழ் அறிவிப்பு…"
              className="w-full rounded-xl border bg-white p-3 text-sm outline-none focus:border-[#2E8A63]"
              style={{ borderColor: 'var(--border)' }}
            />
            <textarea
              rows={3}
              value={textEn}
              onChange={(e) => setTextEn(e.target.value)}
              placeholder="English announcement…"
              className="w-full rounded-xl border bg-white p-3 text-sm outline-none focus:border-[#2E8A63]"
              style={{ borderColor: 'var(--border)' }}
            />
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
              className="h-10 rounded-full px-5 text-xs font-bold text-white disabled:opacity-45"
              style={{ backgroundColor: 'var(--primary-500)' }}
            >
              Publish Announcement
            </button>
          </div>
        </form>
      )}

      <div className="space-y-3">
        {isLoading ? (
          <div className="text-sm" style={{ color: 'var(--text-secondary)' }}>
            Loading announcements…
          </div>
        ) : items.length === 0 ? (
          <div className="kuralvi-card p-6 text-sm" style={{ color: 'var(--text-secondary)' }}>
            No announcements published yet.
          </div>
        ) : (
          items.map((a) => (
            <div key={a.id} className="kuralvi-card p-4">
              <div className="text-sm font-semibold" style={{ color: 'var(--text-primary)' }}>
                {isTa ? a.text_ta : a.text_en}
              </div>
              <div className="mt-1 text-xs" style={{ color: 'var(--text-secondary)' }}>
                {isTa ? a.text_en : a.text_ta}
              </div>
              <div className="mt-2 text-[11px]" style={{ color: 'var(--text-secondary)' }}>
                Sent at {formatTimeHms(a.created_at)}
              </div>
            </div>
          ))
        )}
      </div>
    </div>
  );
}
