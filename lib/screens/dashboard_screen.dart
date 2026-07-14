import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../data/providers/providers.dart';
import '../data/models/models.dart';
import '../services/audit_service.dart';
import '../config/l10n.dart';
import '../screens/settings_screen.dart';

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

    final settingsState = ref.watch(settingsProvider);
    final lang = settingsState.settings['default_language'] as String? ?? 'en';

    return SingleChildScrollView(
      padding: context.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          statsAsync.when(
            data: (stats) => _buildKpiCards(context, stats, lang),
            loading: () => _buildKpiCardsLoading(),
            error: (e, _) => _buildKpiCardsError(context, e, ref, lang),
          ),
          const SizedBox(height: 24),
          _buildChartsRow(context, ref, lang),
          const SizedBox(height: 24),
          _buildBottomRow(context, ref, lang),
        ],
      ),
    );
  }

  Widget _buildKpiCards(BuildContext context, DashboardStats stats, String lang) {
    final numberFormat = NumberFormat('#,###');

    return KpiCardGrid(
      children: [
        KpiCard(
          title: L10n.get('Total Users', lang),
          value: numberFormat.format(stats.totalUsers),
          subtitle: '+${stats.newUsersThisWeek} ${L10n.get('this week', lang)}',
          icon: Icons.people,
          iconColor: AppTheme.primaryBlue,
        ),
        KpiCard(
          title: L10n.get('Active Today', lang),
          value: numberFormat.format(stats.activeUsersToday),
          subtitle: '${stats.activeUsers7Days} ${L10n.get('in 7 days', lang)}',
          icon: Icons.trending_up,
          iconColor: AppTheme.success,
        ),
        KpiCard(
          title: L10n.get('Successful Logins', lang),
          value: numberFormat.format(stats.successfulLogins),
          subtitle: '${stats.loginSuccessRate.toStringAsFixed(1)}% ${L10n.get('success rate', lang)}',
          icon: Icons.login,
          iconColor: AppTheme.success,
        ),
        KpiCard(
          title: L10n.get('Failed Logins', lang),
          value: numberFormat.format(stats.failedLogins),
          subtitle: L10n.get('Last 24 hours', lang),
          icon: Icons.error_outline,
          iconColor: AppTheme.error,
        ),
        KpiCard(
          title: L10n.get('Active Sessions', lang),
          value: numberFormat.format(stats.activeSessions),
          icon: Icons.devices,
          iconColor: AppTheme.info,
        ),
        KpiCard(
          title: L10n.get('Connected Apps', lang),
          value: numberFormat.format(stats.connectedApps),
          icon: Icons.apps,
          iconColor: AppTheme.warning,
        ),
        KpiCard(
          title: L10n.get('System Uptime', lang),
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

  Widget _buildKpiCardsError(BuildContext context, Object error, WidgetRef ref, String lang) {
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
              L10n.get('Failed to load dashboard stats', lang),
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
              label: Text(L10n.get('Retry', lang)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartsRow(BuildContext context, WidgetRef ref, String lang) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > Breakpoints.tablet;

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: _buildLoginTrendChart(context, ref, lang)),
              const SizedBox(width: 24),
              Expanded(child: _buildProviderDistributionChart(context, ref, lang)),
            ],
          );
        }

        return Column(
          children: [
            _buildLoginTrendChart(context, ref, lang),
            const SizedBox(height: 24),
            _buildProviderDistributionChart(context, ref, lang),
          ],
        );
      },
    );
  }

  Widget _buildLoginTrendChart(BuildContext context, WidgetRef ref, String lang) {
    final trendsAsync = ref.watch(loginTrendsProvider(14));

    return trendsAsync.when(
      data: (trends) {
        if (trends.isEmpty) {
          return ChartCard(
            title: L10n.get('Login Activity', lang),
            subtitle: L10n.get('Last 14 days', lang),
            chart: Center(child: Text(L10n.get('No data available', lang))),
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
          title: L10n.get('Login Activity', lang),
          subtitle: L10n.get('Last 14 days', lang),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLegendItem(L10n.get('Success', lang), AppTheme.success),
              const SizedBox(width: 16),
              _buildLegendItem(L10n.get('Failed', lang), AppTheme.error),
            ],
          ),
          chart: LoginTrendChart(
            successData: successData,
            failureData: failureData,
            labels: labels,
          ),
        );
      },
      loading: () => ChartCard(
        title: L10n.get('Login Activity', lang),
        subtitle: L10n.get('Last 14 days', lang),
        chart: const Center(child: CircularProgressIndicator()),
        isLoading: true,
      ),
      error: (e, _) => ChartCard(
        title: L10n.get('Login Activity', lang),
        subtitle: L10n.get('Last 14 days', lang),
        chart: Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildProviderDistributionChart(BuildContext context, WidgetRef ref, String lang) {
    final distributionAsync = ref.watch(providerDistributionProvider);

    return distributionAsync.when(
      data: (distribution) {
        if (distribution.isEmpty) {
          return ChartCard(
            title: L10n.get('Users by Provider', lang),
            chart: Center(child: Text(L10n.get('No data available', lang))),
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
          title: L10n.get('Users by Provider', lang),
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
      loading: () => ChartCard(
        title: L10n.get('Users by Provider', lang),
        chart: const Center(child: CircularProgressIndicator()),
        height: 250,
        isLoading: true,
      ),
      error: (e, _) => ChartCard(
        title: L10n.get('Users by Provider', lang),
        chart: Center(child: Text('${L10n.get('Error', lang)}: $e')),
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

  Widget _buildBottomRow(BuildContext context, WidgetRef ref, String lang) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > Breakpoints.tablet;

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildTopClientsChart(context, ref, lang)),
              const SizedBox(width: 24),
              Expanded(child: _buildRecentActivity(context, ref, lang)),
            ],
          );
        }

        return Column(
          children: [
            _buildTopClientsChart(context, ref, lang),
            const SizedBox(height: 24),
            _buildRecentActivity(context, ref, lang),
          ],
        );
      },
    );
  }

  Widget _buildTopClientsChart(BuildContext context, WidgetRef ref, String lang) {
    final topClientsAsync = ref.watch(topClientAppsProvider(5));

    return topClientsAsync.when(
      data: (clients) {
        if (clients.isEmpty) {
          return ChartCard(
            title: L10n.get('Top Client Apps', lang),
            subtitle: L10n.get('By auth requests', lang),
            chart: Center(child: Text(L10n.get('No data available', lang))),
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
          title: L10n.get('Top Client Apps', lang),
          subtitle: L10n.get('By auth requests', lang),
          chart: TopClientsBarChart(
            barGroups: barGroups,
            labels: labels,
            maxY: maxY * 1.2,
          ),
          height: 250,
        );
      },
      loading: () => ChartCard(
        title: L10n.get('Top Client Apps', lang),
        subtitle: L10n.get('By auth requests', lang),
        chart: const Center(child: CircularProgressIndicator()),
        height: 250,
        isLoading: true,
      ),
      error: (e, _) => ChartCard(
        title: L10n.get('Top Client Apps', lang),
        subtitle: L10n.get('By auth requests', lang),
        chart: Center(child: Text('${L10n.get('Error', lang)}: $e')),
        height: 250,
      ),
    );
  }

  Widget _buildRecentActivity(BuildContext context, WidgetRef ref, String lang) {
    final recentActivityAsync = ref.watch(recentActivityProvider);

    return recentActivityAsync.when(
      data: (items) => ActivityList(
        title: L10n.get('Recent Activity', lang),
        items: items,
        onViewAll: onViewAllActivity,
        viewAllLabel: L10n.get('View all', lang),
        lang: lang,
      ),
      loading: () => ActivityList(
        title: L10n.get('Recent Activity', lang),
        items: const [],
        isLoading: true,
        viewAllLabel: L10n.get('View all', lang),
        lang: lang,
      ),
      error: (_, __) => ActivityList(
        title: L10n.get('Recent Activity', lang),
        items: const [],
        viewAllLabel: L10n.get('View all', lang),
        lang: lang,
      ),
    );
  }
}
