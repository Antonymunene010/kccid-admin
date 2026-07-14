import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../data/providers/providers.dart';
import '../data/models/models.dart';
import '../services/audit_service.dart';
import '../config/l10n.dart';
import '../screens/settings_screen.dart';

final authenticationFailureReasonsProvider =
    FutureProvider.autoDispose<List<MapEntry<String, int>>>((ref) async {
  final response = await AuditService().getAuditLogs(perPage: 100, success: false);
  final grouped = <String, int>{};

  for (final log in response.data) {
    final reason = log.errorMessage ?? L10n.get('Authentication failed', 'en');
    grouped.update(reason, (value) => value + 1, ifAbsent: () => 1);
  }

  final sorted = grouped.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  return sorted.take(6).toList();
});

class AuthenticationScreen extends ConsumerWidget {
  const AuthenticationScreen({super.key});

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
            data: (stats) => _buildMetricsRow(context, stats, lang),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('${L10n.get('Error', lang)}: $e')),
          ),
          const SizedBox(height: 24),
          _buildChartsRow(context, ref, lang),
          const SizedBox(height: 24),
          _buildFailureReasonsSection(context, ref, lang),
        ],
      ),
    );
  }

  Widget _buildMetricsRow(BuildContext context, DashboardStats stats, String lang) {
    final totalAuthRequests = stats.successfulLogins + stats.failedLogins;
    final successRate = totalAuthRequests == 0
        ? 0.0
        : (stats.successfulLogins / totalAuthRequests) * 100;

    return KpiCardGrid(
      children: [
        KpiCard(
          title: L10n.get('Total Auth Requests', lang),
          value: totalAuthRequests.toString(),
          subtitle: L10n.get('Last 24 hours', lang),
          icon: Icons.login,
          iconColor: AppTheme.primaryBlue,
        ),
        KpiCard(
          title: L10n.get('Success Rate', lang),
          value: '${successRate.toStringAsFixed(1)}%',
          icon: Icons.check_circle,
          iconColor: AppTheme.success,
        ),
        KpiCard(
          title: L10n.get('Failed Requests', lang),
          value: stats.failedLogins.toString(),
          subtitle: L10n.get('Last 24 hours', lang),
          icon: Icons.error_outline,
          iconColor: AppTheme.info,
        ),
        KpiCard(
          title: L10n.get('Token Issuance', lang),
          value: stats.successfulLogins.toString(),
          subtitle: L10n.get('Successful token events', lang),
          icon: Icons.key,
          iconColor: AppTheme.warning,
        ),
      ],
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
              Expanded(flex: 2, child: _buildAuthTrendChart(context, ref, lang)),
              const SizedBox(width: 24),
              Expanded(child: _buildAuthByProviderChart(context, ref, lang)),
            ],
          );
        }

        return Column(
          children: [
            _buildAuthTrendChart(context, ref, lang),
            const SizedBox(height: 24),
            _buildAuthByProviderChart(context, ref, lang),
          ],
        );
      },
    );
  }

  Widget _buildAuthTrendChart(BuildContext context, WidgetRef ref, String lang) {
    final trendsAsync = ref.watch(loginTrendsProvider(7));

    return trendsAsync.when(
      data: (trends) {
        final successData = <FlSpot>[];
        final failureData = <FlSpot>[];
        final labels = <String>[];

        for (var i = 0; i < trends.length; i++) {
          successData.add(FlSpot(i.toDouble(), trends[i].successful.toDouble()));
          failureData.add(FlSpot(i.toDouble(), trends[i].failed.toDouble()));
          labels.add(L10n.get(['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][i % 7], lang));
        }

        return ChartCard(
          title: L10n.get('Authentication Requests', lang),
          subtitle: L10n.get('Last 7 days', lang),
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
        title: L10n.get('Authentication Requests', lang),
        subtitle: L10n.get('Last 7 days', lang),
        chart: const Center(child: CircularProgressIndicator()),
        isLoading: true,
      ),
      error: (e, _) => ChartCard(
        title: L10n.get('Authentication Requests', lang),
        subtitle: L10n.get('Last 7 days', lang),
        chart: Center(child: Text('${L10n.get('Error', lang)}: $e')),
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

  Widget _buildAuthByProviderChart(BuildContext context, WidgetRef ref, String lang) {
    final distributionAsync = ref.watch(providerDistributionProvider);

    return distributionAsync.when(
      data: (distribution) {
        final colors = [
          AppTheme.primaryBlue,
          AppTheme.success,
          AppTheme.warning,
          AppTheme.info,
          AppTheme.error,
        ];

        final sections = distribution.asMap().entries.map((entry) {
          final item = entry.value;
          return PieChartSectionData(
            value: item.percentage,
            title: '${item.percentage.toStringAsFixed(0)}%',
            color: colors[entry.key % colors.length],
            radius: 40,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          );
        }).toList();

        return ChartCard(
          title: L10n.get('Auth by Provider', lang),
          trailing: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: distribution.asMap().entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: _buildLegendItem(
                  entry.value.providerLabel,
                  colors[entry.key % colors.length],
                ),
              );
            }).toList(),
          ),
          chart: ProviderDistributionChart(sections: sections),
          height: 250,
        );
      },
      loading: () => ChartCard(
        title: L10n.get('Auth by Provider', lang),
        chart: const Center(child: CircularProgressIndicator()),
        height: 250,
        isLoading: true,
      ),
      error: (e, _) => ChartCard(
        title: L10n.get('Auth by Provider', lang),
        chart: Center(child: Text('Error: $e')),
        height: 250,
      ),
    );
  }

  Widget _buildFailureReasonsSection(BuildContext context, WidgetRef ref, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final failureReasonsAsync = ref.watch(authenticationFailureReasonsProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              L10n.get('Top Failure Reasons', lang),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              L10n.get('Last 24 hours', lang),
              style: TextStyle(
                fontSize: 13,
                color:
                    isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            failureReasonsAsync.when(
              data: (reasons) {
                final total = reasons.fold<int>(0, (sum, item) => sum + item.value);
                if (reasons.isEmpty || total == 0) {
                  return Text(
                    L10n.get('No data available', lang),
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? AppTheme.darkTextSecondary
                          : AppTheme.textSecondary,
                    ),
                  );
                }

                return Column(
                  children: reasons
                      .map((reason) => _buildFailureReasonItem(
                            context,
                            L10n.get(reason.key, lang),
                            reason.value,
                            (reason.value / total) * 100,
                          ))
                      .toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text(
                '${L10n.get('Error', lang)}: $e',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.textSecondary,
                ),
              ),
            ),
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
