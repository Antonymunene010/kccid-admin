import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../data/providers/providers.dart';
import '../data/models/models.dart';
import '../services/api_client.dart';
import '../widgets/widgets.dart';
import '../config/l10n.dart';
import '../screens/settings_screen.dart';

class SecurityScreen extends ConsumerWidget {
  const SecurityScreen({super.key});

  void _showSnackBar(
    BuildContext context,
    String message,
    Color color, {
    SnackBarAction? action,
    Duration duration = const Duration(seconds: 4),
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          action: action,
          duration: duration,
        ),
      );
  }

  String _formatErrorMessage(Object error, String lang) {
    final message = error is ApiException ? error.message : error.toString();
    return '${L10n.get('Error', lang)}: $message';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsState = ref.watch(settingsProvider);
    final lang = settingsState.settings['default_language'] as String? ?? 'en';

    return SingleChildScrollView(
      padding: context.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMetricsRow(context, ref, lang),
          const SizedBox(height: 24),
          _buildAlertsSection(context, ref, lang),
          const SizedBox(height: 24),
          _buildSuspiciousIpsSection(context, ref, lang),
          const SizedBox(height: 24),
          _buildBlockedIpsSection(context, ref, lang),
        ],
      ),
    );
  }

  Widget _buildMetricsRow(BuildContext context, WidgetRef ref, String lang) {
    final metricsAsync = ref.watch(securityMetricsProvider);

    return metricsAsync.when(
      data: (metrics) => KpiCardGrid(
        children: [
          KpiCard(
            title: L10n.get('Failed Logins (24h)', lang),
            value: (metrics['failed_logins_24h'] ?? 0).toString(),
            icon: Icons.error_outline,
            iconColor: AppTheme.error,
            trend: metrics['failed_logins_trend'] as double?,
          ),
          KpiCard(
            title: L10n.get('Blocked IPs', lang),
            value: (metrics['blocked_ips'] ?? 0).toString(),
            icon: Icons.block,
            iconColor: AppTheme.warning,
          ),
          KpiCard(
            title: L10n.get('Active Alerts', lang),
            value: (metrics['active_alerts'] ?? 0).toString(),
            icon: Icons.warning,
            iconColor: AppTheme.warning,
          ),
          KpiCard(
            title: L10n.get('Locked Accounts', lang),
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
          child: Text('${L10n.get('Error', lang)}: $e'),
        ),
      ),
    );
  }

  Widget _buildAlertsSection(BuildContext context, WidgetRef ref, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final alertsAsync = ref.watch(securityAlertListProvider);
    final params = ref.watch(securityAlertParamsProvider);

    final filter = SegmentedButton<bool?>(
      segments: [
        ButtonSegment(value: null, label: Text(L10n.get('All', lang))),
        ButtonSegment(value: false, label: Text(L10n.get('Active', lang))),
        ButtonSegment(value: true, label: Text(L10n.get('Resolved', lang))),
      ],
      selected: {params.resolved},
      onSelectionChanged: (value) {
        ref.read(securityAlertParamsProvider.notifier).state =
            params.copyWith(resolved: value.first, page: 1);
      },
    );

    final currentUser = ref.watch(currentUserProvider);
    final canResolveAlerts = currentUser?.canResolveAlerts ?? false;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(context.isMobile ? 14 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ResponsiveSectionHeader(
              title: L10n.get('Security Alerts', lang),
              actions: [
                filter,
                IconButton(
                  onPressed: () => ref.invalidate(securityAlertListProvider),
                  icon: const Icon(Icons.refresh, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 16),
            alertsAsync.when(
              data: (response) => response.data.isEmpty
                  ? _buildEmptyAlerts(isDark, lang)
                  : Column(
                      children: response.data
                          .map((alert) => _buildAlertItem(context, alert, ref, lang, canResolveAlerts))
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
                  child: Text('${L10n.get('Error', lang)}: $e'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyAlerts(bool isDark, String lang) {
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
              L10n.get('No security alerts', lang),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              L10n.get('All systems are operating normally', lang),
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
      BuildContext context, SecurityAlert alert, WidgetRef ref, String lang, bool canResolveAlerts) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color:
                      _getSeverityColor(alert.severity).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getAlertIcon(alert.type),
                  size: 20,
                  color: _getSeverityColor(alert.severity),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppTheme.darkTextPrimary
                            : AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        SeverityBadge(
                          severity: alert.severity.name,
                          lang: lang,
                        ),
                        if (alert.resolved)
                          StatusBadge.success(
                            L10n.get('Resolved', lang),
                            small: true,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            alert.description,
            style: TextStyle(
              fontSize: 13,
              color: isDark
                  ? AppTheme.darkTextSecondary
                  : AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          MetaWrap(
            children: [
              if (alert.userEmail != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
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
                  ],
                ),
              if (alert.ipAddress != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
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
                  ],
                ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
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
          if (!alert.resolved && canResolveAlerts) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton(
                onPressed: () => _resolveAlert(context, alert, ref, lang),
                child: Text(L10n.get('Resolve', lang)),
              ),
            ),
          ],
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
      BuildContext context, SecurityAlert alert, WidgetRef ref, String lang) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(L10n.get('Resolve Alert', lang)),
        content: Text('${L10n.get('Are you sure you want to resolve', lang)} "${alert.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(L10n.get('Cancel', lang)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(L10n.get('Resolve', lang)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(securityServiceProvider).resolveAlert(alert.id);
        ref.invalidate(securityAlertListProvider);
        ref.invalidate(securityMetricsProvider);
        if (context.mounted) {
          _showSnackBar(
            context,
            L10n.get('Resolved', lang),
            AppTheme.success,
          );
        }
      } catch (e) {
        if (context.mounted) {
          _showSnackBar(context, _formatErrorMessage(e, lang), AppTheme.error);
        }
      }
    }
  }

  void _refreshSecurityData(WidgetRef ref) {
    ref.invalidate(suspiciousIpsProvider);
    ref.invalidate(blockedIpsProvider);
    ref.invalidate(securityMetricsProvider);
  }

  void _unblockIp(
    BuildContext context,
    String ip,
    WidgetRef ref,
    String lang, {
    bool confirm = true,
  }) async {
    var shouldProceed = true;
    if (confirm) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(L10n.get('Unblock IP', lang)),
          content: Text('${L10n.get('Are you sure you want to unblock IP', lang)} $ip?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(L10n.get('Cancel', lang)),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(backgroundColor: AppTheme.success),
              child: Text(L10n.get('Unblock', lang)),
            ),
          ],
        ),
      );
      shouldProceed = confirmed == true;
    }

    if (!shouldProceed) {
      return;
    }

    try {
      await ref.read(securityServiceProvider).unblockIp(ip);
      _refreshSecurityData(ref);
      if (context.mounted) {
        _showSnackBar(
          context,
          L10n.get('IP unblocked successfully.', lang),
          AppTheme.success,
        );
      }
    } catch (e) {
      if (context.mounted) {
        _showSnackBar(context, _formatErrorMessage(e, lang), AppTheme.error);
      }
    }
  }

  void _blockIp(
      BuildContext context, String? ip, WidgetRef ref, String lang) async {
    if (ip == null || ip.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(L10n.get('Block IP', lang)),
        content: Text('${L10n.get('Are you sure you want to block IP', lang)} $ip?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(L10n.get('Cancel', lang)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              foregroundColor: Colors.white,
            ),
            child: Text(L10n.get('Block', lang)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(securityServiceProvider).blockIp(ip);
        _refreshSecurityData(ref);
        if (context.mounted) {
          _showSnackBar(
            context,
            '${L10n.get('IP blocked successfully.', lang)} ${L10n.get('This can be undone from the blocked IP list.', lang)}',
            AppTheme.success,
            action: SnackBarAction(
              label: L10n.get('Undo block', lang),
              onPressed: () => _unblockIp(context, ip, ref, lang, confirm: false),
            ),
            duration: const Duration(seconds: 8),
          );
        }
      } catch (e) {
        if (context.mounted) {
          _showSnackBar(context, _formatErrorMessage(e, lang), AppTheme.error);
        }
      }
    }
  }

  Widget _buildSuspiciousIpsSection(BuildContext context, WidgetRef ref, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ipsAsync = ref.watch(suspiciousIpsProvider);
    final currentUser = ref.watch(currentUserProvider);
    final canBlockIp = currentUser?.canBlockIp ?? false;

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
                  L10n.get('Suspicious IP Addresses', lang),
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
                          L10n.get('No suspicious IPs detected', lang),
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
                          ips.map((ip) => _buildIpItem(context, ip, ref, lang, canBlockIp)).toList(),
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
                  child: Text('${L10n.get('Error', lang)}: $e'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlockedIpsSection(BuildContext context, WidgetRef ref, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final blockedAsync = ref.watch(blockedIpsProvider);
    final currentUser = ref.watch(currentUserProvider);
    final canBlockIp = currentUser?.canBlockIp ?? false;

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
                  L10n.get('Blocked IP Addresses', lang),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color:
                        isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                  ),
                ),
                IconButton(
                  onPressed: () => ref.invalidate(blockedIpsProvider),
                  icon: const Icon(Icons.refresh, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 16),
            blockedAsync.when(
              data: (ips) => ips.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          L10n.get('No blocked IPs', lang),
                          style: TextStyle(
                            color: isDark
                                ? AppTheme.darkTextSecondary
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    )
                  : Column(
                      children: ips.map((ip) {
                        final ipValue = ip['ip'] as String? ?? 'Unknown';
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
                              Icon(Icons.block, size: 20, color: AppTheme.error),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      ipValue,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontFamily: 'monospace',
                                        color: isDark
                                            ? AppTheme.darkTextPrimary
                                            : AppTheme.textPrimary,
                                      ),
                                    ),
                                    if (ip['reason'] != null)
                                      Text(
                                        ip['reason'].toString(),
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
                              if (canBlockIp)
                                OutlinedButton(
                                  onPressed: () => _unblockIp(context, ipValue, ref, lang),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppTheme.success,
                                    side: BorderSide(color: AppTheme.success.withValues(alpha: 0.3)),
                                  ),
                                  child: Text(L10n.get('Unblock', lang)),
                                ),
                            ],
                          ),
                        );
                      }).toList(),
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
                  child: Text(_formatErrorMessage(e, lang)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIpItem(BuildContext context, Map<String, dynamic> ip, WidgetRef ref, String lang, bool canBlockIp) {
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
                  '${ip['attempts'] ?? 0} ${L10n.get('failed attempts', lang)} • ${ip['region'] ?? L10n.get('Unknown region', lang)}',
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
          if (canBlockIp)
            OutlinedButton(
              onPressed: () => _blockIp(context, ip['ip'] as String?, ref, lang),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.error,
                side: BorderSide(color: AppTheme.error.withValues(alpha: 0.3)),
              ),
              child: Text(L10n.get('Block', lang)),
            ),
        ],
      ),
    );
  }
}
