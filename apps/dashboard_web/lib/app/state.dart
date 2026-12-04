import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_api/kuralvi_api.dart';

final class WebAuthSession {
  const WebAuthSession({
    required this.accessToken,
    required this.profileId,
    required this.groupId,
    required this.role,
    required this.displayName,
  });

  final String accessToken;
  final String profileId;
  final String groupId;
  final String role;
  final String displayName;

  bool get isOperator => role == 'operator';
}

final webBaseUrlProvider = StateProvider<String>(
  (ref) => const String.fromEnvironment(
    'KURALVI_API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  ),
);

final webLocaleProvider = StateProvider<Locale>((ref) => const Locale('en'));

final webOnlineProvider = StateProvider<bool>((ref) => true);

final webAuthSessionProvider = StateProvider<WebAuthSession?>((ref) => null);

final dashboardPollingIntervalProvider = Provider<Duration>(
  (ref) => const Duration(seconds: 15),
);

final dashboardGatewayProvider = Provider<DashboardGateway>((ref) {
  final baseUrl = ref.watch(webBaseUrlProvider);
  return DioDashboardClient(
    baseUrl: baseUrl,
    accessTokenProvider: () => ref.read(webAuthSessionProvider)?.accessToken,
  );
});

final aiGatewayProvider = Provider<AiGateway>((ref) {
  final baseUrl = ref.watch(webBaseUrlProvider);
  return DioAiClient(
    baseUrl: baseUrl,
    accessTokenProvider: () => ref.read(webAuthSessionProvider)?.accessToken,
  );
});

final ledgerGatewayProvider = Provider<LedgerPayoutGateway>((ref) {
  final baseUrl = ref.watch(webBaseUrlProvider);
  return DioLedgerPayoutClient(
    baseUrl: baseUrl,
    accessTokenProvider: () => ref.read(webAuthSessionProvider)?.accessToken,
  );
});

final class DashboardPollingState {
  const DashboardPollingState({
    this.summary,
    this.loading = false,
    this.errorMessage,
    this.pollCount = 0,
  });

  final DashboardSummaryDto? summary;
  final bool loading;
  final String? errorMessage;
  final int pollCount;

  DashboardPollingState copyWith({
    DashboardSummaryDto? summary,
    bool? loading,
    String? errorMessage,
    bool clearError = false,
    int? pollCount,
  }) {
    return DashboardPollingState(
      summary: summary ?? this.summary,
      loading: loading ?? this.loading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      pollCount: pollCount ?? this.pollCount,
    );
  }
}

final class DashboardSummaryNotifier
    extends StateNotifier<DashboardPollingState> {
  DashboardSummaryNotifier({
    required DashboardGateway gateway,
    required Duration interval,
    required bool Function() isAuthenticated,
    required bool Function() isOnline,
  }) : _gateway = gateway,
       _interval = interval,
       _isAuthenticated = isAuthenticated,
       _isOnline = isOnline,
       super(const DashboardPollingState());

  final DashboardGateway _gateway;
  final Duration _interval;
  final bool Function() _isAuthenticated;
  final bool Function() _isOnline;
  Timer? _timer;

  void startPolling() {
    _timer?.cancel();
    unawaited(refresh());
    _timer = Timer.periodic(_interval, (_) {
      unawaited(refresh());
    });
  }

  void stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> refresh() async {
    if (!_isAuthenticated() || !_isOnline()) return;
    if (!mounted) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final sum = await _gateway.getSummary();
      if (!mounted) return;
      state = DashboardPollingState(
        summary: sum,
        pollCount: state.pollCount + 1,
      );
    } on ApiError catch (err) {
      if (!mounted) return;
      state = state.copyWith(
        loading: false,
        errorMessage: err.message,
        pollCount: state.pollCount + 1,
      );
    } on Object catch (err) {
      if (!mounted) return;
      state = state.copyWith(
        loading: false,
        errorMessage: '$err',
        pollCount: state.pollCount + 1,
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final dashboardSummaryProvider =
    StateNotifierProvider<DashboardSummaryNotifier, DashboardPollingState>((
      ref,
    ) {
      final notifier = DashboardSummaryNotifier(
        gateway: ref.watch(dashboardGatewayProvider),
        interval: ref.watch(dashboardPollingIntervalProvider),
        isAuthenticated: () => ref.read(webAuthSessionProvider) != null,
        isOnline: () => ref.read(webOnlineProvider),
      );
      ref.listen<WebAuthSession?>(webAuthSessionProvider, (_, next) {
        if (next != null) {
          notifier.startPolling();
        } else {
          notifier.stopPolling();
        }
      });
      if (ref.read(webAuthSessionProvider) != null) {
        notifier.startPolling();
      }
      return notifier;
    });

final class W09ChatMessage {
  const W09ChatMessage({
    required this.isUser,
    required this.textTa,
    required this.textEn,
    required this.timestamp,
    this.citations = const <String>[],
    this.suggestPlan,
    this.proposalId,
    this.provider,
    this.sentToPhone = false,
  });

  final bool isUser;
  final String textTa;
  final String textEn;
  final DateTime timestamp;
  final List<String> citations;
  final Map<String, dynamic>? suggestPlan;
  final String? proposalId;
  final String? provider;
  final bool sentToPhone;

  W09ChatMessage copyWith({bool? sentToPhone}) => W09ChatMessage(
    isUser: isUser,
    textTa: textTa,
    textEn: textEn,
    timestamp: timestamp,
    citations: citations,
    suggestPlan: suggestPlan,
    proposalId: proposalId,
    provider: provider,
    sentToPhone: sentToPhone ?? this.sentToPhone,
  );
}

final w09MessagesProvider = StateProvider<List<W09ChatMessage>>(
  (ref) => const <W09ChatMessage>[],
);

final w09LastProviderProvider = StateProvider<String?>((ref) => null);

String formatPaiseInr(int paise) {
  final negative = paise < 0;
  final absPaise = paise.abs();
  final rupees = absPaise ~/ 100;
  final remPaise = absPaise % 100;
  final prefix = negative ? '-₹' : '₹';
  if (remPaise == 0) {
    return '$prefix$rupees';
  }
  return '$prefix$rupees.${remPaise.toString().padLeft(2, '0')}';
}

String formatTimeHms(int? ms) {
  if (ms == null) return '—';
  final dt = DateTime.fromMillisecondsSinceEpoch(ms).toLocal();
  final hh = dt.hour.toString().padLeft(2, '0');
  final mm = dt.minute.toString().padLeft(2, '0');
  final ss = dt.second.toString().padLeft(2, '0');
  return '$hh:$mm:$ss';
}
