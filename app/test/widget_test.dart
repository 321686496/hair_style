// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:styletrace/compliance/legal_content.dart';
import 'package:styletrace/main.dart';

void main() {
  testWidgets('onboarding smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'styletrace.consentVersion': kLegalVersion,
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(StyleTraceApp(prefs: prefs));
    await tester.pumpAndSettle();

    expect(find.text('型迹'), findsOneWidget);
    expect(find.text('继续'), findsOneWidget);

    for (int i = 0; i < 3; i++) {
      await tester.tap(find.text('继续'));
      await tester.pumpAndSettle();
    }
    expect(find.text('进入型迹'), findsOneWidget);
  });
}
