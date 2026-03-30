import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../data/providers/providers.dart';

class AuthenticationScreen extends ConsumerWidget {
  const AuthenticationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMetricsRow(context),
          const SizedBox(height: 24),
          _buildChartsRow(context, ref),
          const SizedBox(height: 24),
          _buildFailureReasonsSection(context),
        ],
      ),
    );
  }

  Widget _buildMetricsRow(BuildContext context) {
    return KpiCardGrid(
      children: [
        KpiCard(
          title: 'Total Auth Requests',
          value: '45,892',
          subtitle: 'Last 24 hours',
          icon: Icons.login,
          iconColor: AppTheme.primaryBlue,
          trend: 12.5,
        ),
        KpiCard(
          title: 'Success Rate',
          value: '98.2%',
          icon: Icons.check_circle,
          iconColor: AppTheme.success,
          trend: 0.5,
        ),
        KpiCard(
          title: 'Avg Response Time',
          value: '124ms',
          icon: Icons.speed,
          iconColor: AppTheme.info,
          trend: -8.3,
        ),
        KpiCard(
          title: 'Token Issuance',
          value: '42,156',
          subtitle: 'Access + Refresh',
          icon: Icons.key,
          iconColor: AppTheme.warning,
        ),
      ],
    );
  }

  Widget _buildChartsRow(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 900;

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: _buildAuthTrendChart(context)),
              const SizedBox(width: 24),
              Expanded(child: _buildAuthByProviderChart(context)),
            ],
          );
        }

        return Column(
          children: [
            _buildAuthTrendChart(context),
            const SizedBox(height: 24),
            _buildAuthByProviderChart(context),
          ],
        );
      },
    );
  }

  Widget _buildAuthTrendChart(BuildContext context) {
    final successData = <FlSpot>[
      const FlSpot(0, 1200),
      const FlSpot(1, 1350),
      const FlSpot(2, 1100),
      const FlSpot(3, 1450),
      const FlSpot(4, 1600),
      const FlSpot(5, 1400),
      const FlSpot(6, 1550),
    ];

    final failureData = <FlSpot>[
      const FlSpot(0, 50),
      const FlSpot(1, 45),
      const FlSpot(2, 60),
      const FlSpot(3, 35),
      const FlSpot(4, 40),
      const FlSpot(5, 55),
      const FlSpot(6, 30),
    ];

    final labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return ChartCard(
      title: 'Authentication Requests',
      subtitle: 'Last 7 days',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildLegendItem('Success', AppTheme.success),
          const SizedBox(width: 16),
          _buildLegendItem('Failed', AppTheme.error),
        ],
      ),
      chart: LoginTrendChart(
        successData: successData,
        failureData: failureData,
        labels: labels,
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildAuthByProviderChart(BuildContext context) {
    final sections = [
      PieChartSectionData(
        value: 45,
        title: '45%',
        color: AppTheme.primaryBlue,
        radius: 40,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        value: 30,
        title: '30%',
        color: AppTheme.success,
        radius: 40,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        value: 15,
        title: '15%',
        color: AppTheme.warning,
        radius: 40,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        value: 10,
        title: '10%',
        color: AppTheme.info,
        radius: 40,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    ];

    return ChartCard(
      title: 'Auth by Provider',
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLegendItem('Email/Password', AppTheme.primaryBlue),
          const SizedBox(height: 4),
          _buildLegendItem('Google', AppTheme.success),
          const SizedBox(height: 4),
          _buildLegendItem('Apple', AppTheme.warning),
          const SizedBox(height: 4),
          _buildLegendItem('Shuyi', AppTheme.info),
        ],
      ),
      chart: ProviderDistributionChart(sections: sections),
      height: 250,
    );
  }

  Widget _buildFailureReasonsSection(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final failureReasons = [
      {'reason': 'Invalid credentials', 'count': 1245, 'percentage': 45.2},
      {'reason': 'Expired token', 'count': 856, 'percentage': 31.1},
      {'reason': 'Account locked', 'count': 324, 'percentage': 11.8},
      {'reason': 'MFA failure', 'count': 198, 'percentage': 7.2},
      {'reason': 'Invalid redirect URI', 'count': 89, 'percentage': 3.2},
      {'reason': 'Other', 'count': 42, 'percentage': 1.5},
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top Failure Reasons',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Last 24 hours',
              style: TextStyle(
                fontSize: 13,
                color:
                    isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            ...failureReasons.map((reason) => _buildFailureReasonItem(
                  context,
                  reason['reason'] as String,
                  reason['count'] as int,
                  reason['percentage'] as double,
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildFailureReasonItem(
    BuildContext context,
    String reason,
    int count,
    double percentage,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                reason,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color:
                      isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                ),
              ),
              Text(
                '$count (${percentage.toStringAsFixed(1)}%)',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: isDark
                ? AppTheme.darkBorder
                : AppTheme.border,
            valueColor: AlwaysStoppedAnimation<Color>(
              percentage > 30 ? AppTheme.error : AppTheme.warning,
            ),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ],
      ),
    );
  }
}
