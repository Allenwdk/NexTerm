import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nex_term/app.dart';

void main() {
  testWidgets('NexTerm app launches', (WidgetTester tester) async {
    await tester.pumpWidget(const NextermApp());
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
