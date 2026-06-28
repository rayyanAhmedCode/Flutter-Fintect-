import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stitch_finsight_finance_analytics/main.dart';

void main() {
  testWidgets('Splash screen loader smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: FinSightApp(),
      ),
    );

    // Verify that our branding elements appear on launch.
    expect(find.text('FinSight'), findsOneWidget);
  });
}
