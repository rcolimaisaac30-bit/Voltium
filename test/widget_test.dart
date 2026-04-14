import 'package:flutter_test/flutter_test.dart';
import 'package:voltium_flutter/main.dart';

void main() {
  testWidgets('Voltium app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const VoltiumApp());

    // Verify that the login screen is shown
    expect(find.text('Iniciar Sesión'), findsWidgets);
  });
}