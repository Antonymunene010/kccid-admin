import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../data/providers/providers.dart';
import '../data/models/models.dart';
import '../services/user_service.dart';

class UserDetailScreen extends ConsumerWidget {
  final String userId;
  final VoidCallback onBack;

  const UserDetailScreen({
    super.key,
    required this.userId,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userDetailProvider(userId));

    return userAsync.when(
      data: (user) => _buildContent(context, ref, user),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => _buildError(context, e, ref),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, User user) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBackButton(context),
          const SizedBox(height: 16),
          _buildHeader(context, user),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 900) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          _buildProfileCard(context, user),
                          const SizedBox(height: 24),
                          _buildIdentitiesCard(context, user),
                          const SizedBox(height: 24),
                          _buildSessionsCard(context, ref),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        children: [
                          _buildActionsCard(context, user),
                          const SizedBox(height: 24),
                          _buildAuditLogCard(context, ref),
                        ],
                      ),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  _buildProfileCard(context, user),
                  const SizedBox(height: 24),
                  _buildActionsCard(context, user),
                  const SizedBox(height: 24),
                  _buildIdentitiesCard(context, user),
                  const SizedBox(height: 24),
                  _buildSessionsCard(context, ref),
                  const SizedBox(height: 24),
                  _buildAuditLogCard(context, ref),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return TextButton.icon(
      onPressed: onBack,
      icon: const Icon(Icons.arrow_back, size: 18),
      label: const Text('Back to Users'),
    );
  }

  Widget _buildHeader(BuildContext context, User user) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        CircleAvatar(
          radius: 32,
          backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
          child: Text(
            user.displayName[0].toUpperCase(),
            style: const TextStyle(
              color: AppTheme.primaryBlue,
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    user.displayName,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppTheme.darkTextPrimary
                          : AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  UserStatusBadge(status: user.status),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'ID: ${user.id}',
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
      ],
    );
  }

  Widget _buildProfileCard(BuildContext context, User user) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFormat = DateFormat('MMM d, yyyy HH:mm');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Profile Information',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            _buildInfoRow('Email', user.email ?? 'Not set', isDark,
                verified: user.emailVerified),
            _buildInfoRow('Phone', user.phone ?? 'Not set', isDark,
                verified: user.phoneVerified),
            _buildInfoRow('Name', user.name ?? 'Not set', isDark),
            _buildInfoRow(
              'MFA',
              user.mfaEnabled ? 'Enabled' : 'Disabled',
              isDark,
              badge: user.mfaEnabled
                  ? StatusBadge.success('Enabled')
                  : const StatusBadge(label: 'Disabled'),
            ),
            _buildInfoRow(
              'Last Login',
              user.lastLoginAt != null
                  ? dateFormat.format(user.lastLoginAt!)
                  : 'Never',
              isDark,
            ),
            _buildInfoRow('Created', dateFormat.format(user.createdAt), isDark),
            _buildInfoRow('Updated', dateFormat.format(user.updatedAt), isDark),
            if (user.roles.isNotEmpty)
              _buildInfoRow('Roles', user.roles.join(', '), isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, bool isDark,
      {bool? verified, Widget? badge}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: isDark
                    ? AppTheme.darkTextSecondary
                    : AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                if (badge != null)
                  badge
                else
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? AppTheme.darkTextPrimary
                          : AppTheme.textPrimary,
                    ),
                  ),
                if (verified != null) ...[
                  const SizedBox(width: 8),
                  Icon(
                    verified ? Icons.verified : Icons.error_outline,
                    size: 16,
                    color: verified ? AppTheme.success : AppTheme.warning,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    verified ? 'Verified' : 'Unverified',
                    style: TextStyle(
                      fontSize: 12,
                      color: verified ? AppTheme.success : AppTheme.warning,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionsCard(BuildContext context, User user) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _buildActionButton(
              context,
              'Edit Profile',
              Icons.edit,
              AppTheme.primaryBlue,
              () {},
            ),
            _buildActionButton(
              context,
              'Reset Password',
              Icons.lock_reset,
              AppTheme.warning,
              () {},
            ),
            _buildActionButton(
              context,
              'Revoke All Sessions',
              Icons.devices_other,
              AppTheme.warning,
              () {},
            ),
            if (user.status == 'suspended')
              _buildActionButton(
                context,
                'Activate User',
                Icons.check_circle,
                AppTheme.success,
                () {},
              )
            else
              _buildActionButton(
                context,
                'Suspend User',
                Icons.block,
                AppTheme.error,
                () {},
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 18, color: color),
          label: Text(label),
          style: OutlinedButton.styleFrom(
            foregroundColor: color,
            side: BorderSide(color: color.withOpacity(0.3)),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    );
  }

  Widget _buildIdentitiesCard(BuildContext context, User user) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFormat = DateFormat('MMM d, yyyy');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Auth Identities',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            if (user.identities.isEmpty)
              Text(
                'No linked identities',
                style: TextStyle(
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.textSecondary,
                ),
              )
            else
              ...user.identities.map((identity) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppTheme.darkCard.withOpacity(0.5)
                          : AppTheme.lightBackground,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDark ? AppTheme.darkBorder : AppTheme.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _getProviderIcon(identity.provider),
                          size: 24,
                          color: AppTheme.primaryBlue,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                identity.providerLabel,
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: isDark
                                      ? AppTheme.darkTextPrimary
                                      : AppTheme.textPrimary,
                                ),
                              ),
                              Text(
                                'Added ${dateFormat.format(identity.createdAt)}',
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
                      ],
                    ),
                  )),
          ],
        ),
      ),
    );
  }

  IconData _getProviderIcon(String provider) {
    switch (provider) {
      case 'email':
        return Icons.email;
      case 'google':
        return Icons.g_mobiledata;
      case 'apple':
        return Icons.apple;
      default:
        return Icons.person;
    }
  }

  Widget _buildSessionsCard(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sessionsAsync = ref.watch(userSessionsProvider(userId));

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
                  'Active Sessions',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color:
                        isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      ref.invalidate(userSessionsProvider(userId)),
                  icon: const Icon(Icons.refresh, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 16),
            sessionsAsync.when(
              data: (sessions) => sessions.isEmpty
                  ? Text(
                      'No active sessions',
                      style: TextStyle(
                        color: isDark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.textSecondary,
                      ),
                    )
                  : Column(
                      children: sessions
                          .map((session) => _buildSessionItem(context, session))
                          .toList(),
                    ),
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, _) => Text('Error: $e'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionItem(BuildContext context, UserSession session) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFormat = DateFormat('MMM d, HH:mm');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.darkCard.withOpacity(0.5)
            : AppTheme.lightBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.border,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.devices,
            size: 24,
            color: session.isActive ? AppTheme.success : AppTheme.textMuted,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.deviceDisplay,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color:
                        isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                  ),
                ),
                Text(
                  '${session.ipAddress ?? 'Unknown IP'} • ${session.region ?? 'Unknown location'}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.textSecondary,
                  ),
                ),
                if (session.lastActivityAt != null)
                  Text(
                    'Last active: ${dateFormat.format(session.lastActivityAt!)}',
                    style: TextStyle(
                      fontSize: 11,
                      color:
                          isDark ? AppTheme.darkTextMuted : AppTheme.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.logout, size: 18),
            tooltip: 'Revoke session',
            color: AppTheme.error,
          ),
        ],
      ),
    );
  }

  Widget _buildAuditLogCard(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final logsAsync = ref.watch(userAuditLogsProvider(userId));

    return logsAsync.when(
      data: (logs) => ActivityList(
        title: 'Recent Activity',
        items: logs
            .take(10)
            .map((log) => ActivityItem(
                  title: log.actionLabel,
                  subtitle: log.ipAddress,
                  description: log.errorMessage,
                  timestamp: log.createdAt,
                  icon: _getActionIcon(log.action),
                  iconColor: log.success ? AppTheme.success : AppTheme.error,
                  success: log.success,
                ))
            .toList(),
        onViewAll: () {},
      ),
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (e, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text('Error loading audit logs: $e'),
        ),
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
      case 'consent_revoke':
        return Icons.verified_user;
      default:
        return Icons.history;
    }
  }

  Widget _buildError(BuildContext context, Object error, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildBackButton(context),
          const SizedBox(height: 24),
          Icon(Icons.error_outline, size: 48, color: AppTheme.error),
          const SizedBox(height: 16),
          Text(
            'Failed to load user',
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
            onPressed: () => ref.invalidate(userDetailProvider(userId)),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
