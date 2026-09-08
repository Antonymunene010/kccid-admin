import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../data/providers/providers.dart';
import '../data/models/models.dart';
import '../services/api_client.dart';
import '../config/l10n.dart';
import '../screens/settings_screen.dart';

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

  String _formatErrorMessage(Object error, String lang) {
    final message = error is ApiException ? error.message : error.toString();
    return '${L10n.get('Failed to revoke session', lang)}: $message';
  }

  Future<bool> _confirmRevoke(String lang) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(L10n.get('Revoke Session', lang)),
        content: Text(
          '${L10n.get('Are you sure you want to revoke this session?', lang)}\n\n${L10n.get('This cannot be undone. The user can sign in again to create a new session.', lang)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(L10n.get('Cancel', lang)),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.error),
            child: Text(L10n.get('Revoke Session', lang)),
          ),
        ],
      ),
    );

    return confirmed ?? false;
  }

  Future<void> _revokeSession(String sessionId) async {
    final settingsState = ref.read(settingsProvider);
    final lang = settingsState.settings['default_language'] as String? ?? 'en';
    final confirmed = await _confirmRevoke(lang);
    if (!confirmed || !mounted) {
      return;
    }

    setState(() {
      _isRevoking = true;
      _revokingSessionId = sessionId;
    });

    try {
      final apiClient = ApiClient();
      await apiClient.post('/kccid/v1/admin/sessions/$sessionId/revoke');
      ref.invalidate(sessionsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(L10n.get('Session revoked. The user can sign in again to create a new session.', lang)),
              backgroundColor: AppTheme.success,
            ),
          );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(_formatErrorMessage(e, lang)),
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
    final settingsState = ref.watch(settingsProvider);
    final lang = settingsState.settings['default_language'] as String? ?? 'en';

    return sessionsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${L10n.get('Error', lang)}: $error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.invalidate(sessionsProvider),
              child: Text(L10n.get('Retry', lang)),
            ),
          ],
        ),
      ),
      data: (data) => SingleChildScrollView(
        padding: context.pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (data.notice != null) ...[
              _buildNoticeCard(context, data.notice!, lang),
              const SizedBox(height: 24),
            ],
            _buildMetricsRow(context, data, lang),
            const SizedBox(height: 24),
            _buildSessionsTable(context, data, lang),
          ],
        ),
      ),
    );
  }

  Widget _buildNoticeCard(BuildContext context, String notice, String lang) {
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
                L10n.get(notice, lang),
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

  Widget _buildMetricsRow(BuildContext context, SessionsData data, String lang) {
    return KpiCardGrid(
      children: [
        KpiCard(
          title: L10n.get('Active Sessions', lang),
          value: _formatNumber(data.activeSessions),
          icon: Icons.devices,
          iconColor: AppTheme.success,
        ),
        KpiCard(
          title: L10n.get('Unique Devices', lang),
          value: _formatNumber(data.uniqueDevices),
          icon: Icons.phone_android,
          iconColor: AppTheme.primaryBlue,
        ),
        KpiCard(
          title: L10n.get('Avg Session Duration', lang),
          value: '${data.avgSessionDuration}m',
          icon: Icons.timer,
          iconColor: AppTheme.info,
        ),
        KpiCard(
          title: L10n.get('Sessions Revoked Today', lang),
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

  Widget _buildSessionsTable(BuildContext context, SessionsData data, String lang) {
    final sessions = data.sessions;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    ref.watch(timezoneProvider);
    final tzNotifier = ref.read(timezoneProvider.notifier);

    if (sessions.isEmpty) {
      return DataTableCard(
        title: L10n.get('Active Sessions', lang),
        subtitle: L10n.get('No data available', lang),
        onRefresh: () => ref.invalidate(sessionsProvider),
        columns: [
          DataColumn(label: Text(L10n.get('User', lang))),
          DataColumn(label: Text(L10n.get('Client App', lang))),
          DataColumn(label: Text(L10n.get('Device', lang))),
          DataColumn(label: Text(L10n.get('Location', lang))),
          DataColumn(label: Text(L10n.get('Last Activity', lang))),
          DataColumn(label: Text(L10n.get('Status', lang))),
        ],
        rows: const [],
      );
    }

    final currentUser = ref.watch(currentUserProvider);
    final canRevoke = currentUser?.canRevokeSessions ?? false;

    Widget revokeButton(UserSession session, bool isRevokingThis) {
      if (!canRevoke || !session.isActive) return const SizedBox.shrink();
      return OutlinedButton(
        onPressed: isRevokingThis ? null : () => _revokeSession(session.id),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.error,
          side: BorderSide(color: AppTheme.error.withValues(alpha: 0.3)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        ),
        child: isRevokingThis
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(L10n.get('Revoke', lang)),
      );
    }

    return DataTableCard(
      title: L10n.get('Active Sessions', lang),
      subtitle: '${data.total} ${L10n.get('total sessions', lang)}',
      onRefresh: () => ref.invalidate(sessionsProvider),
      currentPage: data.page,
      totalPages: data.totalPages,
      onPageChanged: (newPage) {
        ref.read(sessionsPageProvider.notifier).state = newPage;
      },
      mobileRows: sessions.map((session) {
        final isRevokingThis = _isRevoking && _revokingSessionId == session.id;
        return MobileTableRow(
          title: session.userEmail ?? L10n.get('Unknown', lang),
          subtitle: session.deviceDisplay,
          badges: [
            StatusBadge.info(
              session.clientName ?? L10n.get('Unknown', lang),
              small: true,
            ),
            session.isActive
                ? StatusBadge.success(L10n.get('Active', lang), small: true)
                : StatusBadge.error(L10n.get('Expired', lang), small: true),
          ],
          fields: [
            MapEntry(
              L10n.get('Location', lang),
              _getLocationDisplay(session, lang),
            ),
            MapEntry(
              L10n.get('Last Activity', lang),
              tzNotifier.format(session.lastActivityAt, pattern: 'MMM d, HH:mm'),
            ),
            MapEntry(
              L10n.get('IP Address', lang),
              session.ipAddress ?? L10n.get('Unknown IP', lang),
            ),
          ],
          trailing: revokeButton(session, isRevokingThis),
        );
      }).toList(),
      columns: [
        DataColumn(label: Text(L10n.get('User', lang))),
        DataColumn(label: Text(L10n.get('Client App', lang))),
        DataColumn(label: Text(L10n.get('Device', lang))),
        DataColumn(label: Text(L10n.get('Location', lang))),
        DataColumn(label: Text(L10n.get('Last Activity', lang))),
        DataColumn(label: Text(L10n.get('Status', lang))),
        DataColumn(label: Text(L10n.get('Actions', lang))),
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
                    session.userEmail ?? L10n.get('Unknown', lang),
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? AppTheme.darkTextPrimary
                          : AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    session.userId.length > 8
                        ? session.userId.substring(0, 8)
                        : session.userId,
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
              StatusBadge.info(
                session.clientName ?? L10n.get('Unknown', lang),
                small: true,
              ),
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
                    session.ipAddress ?? L10n.get('Unknown IP', lang),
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
                    _getLocationDisplay(session, lang),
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
                tzNotifier.format(session.lastActivityAt, pattern: 'MMM d, HH:mm'),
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
                  ? StatusBadge.success(L10n.get('Active', lang), small: true)
                  : StatusBadge.error(L10n.get('Expired', lang), small: true),
            ),
            DataCell(revokeButton(session, isRevokingThis)),
          ],
        );
      }).toList(),
    );
  }

  String _getLocationDisplay(UserSession session, String lang) {
    if (session.region != null && session.region!.isNotEmpty && session.region != 'Unknown') {
      return session.region!;
    }
    if (session.ipAddress != null && session.ipAddress!.isNotEmpty) {
      return 'IP: ${session.ipAddress}';
    }
    return L10n.get('Unknown', lang);
  }
}
