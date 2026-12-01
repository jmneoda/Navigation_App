// Widget tests that follow the app flow:
// AuthGate -> LoginScreen -> RegisterScreen -> (MainScreen after sign-in).
//
// These tests only use screens and actions that do not call Firebase,
// because tests do not run main() and Firebase is never initialized.
// Validation fails before any FirebaseAuth call is made.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:neoda_navigation_app/login_screen.dart';

void main() {
  Widget buildLogin() => const MaterialApp(home: LoginScreen());

  testWidgets('Login screen shows the form', (WidgetTester tester) async {
    await tester.pumpWidget(buildLogin());

    expect(find.text('Login'), findsWidgets);
    expect(find.widgetWithText(TextFormField, 'Email'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Password'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
    expect(find.text('Create an account'), findsOneWidget);
  });

  testWidgets('Empty login shows validation messages',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildLogin());

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();

    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('Create an account opens the Register screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildLogin());

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    expect(find.text('Register'), findsWidgets);
    expect(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      findsOneWidget,
    );
    expect(find.text('Back to Login'), findsOneWidget);
  });

  testWidgets('Register rejects mismatched passwords',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildLogin());

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'student@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      '123456',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      '654321',
    );

    final registerButton = find.widgetWithText(ElevatedButton, 'Register');
    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pump();

    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  testWidgets('Back to Login returns to the Login screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildLogin());

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    final back = find.text('Back to Login');
    await tester.ensureVisible(back);
    await tester.tap(back);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
  });
}