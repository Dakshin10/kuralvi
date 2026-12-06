import { useQuery } from '@tanstack/react-query';
import {
  BarChart3,
  BookOpen,
  CalendarClock,
  CheckCircle2,
  ClipboardList,
  CreditCard,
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
  Wifi,
  WifiOff,
  X,
} from 'lucide-react';
import { useEffect, useState, type ReactNode } from 'react';
import { NavLink, Outlet, useNavigate } from 'react-router-dom';
import { useApp } from '../context/AppContext';
import { formatTimeHms } from '../domain/money';
import { getTranslations } from '../i18n/translations';
import { AiCoordinatorRail } from './AiCoordinatorRail';
import { SearchModal } from './SearchModal';

interface NavDestination {
  to: string;
  labelKey: keyof ReturnType<typeof getTranslations>['nav'];
  icon: ReactNode;
  isRoadmap?: boolean;
  hideForOperator?: boolean;
  end?: boolean;
}

const NAV_DESTINATIONS: NavDestination[] = [
  {
    to: '/',
    labelKey: 'dashboard',
    icon: <LayoutDashboard className="h-4 w-4" aria-hidden="true" />,
    end: true,
  },
  {
    to: '/orders',
    labelKey: 'orders',
    icon: <ClipboardList className="h-4 w-4" aria-hidden="true" />,
  },
  {
    to: '/members',
    labelKey: 'members',
    icon: <Users className="h-4 w-4" aria-hidden="true" />,
  },
  {
    to: '/finance',
    labelKey: 'finance',
    icon: <CreditCard className="h-4 w-4" aria-hidden="true" />,
    hideForOperator: true,
  },
  {
    to: '/approvals',
    labelKey: 'approvals',
    icon: <CheckCircle2 className="h-4 w-4" aria-hidden="true" />,
    hideForOperator: true,
  },
  {
    to: '/announcements',
    labelKey: 'announcements',
    icon: <Megaphone className="h-4 w-4" aria-hidden="true" />,
  },
  {
    to: '/inventory',
    labelKey: 'inventory',
    icon: <Package className="h-4 w-4" aria-hidden="true" />,
    isRoadmap: true,
  },
  {
    to: '/loans',
    labelKey: 'loans',
    icon: <PiggyBank className="h-4 w-4" aria-hidden="true" />,
    isRoadmap: true,
  },
  {
    to: '/meetings',
    labelKey: 'meetings',
    icon: <CalendarClock className="h-4 w-4" aria-hidden="true" />,
    isRoadmap: true,
  },
  {
    to: '/learning',
    labelKey: 'learning',
    icon: <BookOpen className="h-4 w-4" aria-hidden="true" />,
    isRoadmap: true,
  },
  {
    to: '/reports',
    labelKey: 'reports',
    icon: <BarChart3 className="h-4 w-4" aria-hidden="true" />,
  },
  {
    to: '/audit',
    labelKey: 'audit',
    icon: <History className="h-4 w-4" aria-hidden="true" />,
  },
  {
    to: '/settings',
    labelKey: 'settings',
    icon: <Settings className="h-4 w-4" aria-hidden="true" />,
  },
];

