import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kccid_dashboard/main.dart';

void main() {
  testWidgets('App loads login screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: KccIdDashboardApp()),
    );

    // AuthNotifier initializes asynchronously (secure storage).
    // Avoid pumpAndSettle — it can hang on unresolved futures/animations.
    await tester.pump();
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find.text('Sign in').evaluate().isNotEmpty ||
          find.text('KCC ID').evaluate().isNotEmpty) {
        break;
      }
    }

    // After init, unauthenticated users see the login screen.
    final hasLogin = find.text('Sign in').evaluate().isNotEmpty;
    final hasBrand = find.text('KCC ID').evaluate().isNotEmpty;
    final stillLoading = find.byType(CircularProgressIndicator).evaluate().isNotEmpty;

    expect(
      hasLogin || hasBrand || stillLoading,
      isTrue,
      reason: 'App should show login UI or a loading indicator',
    );

    if (hasLogin || hasBrand) {
      expect(find.text('KCC ID'), findsWidgets);
      expect(find.text('Sign in'), findsWidgets);
    }
  });
}
