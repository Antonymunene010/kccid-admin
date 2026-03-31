import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../data/providers/providers.dart';
import '../data/models/models.dart';
import '../services/audit_service.dart';

final recentActivityProvider =
    FutureProvider.autoDispose<List<ActivityItem>>((ref) async {
  final response = await AuditService().getAuditLogs(perPage: 5);

  return response.data.map((log) {
    return ActivityItem(
      title: log.actionLabel,
      subtitle: log.actorDisplay,
      description: log.targetDisplay != '-'
          ? log.targetDisplay
          : (log.errorMessage ?? log.ipAddress),
      timestamp: log.createdAt,
      icon: _activityIconForAction(log.action),
      iconColor: _activityColorForAction(log.action, log.success),
      success: log.success,
    );
  }).toList();
});

IconData _activityIconForAction(String action) {
  switch (action) {
    case 'login':
      return Icons.login;
    case 'logout':
      return Icons.logout;
    case 'register':
      return Icons.person_add;
    case 'session_revoke':
      return Icons.devices_other;
    case 'user_suspend':
      return Icons.block;
    case 'password_reset':
    case 'password_change':
      return Icons.lock_reset;
    default:
      return Icons.history;
  }
}

Color _activityColorForAction(String action, bool success) {
  if (!success) {
    return AppTheme.error;
  }

  switch (action) {
    case 'register':
      return AppTheme.success;
    case 'login':
    case 'logout':
      return AppTheme.primaryBlue;
    case 'password_reset':
    case 'password_change':
      return AppTheme.warning;
    default:
      return AppTheme.info;
  }
}

class DashboardScreen extends ConsumerWidget {
  final VoidCallback? onViewAllActivity;

