import { useQuery } from '@tanstack/react-query';
import {
  BarChart3,
  Bell,
  BookOpen,
  CalendarClock,
  ChevronDown,
  ClipboardList,
  CreditCard,
  FileCheck2,
  History,
  LayoutDashboard,
  LogOut,
  Megaphone,
  Menu,
  Package,
  PiggyBank,
  Search,
  Settings,
  Smartphone,
  Sparkles,
  Users,
  Users2,
  Wifi,
  WifiOff,
  X,
} from 'lucide-react';
import { useEffect, useState, type ReactNode } from 'react';
import { NavLink, Outlet, useNavigate } from 'react-router-dom';
import type { DashboardSummaryDto } from '../api/types';
import { useApp } from '../context/AppContext';
import { formatTimeHms } from '../domain/money';
import { getTranslations } from '../i18n/translations';
import { AiCoordinatorRail } from './AiCoordinatorRail';
import { CollectiveIllustration } from './Illustration';
import { SearchModal } from './SearchModal';

export interface ShellOutletContext {
  openAi: () => void;
  summary: DashboardSummaryDto | undefined;
}

interface NavDestination {
  to: string;
  labelKey: keyof ReturnType<typeof getTranslations>['nav'];
  icon: ReactNode;
  isRoadmap?: boolean;
  hideForOperator?: boolean;
  end?: boolean;
}

const ICON = 'h-[18px] w-[18px]';

const NAV_DESTINATIONS: NavDestination[] = [
  { to: '/', labelKey: 'dashboard', icon: <LayoutDashboard className={ICON} aria-hidden="true" />, end: true },
  { to: '/orders', labelKey: 'orders', icon: <ClipboardList className={ICON} aria-hidden="true" /> },
  { to: '/members', labelKey: 'members', icon: <Users className={ICON} aria-hidden="true" /> },
  { to: '/finance', labelKey: 'finance', icon: <CreditCard className={ICON} aria-hidden="true" />, hideForOperator: true },
  { to: '/approvals', labelKey: 'approvals', icon: <FileCheck2 className={ICON} aria-hidden="true" />, hideForOperator: true },
  { to: '/reports', labelKey: 'reports', icon: <BarChart3 className={ICON} aria-hidden="true" /> },
  { to: '/announcements', labelKey: 'announcements', icon: <Megaphone className={ICON} aria-hidden="true" /> },
  { to: '/inventory', labelKey: 'inventory', icon: <Package className={ICON} aria-hidden="true" />, isRoadmap: true },
  { to: '/audit', labelKey: 'audit', icon: <History className={ICON} aria-hidden="true" /> },
  { to: '/settings', labelKey: 'settings', icon: <Settings className={ICON} aria-hidden="true" /> },
];

const ROADMAP_DESTINATIONS: NavDestination[] = [
  { to: '/loans', labelKey: 'loans', icon: <PiggyBank className={ICON} aria-hidden="true" />, isRoadmap: true },
  { to: '/meetings', labelKey: 'meetings', icon: <CalendarClock className={ICON} aria-hidden="true" />, isRoadmap: true },
  { to: '/learning', labelKey: 'learning', icon: <BookOpen className={ICON} aria-hidden="true" />, isRoadmap: true },
];

function initialsOf(name: string): string {
  const parts = name.replace(/\(.*?\)/g, '').trim().split(/\s+/).filter(Boolean);
  return parts.slice(0, 2).map((p) => p.charAt(0).toUpperCase()).join('') || 'K';
}

