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
import { InventoryPage } from './pages/InventoryPage';
import { LoginPage } from './pages/LoginPage';
import { MembersPage } from './pages/MembersPage';
import { OrderDetailPage } from './pages/OrderDetailPage';
import { OrdersPage } from './pages/OrdersPage';
import { ReportsPage } from './pages/ReportsPage';
import { SettingsPage } from './pages/SettingsPage';

function ProtectedShell() {
  const { session } = useApp();
  if (!session || session.role !== 'leader') {
    return <Navigate to="/login" replace />;
  }
  return <DashboardShell />;
}

function PublicOnlyLogin() {
  const { session } = useApp();
  if (session && session.role === 'leader') {
    return <Navigate to="/" replace />;
  }
  return <LoginPage />;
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
        <Route path="/finance" element={<FinancePage />} />
        <Route path="/finance/:ledgerId" element={<FinancePage />} />
        <Route path="/approvals" element={<ApprovalsPage />} />
        <Route path="/announcements" element={<AnnouncementsPage />} />
        <Route path="/inventory" element={<InventoryPage />} />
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
