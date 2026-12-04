import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_dashboard_web/app/state.dart';
import 'package:kuralvi_dashboard_web/layout/dashboard_shell.dart';
import 'package:kuralvi_dashboard_web/pages/roadmap_page.dart';
import 'package:kuralvi_dashboard_web/pages/w01_login_page.dart';
import 'package:kuralvi_dashboard_web/pages/w02_dashboard_page.dart';
import 'package:kuralvi_dashboard_web/pages/w03_orders_page.dart';
import 'package:kuralvi_dashboard_web/pages/w04_order_detail_page.dart';
import 'package:kuralvi_dashboard_web/pages/w05_members_page.dart';
import 'package:kuralvi_dashboard_web/pages/w06_finance_page.dart';
import 'package:kuralvi_dashboard_web/pages/w07_approvals_page.dart';
import 'package:kuralvi_dashboard_web/pages/w08_reports_page.dart';
import 'package:kuralvi_dashboard_web/pages/w10_audit_page.dart';
import 'package:kuralvi_dashboard_web/pages/w11_settings_page.dart';

GoRouter buildWebRouter(WidgetRef ref, {String initialLocation = '/'}) {
  return GoRouter(
    initialLocation: initialLocation,
    redirect: (context, state) {
      final session = ref.read(webAuthSessionProvider);
      final loc = state.matchedLocation;
      if (session == null && loc != '/login') {
        return '/login';
      }
      if (session != null && loc == '/login') {
        return '/';
      }
      if (session != null &&
          session.isOperator &&
          (loc.startsWith('/finance') || loc.startsWith('/approvals'))) {
        return '/';
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/login',
        builder: (context, state) => const W01LoginPage(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            DashboardShell(currentPath: state.matchedLocation, child: child),
        routes: <RouteBase>[
          GoRoute(
            path: '/',
            builder: (context, state) => const W02DashboardPage(),
          ),
          GoRoute(
            path: '/orders',
            builder: (context, state) => const W03OrdersPage(),
          ),
          GoRoute(
            path: '/orders/:id',
            builder: (context, state) =>
                W04OrderDetailPage(orderId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/members',
            builder: (context, state) => const W05MembersPage(),
          ),
          GoRoute(
            path: '/members/:id',
            builder: (context, state) =>
                W05MembersPage(selectedMemberId: state.pathParameters['id']),
          ),
          GoRoute(
            path: '/finance',
            builder: (context, state) => const W06FinancePage(),
          ),
          GoRoute(
            path: '/finance/:ledgerId',
            builder: (context, state) =>
                W06FinancePage(ledgerId: state.pathParameters['ledgerId']),
          ),
          GoRoute(
            path: '/approvals',
            builder: (context, state) => const W07ApprovalsPage(),
          ),
          GoRoute(
            path: '/inventory',
            builder: (context, state) => const RoadmapModulePage(
              title: 'Inventory',
              description:
                  'Raw cloth stock, yarn batches, and finishing supplies '
                  'tracking (coming soon — shown for vision).',
            ),
          ),
          GoRoute(
            path: '/loans',
            builder: (context, state) => const RoadmapModulePage(
              title: 'Loans & Support',
              description:
                  'SHG internal lending & optional lender export summaries '
                  '(coming soon — shown for vision).',
            ),
          ),
          GoRoute(
            path: '/meetings',
            builder: (context, state) => const RoadmapModulePage(
              title: 'Meetings & Decisions',
              description:
                  'SHG weekly minutes and collective voting records '
                  '(coming soon — shown for vision).',
            ),
          ),
          GoRoute(
            path: '/learning',
            builder: (context, state) => const RoadmapModulePage(
              title: 'Learning',
              description:
                  'Tamil voice-guided tailoring & accounting micro-modules '
                  '(coming soon — shown for vision).',
            ),
          ),
          GoRoute(
            path: '/reports',
            builder: (context, state) => const W08ReportsPage(),
          ),
          GoRoute(
            path: '/audit',
            builder: (context, state) => const W10AuditPage(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const W11SettingsPage(),
          ),
        ],
      ),
    ],
  );
}
