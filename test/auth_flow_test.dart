import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_1/screens/dashboard_page.dart';
import 'package:flutter_application_1/screens/login_page.dart';
import 'package:flutter_application_1/screens/register_page.dart';
import 'package:flutter_application_1/services/auth_service.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AuthService.instance.reset();
  });

  testWidgets('Cannot log in without creating an account first', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    final textFields = find.byType(TextField);
    await tester.enterText(textFields.at(0), 'anggun@example.com');
    await tester.enterText(textFields.at(1), 'secret123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(DashboardPage), findsNothing);
    expect(find.text('Account not found. Please sign up first.'), findsOneWidget);
  });

  testWidgets('Can register an account and then log in with valid credentials', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    await tester.ensureVisible(find.text('Sign up'));
    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterPage), findsOneWidget);

    final regFields = find.byType(TextField);
    await tester.enterText(regFields.at(0), 'Anggun');
    await tester.enterText(regFields.at(1), 'anggun@example.com');
    await tester.enterText(regFields.at(2), 'secret123');
    await tester.enterText(regFields.at(3), 'wrongpass');

    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Sign Up'));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign Up'));
    await tester.pumpAndSettle();

    expect(find.text('Passwords do not match.'), findsOneWidget);
    expect(find.byType(RegisterPage), findsOneWidget);

    await tester.enterText(regFields.at(3), 'secret123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign Up'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);

    // Wrong password should be rejected
    final loginFields = find.byType(TextField);
    await tester.enterText(loginFields.at(0), 'anggun@example.com');
    await tester.enterText(loginFields.at(1), 'wrongpass');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Incorrect email or password.'), findsOneWidget);
    expect(find.byType(DashboardPage), findsNothing);

    // Correct password logs in with registered full name
    await tester.enterText(loginFields.at(1), 'secret123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardPage), findsOneWidget);
    expect(find.text('Hi, Anggun! 👋'), findsOneWidget);
  });
}
