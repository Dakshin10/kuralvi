import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/router.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

class KuralviMobileApp extends ConsumerStatefulWidget {
  const KuralviMobileApp({this.initialLocation = '/s01', super.key});

  final String initialLocation;

  @override
  ConsumerState<KuralviMobileApp> createState() => _KuralviMobileAppState();
}

class _KuralviMobileAppState extends ConsumerState<KuralviMobileApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createKuralviRouter(ref, initialLocation: widget.initialLocation);
    final repo = ref.read(kuralviRepositoryProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(repo.getShg().then<void>((_) {}, onError: (_) {}));
    });
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final role = ref.watch(activeProfileProvider).role;
    final settings = ref.watch(appSettingsProvider);

    return MaterialApp.router(
      title: 'Kuralvi (குரல்வி)',
      theme: KuralviTheme.light(isLeaderOrWeb: role == Role.leader),
      locale: locale,
      supportedLocales: KuralviLocalizations.supportedLocales,
      localizationsDelegates: const [
        KuralviLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        if (settings.textScaleFactor <= 1.0 && !settings.reduceMotion) {
          return child;
        }
        final mq = MediaQuery.of(context);
        final effectiveScale =
            mq.textScaler.scale(1) * settings.textScaleFactor;
        return MediaQuery(
          data: mq.copyWith(
            textScaler: TextScaler.linear(effectiveScale),
            disableAnimations: settings.reduceMotion || mq.disableAnimations,
          ),
          child: child,
        );
      },
      routerConfig: _router,
    );
  }
}
