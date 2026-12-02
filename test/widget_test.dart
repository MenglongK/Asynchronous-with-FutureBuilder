import 'package:flutter_test/flutter_test.dart';

import 'package:fetchdata/main.dart';

void main() {
  testWidgets('App mounts with NavigationBar and all exercise tabs',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Verify navigation tabs are present
    expect(find.text('Posts (Ex 1 & 2)'), findsOneWidget);
    expect(find.text('Timer (Ex 3)'), findsOneWidget);
    expect(find.text('Isolate (Bonus)'), findsOneWidget);

    // Switch to Timer tab
    await tester.tap(find.text('Timer (Ex 3)'));
    await tester.pump();

    // Verify Countdown screen is mounted
    expect(find.text('Exercise 3: Countdown Timer'), findsOneWidget);

    // Advance clock so all countdown timers complete
    await tester.pump(const Duration(seconds: 11));
  });
}
