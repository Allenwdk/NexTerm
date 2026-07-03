import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nexterm/app.dart';

void main() {
  testWidgets('Nexterm app launches', (WidgetTester tester) async {
    await tester.pumpWidget(const NextermApp());
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
