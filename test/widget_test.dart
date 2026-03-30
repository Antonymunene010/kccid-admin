import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kccid_dashboard/main.dart';

void main() {
  testWidgets('App loads login screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: KccIdDashboardApp()),
    );

    await tester.pumpAndSettle();

    expect(find.text('KCC ID'), findsOneWidget);
    expect(find.text('Sign in'), findsWidgets);
  });
}
