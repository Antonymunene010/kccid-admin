import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../data/providers/providers.dart';
import '../data/models/models.dart';

class SecurityScreen extends ConsumerWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMetricsRow(context, ref),
          const SizedBox(height: 24),
          _buildAlertsSection(context, ref),
          const SizedBox(height: 24),
          _buildSuspiciousIpsSection(context, ref),
        ],
      ),
    );
  }

  Widget _buildMetricsRow(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(securityMetricsProvider);

    return metricsAsync.when(
      data: (metrics) => KpiCardGrid(
        children: [
          KpiCard(
            title: 'Failed Logins (24h)',
            value: (metrics['failed_logins_24h'] ?? 0).toString(),
            icon: Icons.error_outline,
            iconColor: AppTheme.error,
            trend: metrics['failed_logins_trend'] as double?,
          ),
          KpiCard(
            title: 'Blocked IPs',
            value: (metrics['blocked_ips'] ?? 0).toString(),
            icon: Icons.block,
            iconColor: AppTheme.warning,
          ),
          KpiCard(
            title: 'Active Alerts',
            value: (metrics['active_alerts'] ?? 0).toString(),
            icon: Icons.warning,
            iconColor: AppTheme.warning,
          ),
          KpiCard(
            title: 'Locked Accounts',
            value: (metrics['locked_accounts'] ?? 0).toString(),
            icon: Icons.lock,
            iconColor: AppTheme.error,
          ),
        ],
      ),
      loading: () => KpiCardGrid(
        children: List.generate(
          4,
          (index) => const Card(
            child: SizedBox(
              height: 140,
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
        ),
      ),
      error: (e, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Error loading metrics: $e'),
        ),
      ),
    );
  }

  Widget _buildAlertsSection(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final alertsAsync = ref.watch(securityAlertListProvider);
    final params = ref.watch(securityAlertParamsProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Security Alerts',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color:
                        isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                  ),
                ),
                Row(
                  children: [
                    SegmentedButton<bool?>(
                      segments: const [
                        ButtonSegment(value: null, label: Text('All')),
                        ButtonSegment(value: false, label: Text('Active')),
                        ButtonSegment(value: true, label: Text('Resolved')),
                      ],
                      selected: {params.resolved},
                      onSelectionChanged: (value) {
                        ref.read(securityAlertParamsProvider.notifier).state =
                            params.copyWith(resolved: value.first, page: 1);
                      },
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () =>
                          ref.invalidate(securityAlertListProvider),
                      icon: const Icon(Icons.refresh, size: 20),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            alertsAsync.when(
              data: (response) => response.data.isEmpty
                  ? _buildEmptyAlerts(isDark)
                  : Column(
                      children: response.data
                          .map((alert) => _buildAlertItem(context, alert, ref))
                          .toList(),
                    ),
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text('Error: $e'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyAlerts(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 48,
              color: AppTheme.success,
            ),
            const SizedBox(height: 16),
            Text(
              'No security alerts',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'All systems are operating normally',
              style: TextStyle(
                color:
                    isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertItem(
      BuildContext context, SecurityAlert alert, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFormat = DateFormat('MMM d, HH:mm');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.darkCard.withValues(alpha: 0.5)
            : AppTheme.lightBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _getSeverityColor(alert.severity).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getSeverityColor(alert.severity).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getAlertIcon(alert.type),
              size: 20,
              color: _getSeverityColor(alert.severity),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        alert.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppTheme.darkTextPrimary
                              : AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    SeverityBadge(severity: alert.severity.name),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  alert.description,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (alert.userEmail != null) ...[
                      Icon(
                        Icons.person,
                        size: 14,
                        color: isDark
                            ? AppTheme.darkTextMuted
                            : AppTheme.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        alert.userEmail!,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppTheme.darkTextMuted
                              : AppTheme.textMuted,
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                    if (alert.ipAddress != null) ...[
                      Icon(
                        Icons.language,
                        size: 14,
                        color: isDark
                            ? AppTheme.darkTextMuted
                            : AppTheme.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        alert.ipAddress!,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppTheme.darkTextMuted
                              : AppTheme.textMuted,
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color:
                          isDark ? AppTheme.darkTextMuted : AppTheme.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      dateFormat.format(alert.createdAt),
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppTheme.darkTextMuted
                            : AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          if (!alert.resolved)
            OutlinedButton(
              onPressed: () => _resolveAlert(context, alert, ref),
              child: const Text('Resolve'),
            )
          else
            StatusBadge.success('Resolved', small: true),
        ],
      ),
    );
  }

  Color _getSeverityColor(AlertSeverity severity) {
    switch (severity) {
      case AlertSeverity.critical:
        return AppTheme.error;
      case AlertSeverity.high:
        return AppTheme.error;
      case AlertSeverity.medium:
        return AppTheme.warning;
      case AlertSeverity.low:
        return AppTheme.info;
    }
  }

  IconData _getAlertIcon(String type) {
    switch (type) {
      case 'brute_force':
        return Icons.gpp_bad;
      case 'suspicious_ip':
        return Icons.public_off;
      case 'unusual_location':
        return Icons.location_off;
      case 'multiple_failures':
        return Icons.error;
      case 'account_lockout':
        return Icons.lock;
      case 'new_device':
        return Icons.devices_other;
      case 'api_abuse':
        return Icons.api;
      default:
        return Icons.warning;
    }
  }

  void _resolveAlert(
      BuildContext context, SecurityAlert alert, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Resolve Alert'),
        content: Text('Are you sure you want to resolve "${alert.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Resolve'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.invalidate(securityAlertListProvider);
    }
  }

  Widget _buildSuspiciousIpsSection(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ipsAsync = ref.watch(suspiciousIpsProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Suspicious IP Addresses',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color:
                        isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                  ),
                ),
                IconButton(
                  onPressed: () => ref.invalidate(suspiciousIpsProvider),
                  icon: const Icon(Icons.refresh, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ipsAsync.when(
              data: (ips) => ips.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          'No suspicious IPs detected',
                          style: TextStyle(
                            color: isDark
                                ? AppTheme.darkTextSecondary
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    )
                  : Column(
                      children:
                          ips.map((ip) => _buildIpItem(context, ip)).toList(),
                    ),
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text('Error: $e'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIpItem(BuildContext context, Map<String, dynamic> ip) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.darkCard.withValues(alpha: 0.5)
            : AppTheme.lightBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.border,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.public,
            size: 20,
            color: AppTheme.warning,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ip['ip'] as String? ?? 'Unknown',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontFamily: 'monospace',
                    color:
                        isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                  ),
                ),
                Text(
                  '${ip['failed_attempts'] ?? 0} failed attempts • ${ip['region'] ?? 'Unknown region'}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.error,
              side: BorderSide(color: AppTheme.error.withValues(alpha: 0.3)),
            ),
            child: const Text('Block'),
          ),
        ],
      ),
    );
  }
}
