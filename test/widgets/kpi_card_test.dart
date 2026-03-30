import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kccid_dashboard/widgets/kpi_card.dart';

void main() {
  group('KpiCard', () {
    testWidgets('renders title and value', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: KpiCard(
              title: 'Total Users',
              value: '1,234',
              icon: Icons.people,
            ),
          ),
        ),
      );

      expect(find.text('Total Users'), findsOneWidget);
      expect(find.text('1,234'), findsOneWidget);
    });

    testWidgets('renders subtitle when provided', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: KpiCard(
              title: 'Active Users',
              value: '500',
              subtitle: '+50 this week',
              icon: Icons.trending_up,
            ),
          ),
        ),
      );

      expect(find.text('Active Users'), findsOneWidget);
      expect(find.text('500'), findsOneWidget);
      expect(find.text('+50 this week'), findsOneWidget);
    });

    testWidgets('renders trend badge when trend is provided',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: KpiCard(
              title: 'Growth',
              value: '25%',
              icon: Icons.show_chart,
              trend: 12.5,
            ),
          ),
        ),
      );

      expect(find.text('+12.5%'), findsOneWidget);
    });

    testWidgets('renders negative trend correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: KpiCard(
              title: 'Errors',
              value: '10',
              icon: Icons.error,
              trend: -5.3,
            ),
          ),
        ),
      );

      expect(find.text('-5.3%'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (WidgetTester tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: KpiCard(
              title: 'Clickable',
              value: '100',
              icon: Icons.touch_app,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(KpiCard));
      expect(tapped, isTrue);
    });
  });

  group('KpiCardGrid', () {
    testWidgets('renders multiple cards', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: KpiCardGrid(
                children: [
                  KpiCard(title: 'Card 1', value: '1', icon: Icons.one_k),
                  KpiCard(title: 'Card 2', value: '2', icon: Icons.two_k),
                  KpiCard(title: 'Card 3', value: '3', icon: Icons.three_k),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Card 1'), findsOneWidget);
      expect(find.text('Card 2'), findsOneWidget);
      expect(find.text('Card 3'), findsOneWidget);
    });
  });
}
