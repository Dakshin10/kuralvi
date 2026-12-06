import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/app/bootstrap.dart';
import 'package:kuralvi_mobile/app/demo_config.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/router.dart';
import 'package:kuralvi_mobile/features/leader/l01_leader_home_screen.dart';
import 'package:kuralvi_mobile/features/leader/l02_voice_intake_screen.dart';
import 'package:kuralvi_mobile/features/leader/l03_understood_order_screen.dart';
import 'package:kuralvi_mobile/features/leader/l04_feasibility_costing_screen.dart';
import 'package:kuralvi_mobile/features/leader/l05_allocation_screen.dart';
import 'package:kuralvi_mobile/features/leader/l06_order_detail_screen.dart';
import 'package:kuralvi_mobile/features/leader/l07_delay_reassignment_screen.dart';
import 'package:kuralvi_mobile/features/leader/l08_ledger_disputes_screen.dart';
import 'package:kuralvi_mobile/features/leader/l09_payout_approval_screen.dart';
import 'package:kuralvi_mobile/features/leader/l10_group_list_screen.dart';
import 'package:kuralvi_mobile/features/leader/l11_member_detail_screen.dart';
import 'package:kuralvi_mobile/features/leader/l12_orders_list_screen.dart';
import 'package:kuralvi_mobile/features/leader/l13_assisted_entry_screen.dart';
import 'package:kuralvi_mobile/features/leader/l14_sync_center_screen.dart';
import 'package:kuralvi_mobile/features/leader/l15_announcements_screen.dart';
import 'package:kuralvi_mobile/features/leader/l16_more_screen.dart';
import 'package:kuralvi_mobile/features/leader/l17_rules_approvers_screen.dart';
import 'package:kuralvi_mobile/features/leader/l18_activity_feed_screen.dart';
import 'package:kuralvi_mobile/features/leader/l19_payments_screen.dart';
import 'package:kuralvi_mobile/features/member/m01_profile_picker_screen.dart';
import 'package:kuralvi_mobile/features/member/m03_home_screen.dart';
import 'package:kuralvi_mobile/features/member/m04_report_progress_screen.dart';
import 'package:kuralvi_mobile/features/member/m05_my_work_screen.dart';
import 'package:kuralvi_mobile/features/member/m06_my_earnings_screen.dart';
import 'package:kuralvi_mobile/features/member/m07_why_amount_screen.dart';
import 'package:kuralvi_mobile/features/member/m08_dispute_screen.dart';
import 'package:kuralvi_mobile/features/member/m09_agree_payout_screen.dart';
import 'package:kuralvi_mobile/features/member/m10_messages_screen.dart';
import 'package:kuralvi_mobile/features/member/m11_records_screen.dart';
import 'package:kuralvi_mobile/features/member/m12_more_screen.dart';
import 'package:kuralvi_mobile/features/shared/component_gallery_screen.dart';
import 'package:kuralvi_mobile/features/shared/m05_voice_capture_modal.dart';
import 'package:kuralvi_mobile/features/shared/s01_language_screen.dart';
import 'package:kuralvi_mobile/features/shared/s02_join_create_screen.dart';
import 'package:kuralvi_mobile/features/shared/s03_add_profile_screen.dart';
import 'package:kuralvi_mobile/features/shared/s04_voice_consent_screen.dart';
import 'package:kuralvi_mobile/features/shared/s05_model_download_screen.dart';
import 'package:kuralvi_mobile/features/shared/s06_mic_test_screen.dart';
import 'package:kuralvi_mobile/features/shared/s07_settings_screen.dart';
import 'package:kuralvi_mobile/features/shared/s08_help_screen.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

