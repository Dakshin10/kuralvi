import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_dashboard_web/main.dart';

void main() {
  testWidgets('dashboard_web redirects unauthenticated root to W01 login', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: KuralviDashboardWebApp()),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Simulated OTP'), findsOneWidget);
  });
}
