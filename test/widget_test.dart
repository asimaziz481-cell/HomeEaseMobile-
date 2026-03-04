import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeease/main.dart'; // package name correct hai

void main() {
  testWidgets('HomeEaseApp smoke test', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(const HomeEaseApp());

    // Example: check if a widget exists
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