void main() {
  group('S01 Language & ta/en switching', () {
    testWidgets('boots to S01 and switching ta/en updates strings', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: KuralviMobileApp()));
      await tester.pumpAndSettle();

      expect(
        find.text('Choose your language / மொழியைத் தேர்ந்தெடுங்கள்'),
        findsOneWidget,
      );
      expect(find.text('Kuralvi'), findsOneWidget);

      await tester.tap(find.text('தமிழ்'));
      await tester.pumpAndSettle();
      expect(find.text('தொடர்க'), findsOneWidget);

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(find.text('Continue'), findsOneWidget);
    });
  });

  group('Role guard & deep-link normalization', () {
    test('member cannot open any /l/* route', () {
      expect(roleGuardRedirect('/l/home', Role.member), equals('/m/home'));
      expect(
        roleGuardRedirect('/l/orders/ord_1/payout', Role.member),
        equals('/m/home'),
      );
      expect(roleGuardRedirect('/l/group', Role.member), equals('/m/home'));
      expect(roleGuardRedirect('/m/home', Role.member), isNull);
    });

    test('second approver can open only /l/orders/:id/payout among /l/*', () {
      expect(
        roleGuardRedirect('/l/orders/ord_1/payout', Role.approver),
        isNull,
      );
      expect(roleGuardRedirect('/l/home', Role.approver), equals('/m/home'));
      expect(
        roleGuardRedirect('/l/orders/ord_1/allocation', Role.approver),
        equals('/m/home'),
      );
    });

    test('operator can open assisted/sync subset only', () {
      expect(roleGuardRedirect('/l/home', Role.operator), isNull);
      expect(roleGuardRedirect('/l/group/assist', Role.operator), isNull);
      expect(roleGuardRedirect('/l/sync', Role.operator), isNull);
      expect(
        roleGuardRedirect('/l/orders/ord_1/payout', Role.operator),
        equals('/l/home'),
      );
    });

    test('leader can open all /l/* routes', () {
      expect(roleGuardRedirect('/l/home', Role.leader), isNull);
      expect(roleGuardRedirect('/l/orders/ord_1/payout', Role.leader), isNull);
      expect(roleGuardRedirect('/l/rules', Role.leader), isNull);
    });

    test('kuralvi:// deep links map to expected routes', () {
      expect(
        normalizeKuralviDeepLink(Uri.parse('kuralvi://m/work/ord_1')),
        equals('/m/work/ord_1/report'),
      );
      expect(
        normalizeKuralviDeepLink(Uri.parse('kuralvi://m/speak?intent=report')),
        equals('/m/speak?intent=report'),
      );
      expect(
        normalizeKuralviDeepLink(Uri.parse('kuralvi://l/orders/ord_1/delay')),
        equals('/l/orders/ord_1/delay'),
      );
      expect(
        normalizeKuralviDeepLink(Uri.parse('kuralvi://m/earnings')),
        equals('/m/earnings'),
      );
    });

    test('voice navigation global intents', () {
      expect(
        resolveVoiceNavigationIntent('வீடு', Role.member).route,
        equals('/m/home'),
      );
      expect(
        resolveVoiceNavigationIntent('home', Role.leader).route,
        equals('/l/home'),
      );
      expect(
        resolveVoiceNavigationIntent('என் சம்பளம்', Role.member).route,
        equals('/m/earnings'),
      );
      expect(
        resolveVoiceNavigationIntent('புது ஆர்டர்', Role.leader).route,
        equals('/l/intake'),
      );
      expect(
        resolveVoiceNavigationIntent('படிச்சு காட்டு', Role.member).kind,
        equals(VoiceNavKind.readAloud),
      );
      expect(
        resolveVoiceNavigationIntent('பின்னால்', Role.member).kind,
        equals(VoiceNavKind.back),
      );
      expect(
        resolveVoiceNavigationIntent(
          'something else',
          Role.member,
        ).spokenMessage,
        equals('I can help with orders, work and earnings.'),
      );
    });
  });

  group('All routes resolve cleanly without screen ID title prefixes', () {
    testWidgets('all member, shared, and leader routes resolve', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final memberRoutes = <(String, Type)>[
        ('/s01', S01LanguageScreen),
        ('/s02', S02JoinCreateScreen),
        ('/s03', S03AddProfileScreen),
        ('/s04', S04VoiceConsentScreen),
        ('/s05', S05ModelDownloadScreen),
        ('/s06', S06MicTestScreen),
        ('/settings', S07SettingsScreen),
        ('/help', S08HelpScreen),
        ('/m01', M01ProfilePickerScreen),
        ('/m/home', M03HomeScreen),
        ('/m/work', M05MyWorkScreen),
        ('/m/work/ord_1/report', M04ReportProgressScreen),
        ('/m/speak?intent=report', M05VoiceCaptureScreen),
        ('/m/earnings', M06MyEarningsScreen),
        ('/m/earnings/ln_1', M07WhyAmountScreen),
        ('/m/earnings/ln_1/dispute', M08DisputeScreen),
        ('/m/earnings/led_1/agree', M09AgreePayoutScreen),
        ('/m/messages', M10MessagesScreen),
        ('/m/records', M11RecordsScreen),
        ('/m/more', M12MoreScreen),
      ];

      for (final (route, expectedType) in memberRoutes) {
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey('scope_$route'),
            child: KuralviMobileApp(
              key: ValueKey('app_$route'),
              initialLocation: route,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byType(expectedType),
          findsOneWidget,
          reason: 'Member/shared route $route did not render $expectedType',
        );
      }

      final leaderRoutes = <(String, Type)>[
        ('/l/home', L01LeaderHomeScreen),
        ('/l/intake', L02VoiceIntakeScreen),
        ('/l/intake/confirm', L03UnderstoodOrderScreen),
        ('/l/orders', L12OrdersListScreen),
        ('/l/orders/ord_1', L06OrderDetailScreen),
        ('/l/orders/ord_1/costing', L04FeasibilityCostingScreen),
        ('/l/orders/ord_1/allocation', L05AllocationScreen),
        ('/l/orders/ord_1/delay', L07DelayReassignmentScreen),
        ('/l/orders/ord_1/ledger', L08LedgerDisputesScreen),
        ('/l/orders/ord_1/payout', L09PayoutApprovalScreen),
        ('/l/group', L10GroupListScreen),
        ('/l/group/mem_1', L11MemberDetailScreen),
        ('/l/group/assist', L13AssistedEntryScreen),
        ('/l/payments', L19PaymentsScreen),
        ('/l/more', L16MoreScreen),
        ('/l/sync', L14SyncCenterScreen),
        ('/l/announce', L15AnnouncementsScreen),
        ('/l/rules', L17RulesApproversScreen),
        ('/l/activity', L18ActivityFeedScreen),
      ];

      for (final (route, expectedType) in leaderRoutes) {
        final container = ProviderContainer(
          overrides: [
            activeProfileProvider.overrideWith(
              (ref) => const ActiveProfile(
                id: 'mem_kavitha',
                name: 'Kavitha',
                role: Role.leader,
              ),
            ),
          ],
        );
        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: ValueKey('leader_scope_$route'),
            container: container,
            child: KuralviMobileApp(
              key: ValueKey('leader_app_$route'),
              initialLocation: route,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byType(expectedType),
          findsOneWidget,
          reason: 'Leader route $route did not render $expectedType',
        );
        container.dispose();
      }
    });

    testWidgets('/gallery renders all widgets with no overflow at 200% scale', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const ProviderScope(
          key: ValueKey('gallery_scope'),
          child: MediaQuery(
            data: MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(2),
            ),
            child: KuralviMobileApp(
              key: ValueKey('gallery_app'),
              initialLocation: '/gallery',
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(find.byType(ComponentGalleryScreen), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byType(GreetingCard),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byType(GreetingCard), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Pending Payouts (> 0)'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byType(StatTile), findsAtLeastNWidgets(4));
      await tester.scrollUntilVisible(
        find.text('Paid'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byType(StatusPill), findsAtLeastNWidgets(5));
      await tester.scrollUntilVisible(
        find.byType(PinPad),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('kDemoMode gates demo links and centre FAB hides on /m/work', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      expect(kDemoMode, isFalse);

      // S01 never shows visible Demo Sim / Gallery text links directly
      await tester.pumpWidget(
        const ProviderScope(
          key: ValueKey('demo_off_scope'),
          child: KuralviMobileApp(key: ValueKey('demo_off_app')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Demo Sim'), findsNothing);
      expect(find.text('Component Gallery (Debug)'), findsNothing);

      // With kDemoMode = false, long-pressing logo does not open demo sheet
      await tester.longPress(find.byKey(const Key('s01_logo_mark')));
      await tester.pumpAndSettle();
      expect(find.text('Demo Simulation Menu'), findsNothing);

      // With demoModeProvider = true, text links are still hidden on S01,
      // and long-pressing the logo opens the hidden demo sheet
      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('demo_on_scope'),
          overrides: [demoModeProvider.overrideWith((ref) => true)],
          child: const KuralviMobileApp(key: ValueKey('demo_on_app')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Demo Sim'), findsNothing);
      expect(find.text('Component Gallery (Debug)'), findsNothing);
      await tester.longPress(find.byKey(const Key('s01_logo_mark')));
      await tester.pumpAndSettle();
      expect(find.text('Demo Simulation Menu'), findsOneWidget);

      // Centre VoiceOrb FAB visible on /m/home, hidden on /m/work
      await tester.pumpWidget(
        const ProviderScope(
          key: ValueKey('fab_home_scope'),
          child: KuralviMobileApp(
            key: ValueKey('fab_home_app'),
            initialLocation: '/m/home',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(VoiceOrb), findsOneWidget);

      await tester.pumpWidget(
        const ProviderScope(
          key: ValueKey('fab_work_scope'),
          child: KuralviMobileApp(
            key: ValueKey('fab_work_app'),
            initialLocation: '/m/work/ord_1/report',
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Only the screen's own VoiceOrb is present (not a second centre FAB)
      expect(find.byType(VoiceOrb), findsOneWidget);
    });
  });
}
