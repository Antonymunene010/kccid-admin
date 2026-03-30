import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../data/models/models.dart';

class SessionsScreen extends ConsumerWidget {
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMetricsRow(context),
          const SizedBox(height: 24),
          _buildSessionsTable(context),
        ],
      ),
    );
  }

  Widget _buildMetricsRow(BuildContext context) {
    return KpiCardGrid(
      children: [
        KpiCard(
          title: 'Active Sessions',
          value: '12,458',
          icon: Icons.devices,
          iconColor: AppTheme.success,
          trend: 5.2,
        ),
        KpiCard(
          title: 'Unique Devices',
          value: '8,234',
          icon: Icons.phone_android,
          iconColor: AppTheme.primaryBlue,
        ),
        KpiCard(
          title: 'Avg Session Duration',
          value: '24m',
          icon: Icons.timer,
          iconColor: AppTheme.info,
        ),
        KpiCard(
          title: 'Sessions Revoked Today',
          value: '156',
          icon: Icons.logout,
          iconColor: AppTheme.warning,
        ),
      ],
    );
  }

  Widget _buildSessionsTable(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFormat = DateFormat('MMM d, HH:mm');

    final mockSessions = [
      UserSession(
        id: '1',
        userId: 'user-1',
        userEmail: 'john@example.com',
        clientName: 'BigK Wallet',
        ipAddress: '192.168.1.100',
        browser: 'Chrome',
        os: 'Windows 11',
        device: 'Desktop',
        region: 'United States',
        isActive: true,
        lastActivityAt: DateTime.now().subtract(const Duration(minutes: 5)),
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      UserSession(
        id: '2',
        userId: 'user-2',
        userEmail: 'jane@example.com',
        clientName: 'PlenorHub',
        ipAddress: '10.0.0.50',
        browser: 'Safari',
        os: 'macOS',
        device: 'Desktop',
        region: 'Canada',
        isActive: true,
        lastActivityAt: DateTime.now().subtract(const Duration(minutes: 15)),
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      UserSession(
        id: '3',
        userId: 'user-3',
        userEmail: 'bob@example.com',
        clientName: 'BigK Admin',
        ipAddress: '172.16.0.25',
        browser: 'Firefox',
        os: 'Ubuntu',
        device: 'Desktop',
        region: 'Germany',
        isActive: true,
        lastActivityAt: DateTime.now().subtract(const Duration(hours: 1)),
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      UserSession(
        id: '4',
        userId: 'user-4',
        userEmail: 'alice@example.com',
        clientName: 'BigK Wallet',
        ipAddress: '192.168.2.50',
        browser: 'Chrome',
        os: 'Android 14',
        device: 'Mobile',
        region: 'Japan',
        isActive: false,
        lastActivityAt: DateTime.now().subtract(const Duration(days: 2)),
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
        expiresAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];

    return DataTableCard(
      title: 'Active Sessions',
      subtitle: '${mockSessions.length} sessions',
      onRefresh: () {},
      columns: const [
        DataColumn(label: Text('User')),
        DataColumn(label: Text('Client App')),
        DataColumn(label: Text('Device')),
        DataColumn(label: Text('Location')),
        DataColumn(label: Text('Last Activity')),
        DataColumn(label: Text('Status')),
        DataColumn(label: Text('Actions')),
      ],
      rows: mockSessions.map((session) {
        return DataRow(
          cells: [
            DataCell(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    session.userEmail ?? 'Unknown',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? AppTheme.darkTextPrimary
                          : AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    session.userId.length > 8 ? session.userId.substring(0, 8) : session.userId,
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
              StatusBadge.info(session.clientName ?? 'Unknown', small: true),
            ),
            DataCell(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    session.deviceDisplay,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? AppTheme.darkTextPrimary
                          : AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    session.ipAddress ?? 'Unknown IP',
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'monospace',
                      color: isDark
                          ? AppTheme.darkTextMuted
                          : AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            DataCell(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_on,
                    size: 14,
                    color: isDark
                        ? AppTheme.darkTextMuted
                        : AppTheme.textMuted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    session.region ?? 'Unknown',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? AppTheme.darkTextSecondary
                          : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            DataCell(
              Text(
                session.lastActivityAt != null
                    ? dateFormat.format(session.lastActivityAt!)
                    : 'Unknown',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.textSecondary,
                ),
              ),
            ),
            DataCell(
              session.isActive
                  ? StatusBadge.success('Active', small: true)
                  : StatusBadge.error('Expired', small: true),
            ),
            DataCell(
              session.isActive
                  ? OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.error,
                        side: BorderSide(color: AppTheme.error.withOpacity(0.3)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                      ),
                      child: const Text('Revoke'),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        );
      }).toList(),
    );
  }
}
