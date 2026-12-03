import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/features/shared/component_gallery_screen.dart';
import 'package:kuralvi_mobile/features/shared/m05_voice_capture_modal.dart';
import 'package:kuralvi_mobile/features/shared/placeholder_screen.dart';
import 'package:kuralvi_mobile/features/shared/s01_language_screen.dart';
import 'package:kuralvi_mobile/features/shared/s05_model_download_screen.dart';
import 'package:kuralvi_mobile/features/shared/s06_mic_test_screen.dart';

/// Normalizes incoming `kuralvi://` deep links (`docs/11` §7) to GoRouter paths.
String normalizeKuralviDeepLink(Uri uri) {
  if (uri.scheme != 'kuralvi') {
    final path = uri.path.isEmpty ? '/s01' : uri.path;
    return uri.hasQuery ? '$path?${uri.query}' : path;
  }
  final segments = <String>[
    if (uri.host.isNotEmpty) uri.host,
    ...uri.pathSegments.where((s) => s.isNotEmpty),
  ];
  if (segments.isEmpty) return '/s01';

  // `kuralvi://m/work/:orderId` -> `/m/work/:orderId/report` (`docs/11` §7)
  if (segments.length == 3 && segments[0] == 'm' && segments[1] == 'work') {
    final target = '/m/work/${segments[2]}/report';
    return uri.hasQuery ? '$target?${uri.query}' : target;
  }

  final target = '/${segments.join('/')}';
  return uri.hasQuery ? '$target?${uri.query}' : target;
}

/// Role guard redirect (`docs/11` §1-5). Returns null when allowed.
String? roleGuardRedirect(String path, Role role) {
  if (path.startsWith('/l/')) {
    if (role == Role.member) {
      return '/m/home';
    }
    if (role == Role.approver) {
      final payoutMatch = RegExp(r'^/l/orders/[^/]+/payout$').hasMatch(path);
      return payoutMatch ? null : '/m/home';
    }
    if (role == Role.operator) {
      const allowedOperator = {
        '/l/home',
        '/l/group',
        '/l/group/assist',
        '/l/sync',
        '/l/more',
      };
      return allowedOperator.contains(path) ? null : '/l/home';
    }
  }
  return null;
}