  const DashboardScreen({super.key, this.onViewAllActivity});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          statsAsync.when(
            data: (stats) => _buildKpiCards(context, stats),
            loading: () => _buildKpiCardsLoading(),
            error: (e, _) => _buildKpiCardsError(context, e, ref),
          ),
          const SizedBox(height: 24),
          _buildChartsRow(context, ref),
          const SizedBox(height: 24),
          _buildBottomRow(context, ref),
        ],
      ),
    );
  }

  Widget _buildKpiCards(BuildContext context, DashboardStats stats) {
    final numberFormat = NumberFormat('#,###');

    return KpiCardGrid(
      children: [
        KpiCard(
          title: 'Total Users',
          value: numberFormat.format(stats.totalUsers),
          subtitle: '+${stats.newUsersThisWeek} this week',
          icon: Icons.people,
          iconColor: AppTheme.primaryBlue,
        ),
        KpiCard(
          title: 'Active Today',
          value: numberFormat.format(stats.activeUsersToday),
          subtitle: '${stats.activeUsers7Days} in 7 days',
          icon: Icons.trending_up,
          iconColor: AppTheme.success,
        ),
        KpiCard(
          title: 'Successful Logins',
          value: numberFormat.format(stats.successfulLogins),
          subtitle: '${stats.loginSuccessRate.toStringAsFixed(1)}% success rate',
          icon: Icons.login,
          iconColor: AppTheme.success,
        ),
        KpiCard(
          title: 'Failed Logins',
          value: numberFormat.format(stats.failedLogins),
          subtitle: 'Last 24 hours',
          icon: Icons.error_outline,
          iconColor: AppTheme.error,
        ),
        KpiCard(
          title: 'Active Sessions',
          value: numberFormat.format(stats.activeSessions),
          icon: Icons.devices,
          iconColor: AppTheme.info,
        ),
        KpiCard(
          title: 'Connected Apps',
          value: numberFormat.format(stats.connectedApps),
          icon: Icons.apps,
          iconColor: AppTheme.warning,
        ),
        KpiCard(
          title: 'System Uptime',
          value: '${stats.systemUptime.toStringAsFixed(2)}%',
          icon: Icons.check_circle,
          iconColor: AppTheme.success,
        ),
      ],
    );
  }

  Widget _buildKpiCardsLoading() {
    return KpiCardGrid(
      children: List.generate(
        8,
        (index) => const Card(
          child: SizedBox(
            height: 140,
            child: Center(child: CircularProgressIndicator()),
          ),
        ),
      ),
    );
  }

  Widget _buildKpiCardsError(BuildContext context, Object error, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: AppTheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to load dashboard stats',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => ref.invalidate(dashboardStatsProvider),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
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
              Expanded(flex: 2, child: _buildLoginTrendChart(context, ref)),
              const SizedBox(width: 24),
              Expanded(child: _buildProviderDistributionChart(context, ref)),
            ],
          );
        }

        return Column(
          children: [
            _buildLoginTrendChart(context, ref),
            const SizedBox(height: 24),
            _buildProviderDistributionChart(context, ref),
          ],
        );
      },
    );
  }

  Widget _buildLoginTrendChart(BuildContext context, WidgetRef ref) {
    final trendsAsync = ref.watch(loginTrendsProvider(14));

    return trendsAsync.when(
      data: (trends) {
        if (trends.isEmpty) {
          return ChartCard(
            title: 'Login Activity',
            subtitle: 'Last 14 days',
            chart: const Center(child: Text('No data available')),
          );
        }

        final successData = <FlSpot>[];
        final failureData = <FlSpot>[];
        final labels = <String>[];

        for (var i = 0; i < trends.length; i++) {
          successData.add(FlSpot(i.toDouble(), trends[i].successful.toDouble()));
          failureData.add(FlSpot(i.toDouble(), trends[i].failed.toDouble()));
          labels.add(DateFormat('MM/dd').format(trends[i].date));
        }

        return ChartCard(
          title: 'Login Activity',
          subtitle: 'Last 14 days',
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
      },
      loading: () => const ChartCard(
        title: 'Login Activity',
        subtitle: 'Last 14 days',
        chart: Center(child: CircularProgressIndicator()),
        isLoading: true,
      ),
      error: (e, _) => ChartCard(
        title: 'Login Activity',
        subtitle: 'Last 14 days',
        chart: Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildProviderDistributionChart(BuildContext context, WidgetRef ref) {
    final distributionAsync = ref.watch(providerDistributionProvider);

    return distributionAsync.when(
      data: (distribution) {
        if (distribution.isEmpty) {
          return ChartCard(
            title: 'Users by Provider',
            chart: const Center(child: Text('No data available')),
            height: 250,
          );
        }

        final colors = [
          AppTheme.primaryBlue,
          AppTheme.success,
          AppTheme.warning,
          AppTheme.error,
          AppTheme.info,
        ];

        final sections = distribution.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return PieChartSectionData(
            value: item.percentage,
            title: '${item.percentage.toStringAsFixed(1)}%',
            color: colors[index % colors.length],
            radius: 40,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          );
        }).toList();

        return ChartCard(
          title: 'Users by Provider',
          trailing: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: distribution.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: _buildLegendItem(
                  item.providerLabel,
                  colors[index % colors.length],
                ),
              );
            }).toList(),
          ),
          chart: ProviderDistributionChart(sections: sections),
          height: 250,
        );
      },
      loading: () => const ChartCard(
        title: 'Users by Provider',
        chart: Center(child: CircularProgressIndicator()),
        height: 250,
        isLoading: true,
      ),
      error: (e, _) => ChartCard(
        title: 'Users by Provider',
        chart: Center(child: Text('Error: $e')),
        height: 250,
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
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildBottomRow(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 900;

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildTopClientsChart(context, ref)),
              const SizedBox(width: 24),
              Expanded(child: _buildRecentActivity(context, ref)),
            ],
          );
        }

        return Column(
          children: [
            _buildTopClientsChart(context, ref),
            const SizedBox(height: 24),
            _buildRecentActivity(context, ref),
          ],
        );
      },
    );
  }

  Widget _buildTopClientsChart(BuildContext context, WidgetRef ref) {
    final topClientsAsync = ref.watch(topClientAppsProvider(5));

    return topClientsAsync.when(
      data: (clients) {
        if (clients.isEmpty) {
          return ChartCard(
            title: 'Top Client Apps',
            subtitle: 'By auth requests',
            chart: const Center(child: Text('No data available')),
            height: 250,
          );
        }

        final maxY = clients
            .map((c) => c.authRequests.toDouble())
            .reduce((a, b) => a > b ? a : b);

        final barGroups = clients.asMap().entries.map((entry) {
          return BarChartGroupData(
            x: entry.key,
            barRods: [
              BarChartRodData(
                toY: entry.value.authRequests.toDouble(),
                color: AppTheme.primaryBlue,
                width: 20,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ],
          );
        }).toList();

        final labels = clients.map((c) => c.name).toList();

        return ChartCard(
          title: 'Top Client Apps',
          subtitle: 'By auth requests',
          chart: TopClientsBarChart(
            barGroups: barGroups,
            labels: labels,
            maxY: maxY * 1.2,
          ),
          height: 250,
        );
      },
      loading: () => const ChartCard(
        title: 'Top Client Apps',
        subtitle: 'By auth requests',
        chart: Center(child: CircularProgressIndicator()),
        height: 250,
        isLoading: true,
      ),
      error: (e, _) => ChartCard(
        title: 'Top Client Apps',
        subtitle: 'By auth requests',
        chart: Center(child: Text('Error: $e')),
        height: 250,
      ),
    );
  }

  Widget _buildRecentActivity(BuildContext context, WidgetRef ref) {
    final recentActivityAsync = ref.watch(recentActivityProvider);

    return recentActivityAsync.when(
      data: (items) => ActivityList(
        title: 'Recent Activity',
        items: items,
        onViewAll: onViewAllActivity,
      ),
      loading: () => const ActivityList(
        title: 'Recent Activity',
        items: [],
        isLoading: true,
      ),
      error: (_, __) => const ActivityList(
        title: 'Recent Activity',
        items: [],
      ),
    );
  }
}
