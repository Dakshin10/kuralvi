import { Sparkles } from 'lucide-react';

export function RoadmapBanner({
  title,
  description,
}: {
  title: string;
  description: string;
}) {
  return (
    <div className="kuralvi-card p-6">
      <div className="flex flex-wrap items-start gap-4">
        <span
          className="inline-flex h-11 w-11 items-center justify-center rounded-2xl"
          style={{
            backgroundColor: 'var(--primary-50)',
            color: 'var(--primary-600)',
          }}
        >
          <Sparkles className="h-6 w-6" aria-hidden="true" />
        </span>
        <div className="flex-1 space-y-2">
          <div className="flex flex-wrap items-center gap-2">
            <h1
              className="text-xl font-bold"
              style={{ color: 'var(--text-primary)' }}
            >
              {title}
            </h1>
            <span
              className="rounded-full px-3 py-0.5 text-xs font-bold"
              style={{
                backgroundColor: 'var(--info-100)',
                color: 'var(--info-500)',
              }}
            >
              Coming soon — shown for vision
            </span>
          </div>
          <p className="text-sm" style={{ color: 'var(--text-secondary)' }}>
            {description}
          </p>
        </div>
      </div>
    </div>
  );
}
