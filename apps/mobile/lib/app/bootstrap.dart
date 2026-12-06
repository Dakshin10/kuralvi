import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/router.dart';
import 'package:kuralvi_mobile/data/repositories/repositories.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

class KuralviMobileApp extends ConsumerStatefulWidget {
  const KuralviMobileApp({this.initialLocation = '/s01', super.key});

  final String initialLocation;

  @override
  ConsumerState<KuralviMobileApp> createState() => _KuralviMobileAppState();
}

class _KuralviMobileAppState extends ConsumerState<KuralviMobileApp>
    with WidgetsBindingObserver {
  late final GoRouter _router;
  Timer? _recentSyncTimer;
  Timer? _topToastTimer;
  String? _topToastText;

  @override
  void initState() {
    super.initState();
    _router = createKuralviRouter(ref, initialLocation: widget.initialLocation);
    WidgetsBinding.instance.addObserver(this);
    final repo = ref.read(kuralviRepositoryProvider);
    final prefsStore = ref.read(launchPreferencesStoreProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(repo.getShg().then<void>((_) {}, onError: (_) {}));
      if (widget.initialLocation == '/s01') {
        unawaited(_restoreLaunchChoice(prefsStore));
      }
    });
  }

  Future<void> _restoreLaunchChoice(LaunchPreferencesStore prefsStore) async {
    try {
      final prefs = await prefsStore.load();
      if (!mounted || prefs == null) return;
      ref.read(localeProvider.notifier).state = Locale(prefs.languageCode);
      ref.read(activeProfileProvider.notifier).state = ActiveProfile(
        id: prefs.memberId,
        name: prefs.memberName,
        role: prefs.role,
        groupId: prefs.groupId,
        groupName: prefs.groupName,
      );
      _router.go(prefs.role == Role.leader ? '/l/home' : '/m/home');
    } on Object catch (_) {}
  }

  Future<void> _handleBackOnline() async {
    final count = await performPendingSync(ref);
    if (!mounted) return;
    final isTa = ref.read(localeProvider).languageCode == 'ta';
    final message = count > 0
        ? (isTa
              ? 'இணையம் திரும்பியது · $count மாற்றங்கள் ஒத்திசைக்கப்பட்டன ✓'
              : 'Back online · $count '
                    '${count == 1 ? 'change' : 'changes'} synced ✓')
        : (isTa
              ? 'இணையம் திரும்பியது · அனைத்தும் ஒத்திசைக்கப்பட்டது ✓'
              : 'Back online · All data synced ✓');
    _topToastTimer?.cancel();
    setState(() => _topToastText = message);
    _topToastTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() => _topToastText = null);
    });
  }

  static const _tabHomes = <String, String>{
    '/l/orders': '/l/home',
    '/l/group': '/l/home',
    '/l/payments': '/l/home',
    '/m/work': '/m/home',
    '/m/earnings': '/m/home',
    '/m/messages': '/m/home',
  };
  static const _homes = <String>{'/l/home', '/m/home'};

  /// System back: pushed screens pop normally; a tab root returns to Home;
  /// Home asks before exiting.
  @override
  Future<bool> didPopRoute() async {
    if (_router.canPop()) return false;
    final path = _router.routeInformationProvider.value.uri.path;
    final home = _tabHomes[path];
    if (home != null) {
      _router.go(home);
      return true;
    }
    if (_homes.contains(path)) {
      final context = _router.routerDelegate.navigatorKey.currentContext;
      if (context == null) return false;
      final l10n = KuralviLocalizations.of(context);
      final exit = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.exitPrompt),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l10n.confirm),
            ),
          ],
        ),
      );
      if (exit ?? false) unawaited(SystemNavigator.pop());
      return true;
    }
    return false;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _recentSyncTimer?.cancel();
    _topToastTimer?.cancel();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen<bool>(onlineConnectivityProvider, (prev, next) {
        if (prev == false && next == true) {
          unawaited(_handleBackOnline());
        } else if (next == false) {
          ref.read(syncStateProvider.notifier).state =
              SyncVisualState.savedLocally;
        }
      })
      ..listen<Set<String>>(recentlySyncedItemIdsProvider, (prev, next) {
        if (next.isEmpty) return;
        _recentSyncTimer?.cancel();
        _recentSyncTimer = Timer(const Duration(seconds: 3), () {
          if (!mounted) return;
          ref.read(recentlySyncedItemIdsProvider.notifier).state =
              const <String>{};
        });
      });

    final locale = ref.watch(localeProvider);
    final role = ref.watch(activeProfileProvider).role;
    final settings = ref.watch(appSettingsProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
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
        var content = child;
        if (settings.textScaleFactor > 1.0 || settings.reduceMotion) {
          final mq = MediaQuery.of(context);
          final effectiveScale =
              mq.textScaler.scale(1) * settings.textScaleFactor;
          content = MediaQuery(
            data: mq.copyWith(
              textScaler: TextScaler.linear(effectiveScale),
              disableAnimations: settings.reduceMotion || mq.disableAnimations,
            ),
            child: child,
          );
        }
        final toast = _topToastText;
        if (toast == null) return content;
        return Stack(
          children: [
            content,
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    KuralviSpacing.s16,
                    KuralviSpacing.s12,
                    KuralviSpacing.s16,
                    0,
                  ),
                  child: Material(
                    key: const Key('back_online_sync_snackbar'),
                    color: KuralviColors.primaryDark,
                    elevation: 4,
                    borderRadius: BorderRadius.circular(
                      KuralviSpacing.radiusChip,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: KuralviSpacing.s16,
                        vertical: KuralviSpacing.s12,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.cloud_done_rounded,
                            color: KuralviColors.onPrimary,
                            size: 18,
                          ),
                          const SizedBox(width: KuralviSpacing.s8),
                          Expanded(
                            child: Text(
                              toast,
                              style: KuralviTypography.body.copyWith(
                                color: KuralviColors.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
      routerConfig: _router,
    );
  }
}
