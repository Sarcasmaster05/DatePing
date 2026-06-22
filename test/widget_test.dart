import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:date_ping/app.dart';

void main() {
  testWidgets('DatePing smoke test', (WidgetTester tester) async {
    // Build the app and trigger a frame.
    await tester.pumpWidget(const DatePingApp());

    // Verify the app renders without crashing.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