GoRouter createKuralviRouter(
  WidgetRef ref, {
  String initialLocation = '/s01',
}) {
  return GoRouter(
    initialLocation: initialLocation,
    redirect: (BuildContext context, GoRouterState state) {
      final uri = state.uri;
      if (uri.scheme == 'kuralvi') {
        return normalizeKuralviDeepLink(uri);
      }
      final role = ref.read(activeProfileProvider).role;
      return roleGuardRedirect(uri.path, role);
    },
    routes: [
      // Shared / onboarding routes
      GoRoute(
        path: '/s01',
        builder: (_, __) => const S01LanguageScreen(),
      ),
      GoRoute(
        path: '/s02',
        builder: (_, __) => const PlaceholderScreen(
          screenId: 'S02',
          title: 'Join or create group',
        ),
      ),
      GoRoute(
        path: '/s03',
        builder: (_, __) => const PlaceholderScreen(
          screenId: 'S03',
          title: 'Add profile on this phone',
        ),
      ),
      GoRoute(
        path: '/s04',
        builder: (_, __) => const PlaceholderScreen(
          screenId: 'S04',
          title: 'Voice consent',
        ),
      ),
      GoRoute(
        path: '/s05',
        builder: (_, __) => const S05ModelDownloadScreen(),
      ),
      GoRoute(
        path: '/s06',
        builder: (_, __) => const S06MicTestScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (_, __) => const PlaceholderScreen(
          screenId: 'S07',
          title: 'Settings & Sync status',
        ),
      ),
      GoRoute(
        path: '/help',
        builder: (_, __) => const PlaceholderScreen(
          screenId: 'S08',
          title: 'Help',
        ),
      ),
      GoRoute(
        path: '/m01',
        builder: (_, __) => const PlaceholderScreen(
          screenId: 'M01',
          title: 'Who is using the phone?',
        ),
      ),
      if (kDebugMode)
        GoRoute(
          path: '/debug/gallery',
          builder: (_, __) => const ComponentGalleryScreen(),
        ),

      // Member fullscreen voice capture & modal routes (`docs/11` §2)
      GoRoute(
        path: '/m/speak',
        builder: (_, state) => M05VoiceCaptureScreen(
          intentHint: state.uri.queryParameters['intent'] ?? 'general',
        ),
      ),
      GoRoute(
        path: '/m/messages',
        builder: (_, __) => const PlaceholderScreen(
          screenId: 'M10',
          title: 'Messages',
        ),
      ),
      GoRoute(
        path: '/m/records',
        builder: (_, __) => const PlaceholderScreen(
          screenId: 'M11',
          title: 'My Records (Roadmap)',
        ),
      ),

      // Member shell (`docs/11` §2)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MemberShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/m/home',
                builder: (_, __) => const PlaceholderScreen(
                  screenId: 'M03',
                  title: 'My Work Today',
                  isTabRoot: true,
                  isHomeTab: true,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/m/work',
                builder: (_, __) => const PlaceholderScreen(
                  screenId: 'M04',
                  title: 'Report Progress',
                  isTabRoot: true,
                ),
                routes: [
                  GoRoute(
                    path: ':orderId/report',
                    builder: (_, state) {
                      final oid = state.pathParameters['orderId'];
                      return PlaceholderScreen(
                        screenId: 'M04',
                        title: 'Report Progress ($oid)',
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/m/earnings',
                builder: (_, __) => const PlaceholderScreen(
                  screenId: 'M06',
                  title: 'My Earnings',
                  isTabRoot: true,
                ),
                routes: [
                  GoRoute(
                    path: ':lineId',
                    builder: (_, state) {
                      final lid = state.pathParameters['lineId'];
                      return PlaceholderScreen(
                        screenId: 'M07',
                        title: 'Why this amount? ($lid)',
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'dispute',
                        builder: (_, state) {
                          final lid = state.pathParameters['lineId'];
                          return PlaceholderScreen(
                            screenId: 'M08',
                            title: 'Raise a problem ($lid)',
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: ':ledgerId/agree',
                    builder: (_, state) {
                      final ledgerId = state.pathParameters['ledgerId'];
                      return PlaceholderScreen(
                        screenId: 'M09',
                        title: 'Agree to payout ($ledgerId)',
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/m/more',
                builder: (_, __) => const PlaceholderScreen(
                  screenId: 'M12',
                  title: 'More',
                  isTabRoot: true,
                ),
              ),
            ],
          ),
        ],
      ),

      // Leader fullscreen intake & sub-routes (`docs/11` §3)
      GoRoute(
        path: '/l/intake',
        builder: (_, __) => const PlaceholderScreen(
          screenId: 'L02',
          title: 'Voice Order Intake',
        ),
        routes: [
          GoRoute(
            path: 'confirm',
            builder: (_, __) => const PlaceholderScreen(
              screenId: 'L03',
              title: 'Understood Order',
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/l/sync',
        builder: (_, __) => const PlaceholderScreen(
          screenId: 'L14',
          title: 'Sync Center',
        ),
      ),
      GoRoute(
        path: '/l/announce',
        builder: (_, __) => const PlaceholderScreen(
          screenId: 'L15',
          title: 'Announcements',
        ),
      ),
      GoRoute(
        path: '/l/rules',
        builder: (_, __) => const PlaceholderScreen(
          screenId: 'L17',
          title: 'Group rules & approvers',
        ),
      ),
      GoRoute(
        path: '/l/activity',
        builder: (_, __) => const PlaceholderScreen(
          screenId: 'L18',
          title: 'Activity (Audit)',
        ),
      ),

      // Leader shell (`docs/11` §3)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            LeaderShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/l/home',
                builder: (_, __) => const PlaceholderScreen(
                  screenId: 'L01',
                  title: 'Leader Home',
                  isTabRoot: true,
                  isHomeTab: true,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/l/orders',
                builder: (_, __) => const PlaceholderScreen(
                  screenId: 'L12',
                  title: 'Orders',
                  isTabRoot: true,
                ),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => PlaceholderScreen(
                      screenId: 'L06',
                      title: 'Order Detail (${state.pathParameters['id']})',
                    ),
                    routes: [
                      GoRoute(
                        path: 'costing',
                        builder: (_, state) {
                          final id = state.pathParameters['id'];
                          return PlaceholderScreen(
                            screenId: 'L04',
                            title: 'Feasibility & Costing ($id)',
                          );
                        },
                      ),
                      GoRoute(
                        path: 'allocation',
                        builder: (_, state) {
                          final id = state.pathParameters['id'];
                          return PlaceholderScreen(
                            screenId: 'L05',
                            title: 'Allocation ($id)',
                          );
                        },
                      ),
                      GoRoute(
                        path: 'delay',
                        builder: (_, state) {
                          final id = state.pathParameters['id'];
                          return PlaceholderScreen(
                            screenId: 'L07',
                            title: 'Delay & Reassignment ($id)',
                          );
                        },
                      ),
                      GoRoute(
                        path: 'ledger',
                        builder: (_, state) {
                          final id = state.pathParameters['id'];
                          return PlaceholderScreen(
                            screenId: 'L08',
                            title: 'Ledger Review ($id)',
                          );
                        },
                      ),
                      GoRoute(
                        path: 'payout',
                        builder: (_, state) {
                          final id = state.pathParameters['id'];
                          return PlaceholderScreen(
                            screenId: 'L09',
                            title: 'Payout Approval ($id)',
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/l/group',
                builder: (_, __) => const PlaceholderScreen(
                  screenId: 'L10',
                  title: 'Group',
                  isTabRoot: true,
                ),
                routes: [
                  GoRoute(
                    path: 'assist',
                    builder: (_, __) => const PlaceholderScreen(
                      screenId: 'L13',
                      title: 'Assisted Entry',
                    ),
                  ),
                  GoRoute(
                    path: ':memberId',
                    builder: (_, state) {
                      final mid = state.pathParameters['memberId'];
                      return PlaceholderScreen(
                        screenId: 'L11',
                        title: 'Member Detail ($mid)',
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/l/more',
                builder: (_, __) => const PlaceholderScreen(
                  screenId: 'L16',
                  title: 'More',
                  isTabRoot: true,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
