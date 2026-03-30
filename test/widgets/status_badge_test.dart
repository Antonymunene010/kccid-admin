import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kccid_dashboard/widgets/status_badge.dart';

void main() {
  group('StatusBadge', () {
    testWidgets('renders label', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatusBadge(label: 'Active'),
          ),
        ),
      );

      expect(find.text('Active'), findsOneWidget);
    });

    testWidgets('renders icon when provided', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatusBadge(
              label: 'Success',
              icon: Icons.check,
              variant: BadgeVariant.success,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(find.text('Success'), findsOneWidget);
    });

    testWidgets('success factory creates correct badge',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatusBadge.success('Completed'),
          ),
        ),
      );

      expect(find.text('Completed'), findsOneWidget);
    });

    testWidgets('error factory creates correct badge',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatusBadge.error('Failed'),
          ),
        ),
      );

      expect(find.text('Failed'), findsOneWidget);
    });

    testWidgets('warning factory creates correct badge',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatusBadge.warning('Pending'),
          ),
        ),
      );

      expect(find.text('Pending'), findsOneWidget);
    });

    testWidgets('info factory creates correct badge',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatusBadge.info('Info'),
          ),
        ),
      );

      expect(find.text('Info'), findsOneWidget);
    });
  });

  group('UserStatusBadge', () {
    testWidgets('renders active status', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: UserStatusBadge(status: 'active'),
          ),
        ),
      );

      expect(find.text('Active'), findsOneWidget);
    });

    testWidgets('renders suspended status', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: UserStatusBadge(status: 'suspended'),
          ),
        ),
      );

      expect(find.text('Suspended'), findsOneWidget);
    });

    testWidgets('renders pending status', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: UserStatusBadge(status: 'pending'),
          ),
        ),
      );

      expect(find.text('Pending'), findsOneWidget);
    });
  });

  group('EnvironmentBadge', () {
    testWidgets('renders production environment', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EnvironmentBadge(environment: 'production'),
          ),
        ),
      );

      expect(find.text('Production'), findsOneWidget);
    });

    testWidgets('renders staging environment', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EnvironmentBadge(environment: 'staging'),
          ),
        ),
      );

      expect(find.text('Staging'), findsOneWidget);
    });

    testWidgets('renders development environment', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EnvironmentBadge(environment: 'development'),
          ),
        ),
      );

      expect(find.text('Development'), findsOneWidget);
    });
  });

  group('SeverityBadge', () {
    testWidgets('renders critical severity', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SeverityBadge(severity: 'critical'),
          ),
        ),
      );

      expect(find.text('Critical'), findsOneWidget);
    });

    testWidgets('renders high severity', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SeverityBadge(severity: 'high'),
          ),
        ),
      );

      expect(find.text('High'), findsOneWidget);
    });
  });
}