export function DashboardShell() {
  const { api, session, setSession, isOperator, locale, setLocale, isOnline, pollingIntervalMs, clearChat } =
    useApp();
  const t = getTranslations(locale);
  const navigate = useNavigate();

  const [mobileNavOpen, setMobileNavOpen] = useState(false);
  const [aiOpen, setAiOpen] = useState(false);
  const [searchOpen, setSearchOpen] = useState(false);
  const [profileOpen, setProfileOpen] = useState(false);
  const [phoneHintDismissed, setPhoneHintDismissed] = useState(false);

  const summaryQuery = useQuery({
    queryKey: ['dashboard-summary'],
    queryFn: () => api.getSummary(),
    enabled: Boolean(session) && isOnline,
    refetchInterval: isOnline ? pollingIntervalMs : false,
  });
  const summary = summaryQuery.data;

  useEffect(() => {
    function handleKeyDown(e: KeyboardEvent) {
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k') {
        e.preventDefault();
        setSearchOpen((prev) => !prev);
      }
      if (e.key === 'Escape') {
        setAiOpen(false);
        setProfileOpen(false);
      }
    }
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, []);

  const visibleNav = NAV_DESTINATIONS.filter((d) => !isOperator || !d.hideForOperator);
  const pendingProposals = summary?.agent_inbox.filter((p) => p.status === 'pending').length ?? 0;
  const displayName = session?.displayName ?? 'Profile';

  function handleSignOut() {
    clearChat();
    setSession(null);
    navigate('/login');
  }

  function renderNavItem(item: NavDestination) {
    return (
      <NavLink
        key={item.to}
        to={item.to}
        end={item.end}
        onClick={() => setMobileNavOpen(false)}
        className={({ isActive }) =>
          `group flex items-center justify-between gap-2 rounded-xl px-3.5 py-2.5 text-[0.9rem] font-semibold transition-colors ${
            isActive ? '' : 'hover:bg-white/10'
          }`
        }
        style={({ isActive }) =>
          isActive
            ? { backgroundColor: 'var(--sidebar-active-bg)', color: 'var(--sidebar-active-fg)' }
            : { color: 'var(--sidebar-text)' }
        }
      >
        <span className="flex items-center gap-3">
          {item.icon}
          <span>{t.nav[item.labelKey]}</span>
        </span>
        {item.isRoadmap && (
          <span className="rounded-full bg-white/15 px-2 py-0.5 text-[10px] font-bold">Soon</span>
        )}
      </NavLink>
    );
  }

  const sidebarContent = (
    <div
      className="flex h-full w-[250px] flex-col text-white"
      style={{ background: 'linear-gradient(180deg, var(--sidebar-top), var(--sidebar-bottom))' }}
    >
      <div className="flex items-center gap-3 px-5 pt-5 pb-4">
        <span
          className="inline-flex h-10 w-10 items-center justify-center rounded-2xl text-lg font-bold text-white"
          style={{ backgroundColor: 'var(--coral-500)' }}
          aria-hidden="true"
        >
          கு
        </span>
        <div>
          <div className="font-display text-[1.15rem] leading-tight font-bold">{t.brandTitle}</div>
          <div className="text-[11px] text-white/70">{t.brandSubtitle}</div>
        </div>
      </div>

      <nav className="flex-1 space-y-1 overflow-y-auto px-3 py-2" aria-label="Main navigation">
        {visibleNav.map(renderNavItem)}
        <details className="group pt-1">
          <summary className="flex cursor-pointer list-none items-center justify-between rounded-xl px-3.5 py-2 text-xs font-semibold text-white/60 hover:bg-white/5">
            <span>More (coming soon)</span>
            <ChevronDown className="h-4 w-4 transition-transform group-open:rotate-180" aria-hidden="true" />
          </summary>
          <div className="mt-1 space-y-1">{ROADMAP_DESTINATIONS.map(renderNavItem)}</div>
        </details>
      </nav>

      <div className="mx-3 mb-2 rounded-2xl bg-white/10 px-3.5 py-3 text-xs">
        <div className="flex items-center gap-2 font-bold">
          <Smartphone className="h-4 w-4 text-[#addac3]" aria-hidden="true" />
          <span>Group phones</span>
          <span className="ml-auto rounded-full bg-[#addac3]/25 px-2 py-0.5 text-[10px] font-bold text-[#d6ede1]">
            {isOnline ? 'Synced' : 'Paused'}
          </span>
        </div>
        <div className="mt-1 text-white/70">
          {t.topbar.lastSynced}: {formatTimeHms(summary?.last_synced_at_ms)}
        </div>
      </div>

      <div className="px-4 pt-1 pb-4">
        <CollectiveIllustration className="mx-auto w-full max-w-[200px]" />
        <p className="font-display mt-2 text-center text-[0.95rem] leading-snug font-bold text-[#d6ede1]">
          {t.empoweringTagline}
        </p>
      </div>
    </div>
  );

  return (
    <div className="flex h-screen w-full overflow-hidden" style={{ backgroundColor: 'var(--bg)' }}>
      <aside className="hidden md:flex md:shrink-0">{sidebarContent}</aside>

      {mobileNavOpen && (
        <div className="fixed inset-0 z-40 flex bg-black/45 md:hidden" onClick={() => setMobileNavOpen(false)}>
          <div onClick={(e) => e.stopPropagation()} className="relative h-full">
            {sidebarContent}
            <button
              type="button"
              onClick={() => setMobileNavOpen(false)}
              aria-label="Close navigation menu"
              className="absolute top-3 right-3 rounded-lg bg-white/15 p-1 text-white"
            >
              <X className="h-4 w-4" />
            </button>
          </div>
        </div>
      )}

      <div className="flex min-w-0 flex-1 flex-col overflow-hidden">
        <header
          className="flex min-h-[72px] flex-wrap items-center gap-3 border-b bg-white px-4 py-2.5 lg:px-6"
          style={{ borderColor: 'var(--border)' }}
        >
          <button
            type="button"
            onClick={() => setMobileNavOpen(true)}
            aria-label="Open navigation menu"
            className="rounded-xl border p-2 md:hidden"
            style={{ borderColor: 'var(--border)' }}
          >
            <Menu className="h-5 w-5" />
          </button>

          <div className="flex items-center gap-3">
            <span
              className="inline-flex h-11 w-11 items-center justify-center rounded-full"
              style={{ backgroundColor: 'var(--coral-100)', color: 'var(--coral-500)' }}
              aria-hidden="true"
            >
              <Users2 className="h-5 w-5" />
            </span>
            <div className="leading-tight">
              <div className="flex items-center gap-1 text-[1.05rem] font-bold" style={{ color: 'var(--text-primary)' }}>
                {summary?.group.name ?? 'Your SHG'}
                <ChevronDown className="h-4 w-4 opacity-60" aria-hidden="true" />
              </div>
              <div className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                {summary ? `${summary.group.village}, ${summary.group.district}` : 'Tamil Nadu'}
              </div>
            </div>
          </div>

          <button
            type="button"
            onClick={() => setSearchOpen(true)}
            className="mx-auto hidden h-11 min-w-[260px] max-w-[520px] flex-1 items-center gap-3 rounded-2xl border px-4 text-left text-sm sm:inline-flex"
            style={{ borderColor: 'var(--border)', color: 'var(--text-secondary)', backgroundColor: '#fff' }}
          >
            <Search className="h-4 w-4" aria-hidden="true" />
            <span className="flex-1 truncate">{t.topbar.searchPlaceholder}</span>
            <kbd className="rounded-md border px-1.5 py-0.5 text-[10px] font-semibold" style={{ borderColor: 'var(--border)' }}>
              Ctrl+K
            </kbd>
          </button>

          <div className="ml-auto flex flex-wrap items-center gap-2.5">
            {isOperator && (
              <span
                data-testid="web-assisted-mode-badge"
                className="k-chip"
                style={{ backgroundColor: 'var(--warning-100)', color: 'var(--warning-500)' }}
              >
                {t.topbar.assistedMode}
              </span>
            )}
            <span
              data-testid="web-simulated-upi-banner"
              title={t.topbar.simulatedUpiBanner}
              className="k-chip"
              style={{ backgroundColor: 'var(--info-100)', color: 'var(--info-500)' }}
            >
              {locale === 'ta' ? 'மாதிரி UPI' : 'Simulated UPI'}
            </span>
            <span
              className="k-chip"
              style={{
                backgroundColor: isOnline ? 'var(--success-100)' : 'var(--danger-100)',
                color: isOnline ? 'var(--success-500)' : 'var(--danger-500)',
              }}
            >
              {isOnline ? <Wifi className="h-3.5 w-3.5" aria-hidden="true" /> : <WifiOff className="h-3.5 w-3.5" aria-hidden="true" />}
              {isOnline ? t.topbar.online : t.topbar.offline}
            </span>

            <div
              data-testid="web-lang-toggle"
              role="group"
              aria-label="Language switch"
              className="inline-flex rounded-full border p-0.5"
              style={{ borderColor: 'var(--border)', backgroundColor: 'var(--bg)' }}
            >
              {(['en', 'ta'] as const).map((loc) => (
                <button
                  key={loc}
                  type="button"
                  onClick={() => setLocale(loc)}
                  aria-pressed={locale === loc}
                  className={`rounded-full px-3 py-1 text-xs font-bold transition-colors ${
                    locale === loc ? 'bg-[#2E8A63] text-white' : 'text-[#5E6862]'
                  }`}
                >
                  {loc === 'en' ? 'English' : 'தமிழ்'}
                </button>
              ))}
            </div>

            <button
              type="button"
              onClick={() => setAiOpen(true)}
              aria-label="Notifications and AI proposals"
              className="relative inline-flex h-10 w-10 items-center justify-center rounded-full hover:bg-black/5"
            >
              <Bell className="h-5 w-5" aria-hidden="true" />
              {pendingProposals > 0 && (
                <span
                  className="absolute top-1 right-1 inline-flex h-4 min-w-4 items-center justify-center rounded-full px-1 text-[10px] font-bold text-white"
                  style={{ backgroundColor: 'var(--coral-500)' }}
                >
                  {pendingProposals}
                </span>
              )}
            </button>

            <div className="relative">
              <button
                type="button"
                onClick={() => setProfileOpen((v) => !v)}
                aria-expanded={profileOpen}
                aria-haspopup="menu"
                className="flex items-center gap-2.5 rounded-full py-1 pr-2 pl-1 hover:bg-black/5"
              >
                <span
                  className="inline-flex h-10 w-10 items-center justify-center rounded-full text-sm font-bold text-white"
                  style={{ backgroundColor: 'var(--primary-600)' }}
                  aria-hidden="true"
                >
                  {initialsOf(displayName)}
                </span>
                <span className="hidden text-left leading-tight lg:block">
                  <span className="block text-sm font-bold" style={{ color: 'var(--text-primary)' }}>
                    {displayName}
                  </span>
                  <span className="block text-xs capitalize" style={{ color: 'var(--text-secondary)' }}>
                    {session?.role === 'leader' ? 'Group Leader' : (session?.role ?? '-')}
                  </span>
                </span>
                <ChevronDown className="h-4 w-4 opacity-60" aria-hidden="true" />
              </button>
              {profileOpen && (
                <div role="menu" className="k-card absolute right-0 z-30 mt-2 w-48 p-1.5">
                  <button
                    type="button"
                    role="menuitem"
                    onClick={handleSignOut}
                    className="flex w-full items-center gap-2 rounded-xl px-3 py-2 text-sm font-semibold hover:bg-[#fde7ec]"
                    style={{ color: 'var(--danger-500)' }}
                  >
                    <LogOut className="h-4 w-4" aria-hidden="true" />
                    {t.topbar.signOut}
                  </button>
                </div>
              )}
            </div>
          </div>
        </header>

        {!phoneHintDismissed && (
          <div
            className="flex items-center justify-between gap-2 border-b px-4 py-2 text-xs md:hidden"
            style={{ backgroundColor: 'var(--primary-50)', borderColor: 'var(--border)', color: 'var(--primary-800)' }}
          >
            <span>
              Tip: On a phone, use the <strong>Kuralvi Android app</strong> for offline Tamil voice reporting.
            </span>
            <button
              type="button"
              onClick={() => setPhoneHintDismissed(true)}
              aria-label="Dismiss mobile notice"
              className="rounded p-1 hover:bg-black/5"
            >
              <X className="h-3.5 w-3.5" />
            </button>
          </div>
        )}

        <main className="flex-1 overflow-y-auto p-4 lg:p-6">
          <Outlet context={{ openAi: () => setAiOpen(true), summary } satisfies ShellOutletContext} />
        </main>
      </div>

      <button
        type="button"
        data-testid="w09-fab-toggle"
        onClick={() => setAiOpen(true)}
        className="k-btn k-btn-primary fixed right-5 bottom-5 z-30 h-12 px-5 shadow-lg"
      >
        <Sparkles className="h-4 w-4" aria-hidden="true" />
        <span>{locale === 'ta' ? 'AI உதவியாளர்' : 'AI Assistant'}</span>
      </button>

      {aiOpen && (
        <div className="fixed inset-0 z-40 flex justify-end bg-black/40" onClick={() => setAiOpen(false)}>
          <div
            className="h-full w-full max-w-[400px] bg-white shadow-2xl"
            onClick={(e) => e.stopPropagation()}
            role="dialog"
            aria-label="AI Coordinator"
          >
            <AiCoordinatorRail summary={summary} onClose={() => setAiOpen(false)} />
          </div>
        </div>
      )}

      <SearchModal open={searchOpen} onClose={() => setSearchOpen(false)} summary={summary} isOperator={isOperator} />
    </div>
  );
}
