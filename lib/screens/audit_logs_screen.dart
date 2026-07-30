import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../data/providers/providers.dart';
import '../data/models/models.dart';
import '../services/user_service.dart';
import '../services/audit_service.dart';
import '../config/l10n.dart';
import '../screens/settings_screen.dart';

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
    final settingsState = ref.watch(settingsProvider);
    final lang = settingsState.settings['default_language'] as String? ?? 'en';

    return Column(
      children: [
        SearchFilterBar(
          searchHint: L10n.get('Search logs...', lang),
          searchLabel: L10n.get('Search', lang),
          clearLabel: L10n.get('Clear', lang),
          filters: [
            FilterDropdown(
              label: L10n.get('Action', lang),
              value: params.action,
              width: 180,
              items: [
                DropdownMenuItem(value: 'login', child: Text(L10n.get('Login', lang))),
                DropdownMenuItem(value: 'login_failed', child: Text(L10n.get('Login Failed', lang))),
                DropdownMenuItem(value: 'token', child: Text(L10n.get('Token Exchange', lang))),
                DropdownMenuItem(value: 'authorize', child: Text(L10n.get('Authorize', lang))),
                DropdownMenuItem(value: 'logout', child: Text(L10n.get('Logout', lang))),
              ],
              onChanged: (value) {
                ref.read(auditLogParamsProvider.notifier).state =
                    params.copyWith(action: value, page: 1);
              },
            ),
            FilterDropdown(
              label: L10n.get('Status', lang),
              value: params.success?.toString(),
              items: [
                DropdownMenuItem(value: 'true', child: Text(L10n.get('Success', lang))),
                DropdownMenuItem(value: 'false', child: Text(L10n.get('Failed', lang))),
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
                onPressed: () async {
                  final url = await AuditService().getExportUrl(action: params.action);
                  final uri = Uri.parse(url);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                icon: const Icon(Icons.download, size: 18),
                label: Text(L10n.get('Export', lang)),
              ),
            ],
          ),
        ),
        Expanded(
          child: logsAsync.when(
            data: (response) => _buildLogsTable(context, response, lang),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => _buildError(context, e, lang),
          ),
        ),
      ],
    );
  }

  Widget _buildLogsTable(
      BuildContext context, PaginatedResponse<AuditLog> response, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    ref.watch(timezoneProvider);
    final tzNotifier = ref.read(timezoneProvider.notifier);
    final params = ref.watch(auditLogParamsProvider);

    return SingleChildScrollView(
      padding: context.pagePadding,
      child: DataTableCard(
        title: L10n.get('Audit Logs', lang),
        subtitle: '${response.total} ${L10n.get('total entries', lang)}',
        onRefresh: () => ref.invalidate(auditLogListProvider),
        currentPage: response.page,
        totalPages: response.lastPage,
        onPageChanged: (page) {
          ref.read(auditLogParamsProvider.notifier).state =
              params.copyWith(page: page);
        },
        mobileRows: response.data
            .map(
              (log) => MobileTableRow(
                title: log.actionLabel,
                subtitle: tzNotifier.format(log.createdAt, pattern: 'MMM d, yyyy HH:mm:ss'),
                leading: Icon(
                  _getActionIcon(log.action),
                  size: 20,
                  color: _getActionColor(log.action),
                ),
                badges: [
                  log.success
                      ? StatusBadge.success(
                          L10n.get('Success', lang),
                          small: true,
                        )
                      : StatusBadge.error(
                          L10n.get('Failed', lang),
                          small: true,
                        ),
                ],
                fields: [
                  MapEntry(L10n.get('Actor', lang), log.actorDisplay),
                  MapEntry(
                    L10n.get('Target', lang),
                    log.targetType != null ? log.targetDisplay : '-',
                  ),
                  MapEntry(
                    L10n.get('IP Address', lang),
                    log.ipAddress ?? 'Unknown',
                  ),
                ],
                trailing: IconButton(
                  onPressed: () => _showLogDetail(context, log, lang),
                  icon: const Icon(Icons.info_outline, size: 18),
                  tooltip: 'View details',
                ),
                onTap: () => _showLogDetail(context, log, lang),
              ),
            )
            .toList(),
        columns: [
          DataColumn(label: Text(L10n.get('Timestamp', lang))),
          DataColumn(label: Text(L10n.get('Action', lang))),
          DataColumn(label: Text(L10n.get('Actor', lang))),
          DataColumn(label: Text(L10n.get('Target', lang))),
          DataColumn(label: Text(L10n.get('IP Address', lang))),
          DataColumn(label: Text(L10n.get('Status', lang))),
          DataColumn(label: Text(L10n.get('Details', lang))),
        ],
        rows: response.data.map((log) {
          return DataRow(
            cells: [
              DataCell(
                Text(
                  tzNotifier.format(log.createdAt, pattern: 'MMM d, yyyy HH:mm:ss'),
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
                    ? Text(
                        log.targetDisplay,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? AppTheme.darkTextPrimary
                              : AppTheme.textPrimary,
                        ),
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
                    ? StatusBadge.success(
                        L10n.get('Success', lang),
                        small: true,
                      )
                    : StatusBadge.error(L10n.get('Failed', lang), small: true),
              ),
              DataCell(
                IconButton(
                  onPressed: () => _showLogDetail(context, log, lang),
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
      case 'token':
      case 'authorize':
        return Icons.login;
      case 'login_failed':
        return Icons.error_outline;
      case 'logout':
        return Icons.logout;
      default:
        return Icons.history;
    }
  }

  Color _getActionColor(String action) {
    switch (action) {
      case 'login':
      case 'token':
      case 'authorize':
        return AppTheme.success;
      case 'logout':
        return AppTheme.info;
      case 'login_failed':
        return AppTheme.error;
      default:
        return AppTheme.textSecondary;
    }
  }

  Widget _buildError(BuildContext context, Object error, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 48, color: AppTheme.error),
          const SizedBox(height: 16),
          Text(
            L10n.get('Failed to load audit logs', lang),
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
            label: Text(L10n.get('Retry', lang)),
          ),
        ],
      ),
    );
  }

  void _showLogDetail(BuildContext context, AuditLog log, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tzNotifier = ref.read(timezoneProvider.notifier);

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
                _buildDetailRow(L10n.get('ID', lang), log.id, isDark),
                _buildDetailRow(
                    L10n.get('Timestamp', lang), tzNotifier.format(log.createdAt, pattern: 'MMM d, yyyy HH:mm:ss'), isDark),
                _buildDetailRow(L10n.get('Actor', lang), log.actorDisplay, isDark),
                if (log.actorId != null)
                  _buildDetailRow(L10n.get('Actor ID', lang), log.actorId!, isDark),
                if (log.targetType != null)
                  _buildDetailRow(L10n.get('Target Type', lang), log.targetType!, isDark),
                if (log.targetId != null)
                  _buildDetailRow(L10n.get('Target ID', lang), log.targetId!, isDark),
                if (log.clientId != null)
                  _buildDetailRow(L10n.get('Client ID', lang), log.clientId!, isDark),
                _buildDetailRow(L10n.get('IP Address', lang), log.ipAddress ?? L10n.get('Unknown', lang), isDark),
                if (log.region != null)
                  _buildDetailRow(L10n.get('Region', lang), log.region!, isDark),
                if (log.userAgent != null)
                  _buildDetailRow(L10n.get('User Agent', lang), log.userAgent!, isDark),
                _buildDetailRow(L10n.get('Status', lang), null, isDark,
                    widget: log.success
                        ? StatusBadge.success(L10n.get('Success', lang))
                        : StatusBadge.error(L10n.get('Failed', lang))),
                if (log.errorMessage != null)
                  _buildDetailRow(L10n.get('Error', lang), log.errorMessage!, isDark),
                if (log.metadata != null && log.metadata!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    L10n.get('Metadata', lang),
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
                          ? AppTheme.darkCard.withValues(alpha: 0.5)
                          : AppTheme.lightBackground,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: log.metadata!.entries
                          .map((entry) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: RichText(
                                  text: TextSpan(
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark
                                          ? AppTheme.darkTextPrimary
                                          : AppTheme.textPrimary,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: '${entry.key}: ',
                                        style: const TextStyle(fontWeight: FontWeight.w600),
                                      ),
                                      TextSpan(
                                        text: _formatMetadataValue(entry.value),
                                      ),
                                    ],
                                  ),
                                ),
                              ))
                          .toList(),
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
            child: Text(L10n.get('Close', lang)),
          ),
        ],
      ),
    );
  }

  String _formatMetadataValue(dynamic value) {
    if (value == null) {
      return '-';
    }

    if (value is Map) {
      return value.entries
          .map((entry) => '${entry.key}: ${_formatMetadataValue(entry.value)}')
          .join(', ');
    }

    if (value is Iterable) {
      return value.map(_formatMetadataValue).join(', ');
    }

    return value.toString();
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