export function DashboardShell() {
  const {
    api,
    session,
    setSession,
    isOperator,
    locale,
    setLocale,
    isOnline,
    pollingIntervalMs,
    clearChat,
  } = useApp();
  const t = getTranslations(locale);
  const navigate = useNavigate();

  const [mobileNavOpen, setMobileNavOpen] = useState(false);
  const [mobileAiOpen, setMobileAiOpen] = useState(false);
  const [searchOpen, setSearchOpen] = useState(false);
  const [phoneHintDismissed, setPhoneHintDismissed] = useState(false);

  const summaryQuery = useQuery({
    queryKey: ['dashboard-summary'],
    queryFn: () => api.getSummary(),
    enabled: Boolean(session) && isOnline,
    refetchInterval: isOnline ? pollingIntervalMs : false,
  });

  useEffect(() => {
    function handleKeyDown(e: KeyboardEvent) {
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k') {
        e.preventDefault();
        setSearchOpen((prev) => !prev);
      }
    }
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, []);

  const visibleNav = NAV_DESTINATIONS.filter(
    (d) => !isOperator || !d.hideForOperator,
  );

  function handleSignOut() {
    clearChat();
    setSession(null);
    navigate('/login');
  }

  const sidebarContent = (
    <div
      className="flex h-full w-[260px] flex-col text-white"
      style={{ backgroundColor: 'var(--primary-700)' }}
    >
      <div
        className="border-b px-5 py-4"
        style={{
          backgroundColor: 'var(--primary-800)',
          borderColor: 'rgba(255,255,255,0.12)',
        }}
      >
        <div className="flex items-center gap-2.5">
          <span
            className="inline-flex h-8 w-8 items-center justify-center rounded-xl text-sm font-bold text-white"
            style={{ backgroundColor: 'var(--coral-500)' }}
          >
            கு
          </span>
          <div>
            <div className="text-base font-bold leading-tight">
              {t.brandTitle}
            </div>
            <div className="text-[11px] text-white/75">{t.brandSubtitle}</div>
          </div>
        </div>
        <div className="mt-3 rounded-xl bg-white/10 px-3 py-2 text-xs">
          <div className="font-semibold text-white">
            {summaryQuery.data?.group.name ?? 'Mullai SHG'}
          </div>
          <div className="text-[11px] text-white/75">
            {summaryQuery.data?.group
              ? `${summaryQuery.data.group.village}, ${summaryQuery.data.group.district}`
              : 'Tamil Nadu'}
          </div>
        </div>
      </div>

      <nav className="flex-1 space-y-0.5 overflow-y-auto px-3 py-3" aria-label="Main navigation">
        {visibleNav.map((item) => (
          <NavLink
            key={item.to}
            to={item.to}
            end={item.end}
            onClick={() => setMobileNavOpen(false)}
            className={({ isActive }) =>
              `flex items-center justify-between rounded-xl px-3 py-2.5 text-sm font-medium transition-colors ${
                isActive
                  ? 'bg-[#EEF7F2] font-bold text-[#154734]'
                  : 'text-white/90 hover:bg-white/10'
              }`
            }
          >
            <span className="flex items-center gap-2.5">
              {item.icon}
              <span>{t.nav[item.labelKey]}</span>
            </span>
            {item.isRoadmap && (
              <span className="rounded-full bg-white/15 px-2 py-0.5 text-[10px] font-semibold">
                Soon
              </span>
            )}
          </NavLink>
        ))}
      </nav>

      <div
        className="border-t p-4 text-xs"
        style={{
          backgroundColor: 'var(--primary-800)',
          borderColor: 'rgba(255,255,255,0.12)',
        }}
      >
        <div className="flex items-center gap-2 font-semibold text-white">
          <Smartphone className="h-4 w-4 text-[#ADDAC3]" aria-hidden="true" />
          <span>{t.empoweringTagline}</span>
        </div>
        <div className="mt-1 text-[11px] text-white/75">
          {t.topbar.lastSynced}: {formatTimeHms(summaryQuery.data?.last_synced_at_ms)}
        </div>
      </div>
    </div>
  );

  return (
    <div className="flex h-screen w-full overflow-hidden" style={{ backgroundColor: 'var(--bg)' }}>
      {/* Desktop persistent sidebar */}
      <aside className="hidden md:flex md:shrink-0">{sidebarContent}</aside>

      {/* Mobile drawer sidebar */}
      {mobileNavOpen && (
        <div
          className="fixed inset-0 z-40 flex bg-black/45 md:hidden"
          onClick={() => setMobileNavOpen(false)}
        >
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

      {/* Main center column */}
      <div className="flex min-w-0 flex-1 flex-col overflow-hidden">
        {/* Top bar */}
        <header
          className="flex min-h-[68px] flex-wrap items-center justify-between gap-3 border-b bg-white px-4 py-2.5 lg:px-6"
          style={{ borderColor: 'var(--border)' }}
        >
          <div className="flex flex-wrap items-center gap-2">
            <button
              type="button"
              onClick={() => setMobileNavOpen(true)}
              aria-label="Open navigation menu"
              className="rounded-xl border p-2 md:hidden"
              style={{ borderColor: 'var(--border)' }}
            >
              <Menu className="h-5 w-5" />
            </button>

            {isOperator && (
              <span
                data-testid="web-assisted-mode-badge"
                className="rounded-full px-3 py-1 text-xs font-bold"
                style={{
                  backgroundColor: 'var(--warning-100)',
                  color: 'var(--warning-500)',
                }}
              >
                {t.topbar.assistedMode}
              </span>
            )}

            <span
              data-testid="web-simulated-upi-banner"
              className="rounded-full px-3 py-1 text-xs font-bold"
              style={{
                backgroundColor: 'var(--info-100)',
                color: 'var(--info-500)',
              }}
            >
              {t.topbar.simulatedUpiBanner}
            </span>

            <button
              type="button"
              onClick={() => setSearchOpen(true)}
              className="hidden items-center gap-2 rounded-xl border px-3 py-1.5 text-xs sm:inline-flex"
              style={{
                borderColor: 'var(--border)',
                color: 'var(--text-secondary)',
                backgroundColor: 'var(--bg)',
              }}
            >
              <Search className="h-3.5 w-3.5" aria-hidden="true" />
              <span>{t.topbar.searchPlaceholder}</span>
              <kbd className="rounded bg-white px-1.5 py-0.5 text-[10px] font-semibold">
                Ctrl+K
              </kbd>
            </button>
          </div>

          <div className="flex flex-wrap items-center gap-2.5">
            <span
              className="inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold"
              style={{
                backgroundColor: isOnline
                  ? 'var(--success-100)'
                  : 'var(--danger-100)',
                color: isOnline ? 'var(--success-500)' : 'var(--danger-500)',
              }}
            >
              {isOnline ? (
                <Wifi className="h-3.5 w-3.5" aria-hidden="true" />
              ) : (
                <WifiOff className="h-3.5 w-3.5" aria-hidden="true" />
              )}
              <span>{isOnline ? t.topbar.online : t.topbar.offline}</span>
            </span>

            <div
              data-testid="web-lang-toggle"
              role="group"
              aria-label="Language switch"
              className="inline-flex rounded-full border p-0.5"
              style={{ borderColor: 'var(--border)', backgroundColor: 'var(--bg)' }}
            >
              <button
                type="button"
                onClick={() => setLocale('en')}
                className={`rounded-full px-3 py-1 text-xs font-bold transition-colors ${
                  locale === 'en'
                    ? 'bg-[#2E8A63] text-white'
                    : 'text-[#5E6862]'
                }`}
              >
                English
              </button>
              <button
                type="button"
                onClick={() => setLocale('ta')}
                className={`rounded-full px-3 py-1 text-xs font-bold transition-colors ${
                  locale === 'ta'
                    ? 'bg-[#2E8A63] text-white'
                    : 'text-[#5E6862]'
                }`}
              >
                தமிழ்
              </button>
            </div>

            <div
              className="flex items-center gap-2 rounded-full border px-3 py-1 text-xs"
              style={{ borderColor: 'var(--border)' }}
            >
              <span className="font-semibold" style={{ color: 'var(--text-primary)' }}>
                {session?.displayName ?? 'Profile'}
              </span>
              <span
                className="rounded-full px-2 py-0.5 text-[10px] font-bold uppercase"
                style={{
                  backgroundColor: 'var(--primary-50)',
                  color: 'var(--primary-700)',
                }}
              >
                {session?.role ?? '-'}
              </span>
              <button
                type="button"
                onClick={handleSignOut}
                title={t.topbar.signOut}
                aria-label={t.topbar.signOut}
                className="rounded-full p-1 text-[#5E6862] hover:bg-black/5 hover:text-[#C62E4A]"
              >
                <LogOut className="h-3.5 w-3.5" />
              </button>
            </div>
          </div>
        </header>

        {/* Mobile <768px notice */}
        {!phoneHintDismissed && (
          <div
            className="flex items-center justify-between gap-2 border-b px-4 py-2 text-xs md:hidden"
            style={{
              backgroundColor: 'var(--primary-50)',
              borderColor: 'var(--border)',
              color: 'var(--primary-800)',
            }}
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

        {/* Routed page content */}
        <main className="flex-1 overflow-y-auto p-4 lg:p-6">
          <Outlet />
        </main>
      </div>

      {/* Desktop persistent AI Coordinator rail */}
      <div className="hidden lg:flex lg:shrink-0">
        <AiCoordinatorRail summary={summaryQuery.data} />
      </div>

      {/* Narrow screen AI Coordinator drawer + FAB */}
      <button
        type="button"
        data-testid="w09-fab-toggle"
        onClick={() => setMobileAiOpen(true)}
        className="fixed right-5 bottom-5 z-30 inline-flex items-center gap-2 rounded-full px-4 py-3 text-sm font-bold text-white shadow-lg lg:hidden"
        style={{ backgroundColor: 'var(--primary-600)' }}
      >
        <Sparkles className="h-4 w-4" aria-hidden="true" />
        <span>{locale === 'ta' ? 'AI' : 'AI Coordinator'}</span>
      </button>

      {mobileAiOpen && (
        <div
          className="fixed inset-0 z-40 flex justify-end bg-black/45 lg:hidden"
          onClick={() => setMobileAiOpen(false)}
        >
          <div
            className="h-full w-full max-w-[360px] bg-white"
            onClick={(e) => e.stopPropagation()}
          >
            <AiCoordinatorRail
              summary={summaryQuery.data}
              onClose={() => setMobileAiOpen(false)}
            />
          </div>
        </div>
      )}

      <SearchModal
        open={searchOpen}
        onClose={() => setSearchOpen(false)}
        summary={summaryQuery.data}
        isOperator={isOperator}
      />
    </div>
  );
}
