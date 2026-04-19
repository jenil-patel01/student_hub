// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_hub/main.dart';

void main() {
  testWidgets('Splash screen loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const StudyHubApp());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Study Group & Resource Sharing Hub'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Don\'t have an account? Sign up'), findsOneWidget);
  });
}
