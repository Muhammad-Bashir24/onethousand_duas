import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onethousand_duas/app/app.dart';

void main() {
  testWidgets('App initializes with ProviderScope and SplashScreen', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: OneThousandDuasApp(),
      ),
    );
    await tester.pump();

    expect(find.byType(OneThousandDuasApp), findsOneWidget);
    expect(find.text('DUA'), findsOneWidget);

    // Advance past the splash auto-navigation timer so no timer stays pending.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });
}
