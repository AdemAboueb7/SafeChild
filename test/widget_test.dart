// Basic Flutter widget test for SafeChild app.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:safechild/main.dart';

void main() {
  testWidgets('Splash shows brand (Safe + Child) and primary button', (WidgetTester tester) async {
    await tester.pumpWidget(const SafeChildApp());
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('Safe'), findsOneWidget);
    expect(find.text('Child'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsOneWidget);
  });
}
