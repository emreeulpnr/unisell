// This is a basic Flutter widget test.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // We pass a simple Container as startScreen just to satisfy the constructor for the test.
    await tester.pumpWidget(const MyApp(startScreen: Scaffold(body: Text("Test"))));

    // Verify that the app builds.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
