import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_dashboard_web/main.dart';

void main() {
  testWidgets('dashboard_web placeholder test', (tester) async {
    await tester.pumpWidget(const KuralviDashboardWebApp());
    expect(find.text('Kuralvi Web Dashboard — Placeholder'), findsOneWidget);
  });
}
