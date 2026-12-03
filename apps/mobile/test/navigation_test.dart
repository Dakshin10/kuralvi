import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/app/bootstrap.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/router.dart';
import 'package:kuralvi_mobile/features/shared/component_gallery_screen.dart';

void main() {
  group('S01 Language & ta/en switching', () {
    testWidgets('boots to S01 and switching ta/en updates strings',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: KuralviMobileApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('மொழியைத் தேர்வு செய்யவும்'), findsOneWidget);
      expect(find.text('குரல்வி'), findsAtLeastNWidgets(1));

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(find.text('Choose your language'), findsOneWidget);
      expect(find.text('Kuralvi'), findsAtLeastNWidgets(1));
    });
  });

  group('Role guard & deep-link normalization (docs/11)', () {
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

    test('voice navigation global intents (docs/11 §8)', () {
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
        resolveVoiceNavigationIntent('something else', Role.member)
            .spokenMessage,
        equals('I can help with orders, work and earnings.'),
      );
    });
  });

  group('All doc 11 routes resolve in widget tree', () {
    testWidgets('all doc 11 member, shared, and leader routes resolve',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final memberRoutes = <(String, String)>[
        ('/s01', 'தமிழ்'),
        ('/s02', 'S02'),
        ('/s03', 'S03'),
        ('/s04', 'S04'),
        ('/s05', 'S05'),
        ('/s06', 'S06'),
        ('/settings', 'S07'),
        ('/help', 'S08'),
        ('/m01', 'M01'),
        ('/m/home', 'M03'),
        ('/m/work', 'M04'),
        ('/m/work/ord_1/report', 'M04'),
        ('/m/speak?intent=report', 'M05'),
        ('/m/earnings', 'M06'),
        ('/m/earnings/ln_1', 'M07'),
        ('/m/earnings/ln_1/dispute', 'M08'),
        ('/m/earnings/led_1/agree', 'M09'),
        ('/m/messages', 'M10'),
        ('/m/records', 'M11'),
        ('/m/more', 'M12'),
      ];

      for (final (route, expectedId) in memberRoutes) {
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
          find.textContaining(expectedId),
          findsAtLeastNWidgets(1),
          reason: 'Member/shared route $route did not render $expectedId',
        );
      }

      final leaderRoutes = <(String, String)>[
        ('/l/home', 'L01'),
        ('/l/intake', 'L02'),
        ('/l/intake/confirm', 'L03'),
        ('/l/orders', 'L12'),
        ('/l/orders/ord_1', 'L06'),
        ('/l/orders/ord_1/costing', 'L04'),
        ('/l/orders/ord_1/allocation', 'L05'),
        ('/l/orders/ord_1/delay', 'L07'),
        ('/l/orders/ord_1/ledger', 'L08'),
        ('/l/orders/ord_1/payout', 'L09'),
        ('/l/group', 'L10'),
        ('/l/group/mem_1', 'L11'),
        ('/l/group/assist', 'L13'),
        ('/l/more', 'L16'),
        ('/l/sync', 'L14'),
        ('/l/announce', 'L15'),
        ('/l/rules', 'L17'),
        ('/l/activity', 'L18'),
      ];

      for (final (route, expectedId) in leaderRoutes) {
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
          find.textContaining(expectedId),
          findsAtLeastNWidgets(1),
          reason: 'Leader route $route did not render $expectedId',
        );
        container.dispose();
      }
    });

    testWidgets('debug component gallery has no overflow at 200% text scale',
        (tester) async {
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
              initialLocation: '/debug/gallery',
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(find.byType(ComponentGalleryScreen), findsOneWidget);
    });
  });
}
