import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_dashboard_web/app/router.dart';
import 'package:kuralvi_dashboard_web/app/state.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

void main() {
  runApp(const ProviderScope(child: KuralviDashboardWebApp()));
}

/// Root Flutter Web application (`docs/14`, `docs/15` §9, `docs/24`).
class KuralviDashboardWebApp extends ConsumerStatefulWidget {
  const KuralviDashboardWebApp({this.initialLocation = '/', super.key});

  final String initialLocation;

  @override
  ConsumerState<KuralviDashboardWebApp> createState() =>
      _KuralviDashboardWebAppState();
}

class _KuralviDashboardWebAppState
    extends ConsumerState<KuralviDashboardWebApp> {
  late final GoRouter _router = buildWebRouter(
    ref,
    initialLocation: widget.initialLocation,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(webLocaleProvider);
    ref.listen<WebAuthSession?>(webAuthSessionProvider, (_, __) {
      _router.refresh();
    });

    return MaterialApp.router(
      title: 'Kuralvi Dashboard · குரல்வி',
      theme: KuralviTheme.light(isLeaderOrWeb: true),
      locale: locale,
      supportedLocales: KuralviLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        KuralviLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: _router,
    );
  }
}
