import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:set_solver/main.dart';

void main() {
  testWidgets('SetSolverApp renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const SetSolverApp());

    // The app should show the loading indicator while camera initializes
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Initializing Camera...'), findsOneWidget);
  });
}
