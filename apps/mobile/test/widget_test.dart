import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_mobile/app/bootstrap.dart';

void main() {
  testWidgets('boots to S01 Language screen', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: KuralviMobileApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('மொழியைத் தேர்வு செய்யவும்'), findsOneWidget);
  });
}
