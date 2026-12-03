import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_mobile/main.dart';

void main() {
  testWidgets('boots to S01 Language placeholder', (tester) async {
    await tester.pumpWidget(const KuralviMobileApp());
    expect(find.text('S01 — Language (Placeholder)'), findsOneWidget);
  });
}
