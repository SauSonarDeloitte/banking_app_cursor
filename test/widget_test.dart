import 'package:flutter_test/flutter_test.dart';

import 'package:banking_app_cursor/app/service_locator.dart';
import 'package:banking_app_cursor/features/auth/presentation/screens/login_screen.dart';
import 'package:flutter/material.dart';

void main() {
  setUpAll(() async {
    await sl.reset();
    await setupLocator();
  });

  testWidgets('Login screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginScreen(),
      ),
    );

    expect(find.text('Banking App'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
