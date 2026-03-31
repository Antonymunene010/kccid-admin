import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../data/providers/providers.dart';
import '../data/models/models.dart';
import '../services/user_service.dart';

class AuditLogsScreen extends ConsumerStatefulWidget {
  const AuditLogsScreen({super.key});

  @override
  ConsumerState<AuditLogsScreen> createState() => _AuditLogsScreenState();
}

class _AuditLogsScreenState extends ConsumerState<AuditLogsScreen> {
  @override
  Widget build(BuildContext context) {
    final logsAsync = ref.watch(auditLogListProvider);
    final params = ref.watch(auditLogParamsProvider);

    return Column(
      children: [
        SearchFilterBar(
          filters: [
            FilterDropdown(
              label: 'Action',
              value: params.action,
              width: 180,
              items: const [
                DropdownMenuItem(value: 'login', child: Text('Login')),
                DropdownMenuItem(value: 'logout', child: Text('Logout')),
                DropdownMenuItem(value: 'register', child: Text('Register')),
                DropdownMenuItem(value: 'password_reset', child: Text('Password Reset')),
                DropdownMenuItem(value: 'consent_grant', child: Text('Consent Grant')),
                DropdownMenuItem(value: 'consent_revoke', child: Text('Consent Revoke')),
                DropdownMenuItem(value: 'session_revoke', child: Text('Session Revoke')),
                DropdownMenuItem(value: 'user_suspend', child: Text('User Suspend')),
                DropdownMenuItem(value: 'client_create', child: Text('Client Create')),
              ],
              onChanged: (value) {
                ref.read(auditLogParamsProvider.notifier).state =
                    params.copyWith(action: value, page: 1);
              },
            ),
            FilterDropdown(
              label: 'Status',
              value: params.success?.toString(),
              items: const [
                DropdownMenuItem(value: 'true', child: Text('Success')),
                DropdownMenuItem(value: 'false', child: Text('Failed')),
              ],
              onChanged: (value) {
                ref.read(auditLogParamsProvider.notifier).state = params.copyWith(
                  success: value == null ? null : value == 'true',
                  page: 1,
                );
              },
            ),
          ],
          onClearFilters: () {
            ref.read(auditLogParamsProvider.notifier).state = AuditLogParams();
          },
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.download, size: 18),
                label: const Text('Export'),
              ),
            ],
          ),
        ),
        Expanded(
          child: logsAsync.when(
            data: (response) => _buildLogsTable(context, response),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => _buildError(context, e),
          ),
        ),
      ],
    );
  }

  Widget _buildLogsTable(
      BuildContext context, PaginatedResponse<AuditLog> response) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFormat = DateFormat('MMM d, yyyy HH:mm:ss');
    final params = ref.watch(auditLogParamsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: DataTableCard(
        title: 'Audit Logs',
        subtitle: '${response.total} total entries',
        onRefresh: () => ref.invalidate(auditLogListProvider),
        currentPage: response.page,
        totalPages: response.lastPage,
        onPageChanged: (page) {
          ref.read(auditLogParamsProvider.notifier).state =
              params.copyWith(page: page);
        },
        columns: const [
          DataColumn(label: Text('Timestamp')),
          DataColumn(label: Text('Action')),
          DataColumn(label: Text('Actor')),
          DataColumn(label: Text('Target')),
          DataColumn(label: Text('IP Address')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Details')),
        ],
        rows: response.data.map((log) {
          return DataRow(
            cells: [
              DataCell(
                Text(
                  dateFormat.format(log.createdAt),
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.textSecondary,
                  ),
                ),
              ),
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getActionIcon(log.action),
                      size: 16,
                      color: _getActionColor(log.action),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      log.actionLabel,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? AppTheme.darkTextPrimary
                            : AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      log.actorDisplay,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? AppTheme.darkTextPrimary
                            : AppTheme.textPrimary,
                      ),
                    ),
                    if (log.actorId != null)
                      Text(
                        log.actorId!.length > 8
                            ? '${log.actorId!.substring(0, 8)}...'
                            : log.actorId!,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? AppTheme.darkTextMuted
                              : AppTheme.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              DataCell(
                log.targetType != null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            log.targetDisplay,
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark
                                  ? AppTheme.darkTextPrimary
                                  : AppTheme.textPrimary,
                            ),
                          ),
                          if (log.targetId != null)
                            Text(
                              log.targetId!.length > 8
                                  ? log.targetId!.substring(0, 8)
                                  : log.targetId!,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? AppTheme.darkTextMuted
                                    : AppTheme.textMuted,
                              ),
                            ),
                        ],
                      )
                    : Text(
                        '-',
                        style: TextStyle(
                          color: isDark
                              ? AppTheme.darkTextMuted
                              : AppTheme.textMuted,
                        ),
                      ),
              ),
              DataCell(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      log.ipAddress ?? 'Unknown',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.textSecondary,
                      ),
                    ),
                    if (log.region != null)
                      Text(
                        log.region!,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? AppTheme.darkTextMuted
                              : AppTheme.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              DataCell(
                log.success
                    ? StatusBadge.success('Success', small: true)
                    : StatusBadge.error('Failed', small: true),
              ),
              DataCell(
                IconButton(
                  onPressed: () => _showLogDetail(context, log),
                  icon: const Icon(Icons.info_outline, size: 18),
                  tooltip: 'View details',
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  IconData _getActionIcon(String action) {
    switch (action) {
      case 'login':
        return Icons.login;
      case 'logout':
        return Icons.logout;
      case 'register':
        return Icons.person_add;
      case 'password_reset':
      case 'password_change':
        return Icons.lock_reset;
      case 'mfa_enable':
      case 'mfa_disable':
        return Icons.security;
      case 'consent_grant':
        return Icons.check_circle;
      case 'consent_revoke':
        return Icons.cancel;
      case 'session_revoke':
        return Icons.devices_other;
      case 'user_suspend':
        return Icons.block;
      case 'user_activate':
        return Icons.check_circle;
      case 'client_create':
      case 'client_update':
      case 'client_delete':
        return Icons.apps;
      default:
        return Icons.history;
    }
  }

  Color _getActionColor(String action) {
    switch (action) {
      case 'login':
      case 'register':
      case 'consent_grant':
      case 'user_activate':
      case 'client_create':
        return AppTheme.success;
      case 'logout':
      case 'session_revoke':
        return AppTheme.info;
      case 'password_reset':
      case 'password_change':
      case 'mfa_enable':
      case 'mfa_disable':
        return AppTheme.warning;
      case 'consent_revoke':
      case 'user_suspend':
      case 'client_delete':
        return AppTheme.error;
      default:
        return AppTheme.textSecondary;
    }
  }

  Widget _buildError(BuildContext context, Object error) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 48, color: AppTheme.error),
          const SizedBox(height: 16),
          Text(
            'Failed to load audit logs',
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
            onPressed: () => ref.invalidate(auditLogListProvider),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _showLogDetail(BuildContext context, AuditLog log) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFormat = DateFormat('MMM d, yyyy HH:mm:ss');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              _getActionIcon(log.action),
              color: _getActionColor(log.action),
            ),
            const SizedBox(width: 12),
            Text(log.actionLabel),
          ],
        ),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('ID', log.id, isDark),
                _buildDetailRow(
                    'Timestamp', dateFormat.format(log.createdAt), isDark),
                _buildDetailRow('Actor', log.actorDisplay, isDark),
                if (log.actorId != null)
                  _buildDetailRow('Actor ID', log.actorId!, isDark),
                if (log.targetType != null)
                  _buildDetailRow('Target Type', log.targetType!, isDark),
                if (log.targetId != null)
                  _buildDetailRow('Target ID', log.targetId!, isDark),
                if (log.clientId != null)
                  _buildDetailRow('Client ID', log.clientId!, isDark),
                _buildDetailRow('IP Address', log.ipAddress ?? 'Unknown', isDark),
                if (log.region != null)
                  _buildDetailRow('Region', log.region!, isDark),
                if (log.userAgent != null)
                  _buildDetailRow('User Agent', log.userAgent!, isDark),
                _buildDetailRow('Status', null, isDark,
                    widget: log.success
                        ? StatusBadge.success('Success')
                        : StatusBadge.error('Failed')),
                if (log.errorMessage != null)
                  _buildDetailRow('Error', log.errorMessage!, isDark),
                if (log.metadata != null && log.metadata!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Metadata',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? AppTheme.darkTextSecondary
                          : AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppTheme.darkCard.withOpacity(0.5)
                          : AppTheme.lightBackground,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      log.metadata.toString(),
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                        color: isDark
                            ? AppTheme.darkTextPrimary
                            : AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String? value, bool isDark,
      {Widget? widget}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color:
                    isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: widget ??
                SelectableText(
                  value ?? '',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color:
                        isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}
