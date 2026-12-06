import { QueryClientProvider } from '@tanstack/react-query';
import { useState } from 'react';
import { BrowserRouter, Navigate, Route, Routes } from 'react-router-dom';
import { createAppQueryClient } from './api/queryClient';
import { DashboardShell } from './components/DashboardShell';
import { AppProvider, useApp, type AppProviderProps } from './context/AppContext';
import { AnnouncementsPage } from './pages/AnnouncementsPage';
import { ApprovalsPage } from './pages/ApprovalsPage';
import { AuditPage } from './pages/AuditPage';
import { DashboardPage } from './pages/DashboardPage';
import { FinancePage } from './pages/FinancePage';
import { LoginPage } from './pages/LoginPage';
import { MembersPage } from './pages/MembersPage';
import { OrderDetailPage } from './pages/OrderDetailPage';
import { OrdersPage } from './pages/OrdersPage';
import { ReportsPage } from './pages/ReportsPage';
import { RoadmapPage } from './pages/RoadmapPage';
import { SettingsPage } from './pages/SettingsPage';

function ProtectedShell() {
  const { session } = useApp();
  if (!session) {
    return <Navigate to="/login" replace />;
  }
  return <DashboardShell />;
}

function PublicOnlyLogin() {
  const { session } = useApp();
  if (session) {
    return <Navigate to="/" replace />;
  }
  return <LoginPage />;
}

function OperatorRestricted({ children }: { children: React.ReactNode }) {
  const { isOperator } = useApp();
  if (isOperator) {
    return <Navigate to="/" replace />;
  }
  return <>{children}</>;
}

export function AppRoutes() {
  return (
    <Routes>
      <Route path="/login" element={<PublicOnlyLogin />} />
      <Route element={<ProtectedShell />}>
        <Route path="/" element={<DashboardPage />} />
        <Route path="/orders" element={<OrdersPage />} />
        <Route path="/orders/:orderId" element={<OrderDetailPage />} />
        <Route path="/members" element={<MembersPage />} />
        <Route path="/members/:memberId" element={<MembersPage />} />
        <Route
          path="/finance"
          element={
            <OperatorRestricted>
              <FinancePage />
            </OperatorRestricted>
          }
        />
        <Route
          path="/finance/:ledgerId"
          element={
            <OperatorRestricted>
              <FinancePage />
            </OperatorRestricted>
          }
        />
        <Route
          path="/approvals"
          element={
            <OperatorRestricted>
              <ApprovalsPage />
            </OperatorRestricted>
          }
        />
        <Route path="/announcements" element={<AnnouncementsPage />} />
        <Route
          path="/inventory"
          element={
            <RoadmapPage
              title="Inventory"
              description="Raw cloth stock, yarn batches, and finishing supplies tracking (coming soon — shown for vision)."
            />
          }
        />
        <Route
          path="/loans"
          element={
            <RoadmapPage
              title="Loans & Support"
              description="SHG internal lending & optional lender export summaries (coming soon — shown for vision)."
            />
          }
        />
        <Route
          path="/meetings"
          element={
            <RoadmapPage
              title="Meetings & Decisions"
              description="SHG weekly minutes and collective voting records (coming soon — shown for vision)."
            />
          }
        />
        <Route
          path="/learning"
          element={
            <RoadmapPage
              title="Learning"
              description="Tamil voice-guided tailoring & accounting micro-modules (coming soon — shown for vision)."
            />
          }
        />
        <Route path="/reports" element={<ReportsPage />} />
        <Route path="/audit" element={<AuditPage />} />
        <Route path="/settings" element={<SettingsPage />} />
      </Route>
      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
}

export function App({
  providerProps,
}: {
  providerProps?: Omit<AppProviderProps, 'children'>;
}) {
  const [queryClient] = useState(createAppQueryClient);

  return (
    <QueryClientProvider client={queryClient}>
      <AppProvider {...providerProps}>
        <BrowserRouter>
          <AppRoutes />
        </BrowserRouter>
      </AppProvider>
    </QueryClientProvider>
  );
}
