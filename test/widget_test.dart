import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_app/screens/home_page.dart';

void main() {
  testWidgets('shows the Cairo Metro trip planner', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));

    expect(find.text('Plan your trip'), findsOneWidget);
    expect(find.text('Where are you going?'), findsOneWidget);
    expect(find.text('Calculate route'), findsOneWidget);
  });
}
