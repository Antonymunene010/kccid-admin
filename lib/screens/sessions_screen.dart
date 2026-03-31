import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../data/models/models.dart';
import '../services/api_client.dart';

final sessionsPageProvider = StateProvider<int>((ref) => 1);

final sessionsProvider = FutureProvider<SessionsData>((ref) async {
  final page = ref.watch(sessionsPageProvider);
  final apiClient = ApiClient();
  const endpoints = [
    '/kccid/v1/admin/sessions',
    '/kcc-id/v1/admin/sessions',
  ];

  ApiException? lastException;

  for (final endpoint in endpoints) {
    try {
      final response = await apiClient.get('$endpoint?page=$page&per_page=25');
      return SessionsData.fromJson(response);
    } on ApiException catch (e) {
      lastException = e;
      if (e.statusCode != 404) {
        rethrow;
      }
    }
  }

  return SessionsData.unavailable(
    lastException?.statusCode == 404
        ? 'Session monitoring is not available on the current backend deployment yet.'
        : 'Session data is not available right now. Please try again later.',
  );
});

class SessionsData {
  final int activeSessions;
  final int uniqueDevices;
  final int avgSessionDuration;
  final int sessionsRevokedToday;
  final List<UserSession> sessions;
  final String? notice;
  final int total;
  final int page;
  final int perPage;
  final int totalPages;

  SessionsData({
    required this.activeSessions,
    required this.uniqueDevices,
    required this.avgSessionDuration,
    required this.sessionsRevokedToday,
    required this.sessions,
    this.notice,
    required this.total,
    required this.page,
    required this.perPage,
    required this.totalPages,
  });

  factory SessionsData.fromJson(Map<String, dynamic> json) {
    final sessionsList = (json['sessions'] as List<dynamic>?)
            ?.map((e) => UserSession.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    return SessionsData(
      activeSessions: json['active_sessions'] as int? ?? 0,
      uniqueDevices: json['unique_devices'] as int? ?? 0,
      avgSessionDuration: json['avg_session_duration'] as int? ?? 0,
      sessionsRevokedToday: json['sessions_revoked_today'] as int? ?? 0,
      sessions: sessionsList,
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      perPage: json['per_page'] as int? ?? 25,
      totalPages: json['total_pages'] as int? ?? 1,
    );
  }

  factory SessionsData.unavailable(String notice) {
    return SessionsData(
      activeSessions: 0,
      uniqueDevices: 0,
      avgSessionDuration: 0,
      sessionsRevokedToday: 0,
      sessions: const [],
      notice: notice,
      total: 0,
      page: 1,
      perPage: 25,
      totalPages: 1,
    );
  }
}

class SessionsScreen extends ConsumerStatefulWidget {
  const SessionsScreen({super.key});

  @override
  ConsumerState<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends ConsumerState<SessionsScreen> {
  bool _isRevoking = false;
  String? _revokingSessionId;

  Future<void> _revokeSession(String sessionId) async {
    setState(() {
      _isRevoking = true;
      _revokingSessionId = sessionId;
    });

    try {
      final apiClient = ApiClient();
      await apiClient.post('/kccid/v1/admin/sessions/$sessionId/revoke');
      ref.invalidate(sessionsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Session revoked successfully'),
            backgroundColor: AppTheme.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to revoke session: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRevoking = false;
          _revokingSessionId = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessionsAsync = ref.watch(sessionsProvider);

    return sessionsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Error: $error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.invalidate(sessionsProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
      data: (data) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (data.notice != null) ...[
              _buildNoticeCard(context, data.notice!),
              const SizedBox(height: 24),
            ],
            _buildMetricsRow(context, data),
            const SizedBox(height: 24),
            _buildSessionsTable(context, data),
          ],
        ),
      ),
    );
  }

  Widget _buildNoticeCard(BuildContext context, String notice) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline,
              color: AppTheme.warning,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                notice,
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

  Widget _buildMetricsRow(BuildContext context, SessionsData data) {
    return KpiCardGrid(
      children: [
        KpiCard(
          title: 'Active Sessions',
          value: _formatNumber(data.activeSessions),
          icon: Icons.devices,
          iconColor: AppTheme.success,
        ),
        KpiCard(
          title: 'Unique Devices',
          value: _formatNumber(data.uniqueDevices),
          icon: Icons.phone_android,
          iconColor: AppTheme.primaryBlue,
        ),
        KpiCard(
          title: 'Avg Session Duration',
          value: '${data.avgSessionDuration}m',
          icon: Icons.timer,
          iconColor: AppTheme.info,
        ),
        KpiCard(
          title: 'Sessions Revoked Today',
          value: _formatNumber(data.sessionsRevokedToday),
          icon: Icons.logout,
          iconColor: AppTheme.warning,
        ),
      ],
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}k';
    }
    return number.toString();
  }

  Widget _buildSessionsTable(BuildContext context, SessionsData data) {
    final sessions = data.sessions;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFormat = DateFormat('MMM d, HH:mm');

    if (sessions.isEmpty) {
      return DataTableCard(
        title: 'Active Sessions',
        subtitle: 'No active sessions',
        onRefresh: () => ref.invalidate(sessionsProvider),
        columns: const [
          DataColumn(label: Text('User')),
          DataColumn(label: Text('Client App')),
          DataColumn(label: Text('Device')),
          DataColumn(label: Text('Location')),
          DataColumn(label: Text('Last Activity')),
          DataColumn(label: Text('Status')),
        ],
        rows: const [],
      );
    }

    return DataTableCard(
      title: 'Active Sessions',
      subtitle: '${data.total} total sessions',
      onRefresh: () => ref.invalidate(sessionsProvider),
      currentPage: data.page,
      totalPages: data.totalPages,
      onPageChanged: (newPage) {
        ref.read(sessionsPageProvider.notifier).state = newPage;
      },
      columns: const [
        DataColumn(label: Text('User')),
        DataColumn(label: Text('Client App')),
        DataColumn(label: Text('Device')),
        DataColumn(label: Text('Location')),
        DataColumn(label: Text('Last Activity')),
        DataColumn(label: Text('Status')),
        DataColumn(label: Text('Actions')),
      ],
      rows: sessions.map((session) {
        final isRevokingThis = _isRevoking && _revokingSessionId == session.id;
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
                    _getLocationDisplay(session),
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
                      onPressed: isRevokingThis ? null : () => _revokeSession(session.id),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.error,
                        side: BorderSide(color: AppTheme.error.withValues(alpha: 0.3)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                      ),
                      child: isRevokingThis
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Revoke'),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        );
      }).toList(),
    );
  }

  String _getLocationDisplay(UserSession session) {
    if (session.region != null && session.region!.isNotEmpty && session.region != 'Unknown') {
      return session.region!;
    }
    if (session.ipAddress != null && session.ipAddress!.isNotEmpty) {
      return 'IP: ${session.ipAddress}';
    }
    return 'Unknown';
  }
}
