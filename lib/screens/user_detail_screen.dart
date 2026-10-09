import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../data/providers/providers.dart';
import '../data/models/models.dart';
import '../services/api_client.dart';
import '../config/l10n.dart';
import '../screens/settings_screen.dart';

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
    final settingsState = ref.watch(settingsProvider);
    final lang = settingsState.settings['default_language'] as String? ?? 'en';

    return userAsync.when(
      data: (user) => _buildContent(context, ref, user, lang),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => _buildError(context, e, ref, lang),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, User user, String lang) {
    return SingleChildScrollView(
      padding: context.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBackButton(context, lang),
          const SizedBox(height: 16),
          _buildHeader(context, user, lang),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > Breakpoints.tablet) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          _buildProfileCard(context, ref, user, lang),
                          const SizedBox(height: 24),
                          _buildConnectedAppsCard(context, user, lang),
                          const SizedBox(height: 24),
                          _buildIdentitiesCard(context, ref, user, lang),
                          const SizedBox(height: 24),
                          _buildSessionsCard(context, ref, lang),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        children: [
                          _buildActionsCard(context, ref, user, lang),
                          const SizedBox(height: 24),
                          _buildAuditLogCard(context, ref, lang),
                        ],
                      ),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  _buildProfileCard(context, ref, user, lang),
                  const SizedBox(height: 24),
                  _buildConnectedAppsCard(context, user, lang),
                  const SizedBox(height: 24),
                  _buildActionsCard(context, ref, user, lang),
                  const SizedBox(height: 24),
                  _buildIdentitiesCard(context, ref, user, lang),
                  const SizedBox(height: 24),
                  _buildSessionsCard(context, ref, lang),
                  const SizedBox(height: 24),
                  _buildAuditLogCard(context, ref, lang),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBackButton(BuildContext context, String lang) {
    return TextButton.icon(
      onPressed: onBack,
      icon: const Icon(Icons.arrow_back, size: 18),
      label: Text(L10n.get('Back to Users', lang)),
    );
  }

  Widget _buildHeader(BuildContext context, User user, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final avatarRadius = context.isMobile ? 26.0 : 32.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: avatarRadius,
          backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
          child: Text(
            user.displayName[0].toUpperCase(),
            style: TextStyle(
              color: AppTheme.primaryBlue,
              fontWeight: FontWeight.bold,
              fontSize: context.isMobile ? 20 : 24,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.displayName,
                style: TextStyle(
                  fontSize: context.isMobile ? 20 : 24,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppTheme.darkTextPrimary
                      : AppTheme.textPrimary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              UserStatusBadge(status: user.status, lang: lang),
              const SizedBox(height: 6),
              Text(
                '${L10n.get('ID', lang)}: ${user.id}',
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

  Widget _buildProfileCard(BuildContext context, WidgetRef ref, User user, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    ref.watch(timezoneProvider);
    final tzNotifier = ref.read(timezoneProvider.notifier);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              L10n.get('Profile Information', lang),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            _buildInfoRow(L10n.get('Email', lang), user.email ?? L10n.get('Not set', lang), isDark, lang,
                verified: user.emailVerified),
            _buildInfoRow(L10n.get('Phone', lang), user.phone ?? L10n.get('Not set', lang), isDark, lang,
                verified: user.phoneVerified),
            _buildInfoRow(L10n.get('Name', lang), user.name ?? L10n.get('Not set', lang), isDark, lang),
            _buildInfoRow(
              L10n.get('Handle', lang),
              user.preferredUsername != null && user.preferredUsername!.isNotEmpty
                  ? '@${user.preferredUsername}'
                  : L10n.get('Not set', lang),
              isDark,
              lang,
            ),
            _buildInfoRow(
              L10n.get('Two-Factor Authentication', lang),
              '',
              isDark,
              lang,
              badge: _buildMfaBadge(user.mfaEnabled, lang),
            ),
            _buildInfoRow(
              L10n.get('Last Login', lang),
              tzNotifier.format(user.lastLoginAt),
              isDark,
              lang,
            ),
            _buildInfoRow(L10n.get('Created', lang), tzNotifier.format(user.createdAt), isDark, lang),
            _buildInfoRow(L10n.get('Updated', lang), tzNotifier.format(user.updatedAt), isDark, lang),
            if (user.roles.isNotEmpty)
              _buildInfoRow(L10n.get('Roles', lang), user.roles.join(', '), isDark, lang),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectedAppsCard(BuildContext context, User user, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final apps = user.connectedApps;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  L10n.get('Connected Apps', lang),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${apps.length}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (apps.isEmpty)
              Text(
                L10n.get('No connected apps', lang),
                style: TextStyle(
                  color: isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: apps.map((app) => Chip(
                  avatar: Icon(
                    _getClientIcon(app.clientId),
                    size: 18,
                    color: AppTheme.primaryBlue,
                  ),
                  label: Text(app.displayName),
                  backgroundColor: isDark
                      ? AppTheme.darkCard.withValues(alpha: 0.5)
                      : AppTheme.lightBackground,
                  side: BorderSide(
                    color: isDark ? AppTheme.darkBorder : AppTheme.border,
                  ),
                )).toList(),
              ),
          ],
        ),
      ),
    );
  }

  IconData _getClientIcon(String clientId) {
    return switch (clientId) {
      'bigk_wallet' || 'kcc_wallet' => Icons.account_balance_wallet,
      'bigk_merchant' => Icons.storefront,
      'bigk_admin' || 'plenorhub_admin' || 'kccid_admin' => Icons.admin_panel_settings,
      'plenorhub' => Icons.shopping_bag,
      'shuyi' => Icons.restaurant,
      'kincore' => Icons.hub,
      _ => Icons.apps,
    };
  }

  Widget _buildInfoRow(String label, String value, bool isDark, String lang,
      {bool? verified, Widget? badge}) {
    final labelStyle = TextStyle(
      fontSize: 13,
      color: isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
    );
    final valueStyle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
    );

    final valueBlock = Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (badge != null)
          badge
        else
          Text(value, style: valueStyle),
        if (verified != null) ...[
          Icon(
            verified ? Icons.verified : Icons.error_outline,
            size: 16,
            color: verified ? AppTheme.success : AppTheme.warning,
          ),
          Text(
            verified
                ? L10n.get('Verified', lang)
                : L10n.get('Unverified', lang),
            style: TextStyle(
              fontSize: 12,
              color: verified ? AppTheme.success : AppTheme.warning,
            ),
          ),
        ],
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 360) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: labelStyle),
                const SizedBox(height: 4),
                valueBlock,
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: constraints.maxWidth < 480 ? 96 : 120,
                child: Text(label, style: labelStyle),
              ),
              Expanded(child: valueBlock),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMfaBadge(bool enabled, String lang) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: (enabled ? AppTheme.success : AppTheme.textMuted).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: (enabled ? AppTheme.success : AppTheme.textMuted).withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            enabled ? Icons.verified_user : Icons.shield_outlined,
            size: 14,
            color: enabled ? AppTheme.success : AppTheme.textMuted,
          ),
          const SizedBox(width: 6),
          Text(
            L10n.get(enabled ? 'Enabled' : 'Off', lang),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: enabled ? AppTheme.success : AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
        ),
      );
  }

  String _formatErrorMessage(Object error, String lang) {
    final message = error is ApiException ? error.message : error.toString();
    return '${L10n.get('Error', lang)}: $message';
  }

  Future<bool> _confirmAction(
    BuildContext context,
    String lang,
    String title,
    String message,
    String confirmLabel, {
    Color? confirmColor,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(L10n.get('Cancel', lang)),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: confirmColor == null
                ? null
                : FilledButton.styleFrom(backgroundColor: confirmColor),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );

    return confirmed ?? false;
  }

  Future<void> _runAction(
    BuildContext context,
    WidgetRef ref,
    String lang,
    Future<String> Function() action, {
    bool refreshUser = false,
    bool refreshSessions = false,
    bool refreshAuditLogs = false,
    bool refreshUserList = false,
    String? successMessage,
    SnackBarAction? successAction,
    Duration? successDuration,
  }) async {
    try {
      final message = await action();
      if (!context.mounted) return;

      if (refreshUser) {
        ref.invalidate(userDetailProvider(userId));
      }
      if (refreshSessions) {
        ref.invalidate(userSessionsProvider(userId));
      }
      if (refreshAuditLogs) {
        ref.invalidate(userAuditLogsProvider(userId));
      }
      if (refreshUserList) {
        ref.invalidate(userListProvider);
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(successMessage ?? message),
            backgroundColor: AppTheme.success,
            action: successAction,
            duration: successDuration ?? const Duration(seconds: 4),
          ),
        );
    } catch (e) {
      if (!context.mounted) return;
      _showSnackBar(context, _formatErrorMessage(e, lang), AppTheme.error);
    }
  }

  Future<void> _showEditProfileDialog(
    BuildContext context,
    WidgetRef ref,
    User user,
    String lang,
  ) async {
    final controller = TextEditingController(text: user.name ?? '');

    final updatedName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(L10n.get('Edit Profile', lang)),
        content: SizedBox(
          width: 360,
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: L10n.get('Name', lang),
            ),
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (value) => Navigator.of(dialogContext).pop(value.trim()),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(L10n.get('Cancel', lang)),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(L10n.get('Save', lang)),
          ),
        ],
      ),
    );

    controller.dispose();

    if (updatedName == null) {
      return;
    }

    if (!context.mounted) {
      return;
    }

    await _runAction(
      context,
      ref,
      lang,
      () async {
        await ref.read(userServiceProvider).updateUser(user.id, {
          'display_name': updatedName.isEmpty ? null : updatedName,
        });
        return L10n.get('Profile updated successfully.', lang);
      },
      refreshUser: true,
      refreshUserList: true,
    );
  }

  Future<void> _showAssignRoleDialog(
    BuildContext context,
    WidgetRef ref,
    User user,
    String lang,
  ) async {
    String selectedRole = user.roles.isNotEmpty ? user.roles.first : 'user';
    String selectedClient = 'kccid_admin';

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(L10n.get('Assign User Role', lang)),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  L10n.get('Select role and target application for this user.', lang),
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  decoration: InputDecoration(
                    labelText: L10n.get('Role', lang),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'super_admin', child: Text('Super Admin')),
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                    DropdownMenuItem(value: 'plenorhub_admin', child: Text('PlenorHub Admin')),
                    DropdownMenuItem(value: 'merchant_admin', child: Text('Merchant Admin')),
                    DropdownMenuItem(value: 'wallet_admin', child: Text('Wallet Admin')),
                    DropdownMenuItem(value: 'user', child: Text('User')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedRole = val);
                    }
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedClient,
                  decoration: InputDecoration(
                    labelText: L10n.get('Target Client', lang),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'kccid_admin', child: Text('KCC ID Admin')),
                    DropdownMenuItem(value: 'bigk_admin', child: Text('BigK Admin')),
                    DropdownMenuItem(value: 'plenorhub_admin', child: Text('PlenorHub Admin App')),
                    DropdownMenuItem(value: 'bigk_wallet', child: Text('BigK Wallet App')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedClient = val);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(L10n.get('Cancel', lang)),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop({
                'role': selectedRole,
                'client_id': selectedClient,
              }),
              child: Text(L10n.get('Save Role', lang)),
            ),
          ],
        ),
      ),
    );

    if (result == null || !context.mounted) return;

    await _runAction(
      context,
      ref,
      lang,
      () => ref.read(userServiceProvider).updateUserRole(
            user.id,
            result['role']!,
            clientId: result['client_id'],
          ),
      refreshUser: true,
      refreshUserList: true,
      successMessage: L10n.get('User role updated successfully.', lang),
    );
  }

  Future<void> _showSetPasswordDialog(
    BuildContext context,
    WidgetRef ref,
    User user,
    String lang,
  ) async {
    final passwordController = TextEditingController();
    final confirmController = TextEditingController();
    String? validationError;
    bool isPasswordVisible = false;
    bool isConfirmPasswordVisible = false;
    final hasMultipleApps = user.hasMultipleApps;
    final appNames = user.connectedAppNames;

    final password = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(L10n.get('Set Password', lang)),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  L10n.get('Set a new password for this user. Existing sessions will be signed out immediately.', lang),
                ),
                if (hasMultipleApps) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.warning.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.warning.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.link, size: 20, color: AppTheme.warning),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                L10n.get('Shared KCC ID Account', lang),
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: AppTheme.warning,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'This user is connected to ${appNames.length} apps: ${appNames.join(', ')}. Changing the password will affect all of them.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.warning,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  obscureText: !isPasswordVisible,
                  decoration: InputDecoration(
                    labelText: L10n.get('New Password', lang),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setDialogState(() {
                          isPasswordVisible = !isPasswordVisible;
                        });
                      },
                      tooltip: L10n.get(
                        isPasswordVisible ? 'Hide password' : 'Show password',
                        lang,
                      ),
                      icon: Icon(
                        isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: confirmController,
                  obscureText: !isConfirmPasswordVisible,
                  decoration: InputDecoration(
                    labelText: L10n.get('Confirm Password', lang),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setDialogState(() {
                          isConfirmPasswordVisible = !isConfirmPasswordVisible;
                        });
                      },
                      tooltip: L10n.get(
                        isConfirmPasswordVisible ? 'Hide password' : 'Show password',
                        lang,
                      ),
                      icon: Icon(
                        isConfirmPasswordVisible
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                  ),
                  onSubmitted: (_) {
                    final passwordValue = passwordController.text;
                    final confirmValue = confirmController.text;
                    final isStrong = passwordValue.length >= 8 &&
                        RegExp(r'[A-Z]').hasMatch(passwordValue) &&
                        RegExp(r'[0-9]').hasMatch(passwordValue) &&
                        RegExp(r'[@$!%*?&#]').hasMatch(passwordValue);

                    if (passwordValue != confirmValue) {
                      setDialogState(() {
                        validationError = L10n.get('Passwords do not match.', lang);
                      });
                      return;
                    }

                    if (!isStrong) {
                      setDialogState(() {
                        validationError = L10n.get('Password must be at least 8 characters and include uppercase, number, and special character.', lang);
                      });
                      return;
                    }

                    Navigator.of(dialogContext).pop(passwordValue);
                  },
                ),
                if (validationError != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    validationError!,
                    style: TextStyle(color: AppTheme.error, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(L10n.get('Cancel', lang)),
            ),
            FilledButton(
              onPressed: () {
                final passwordValue = passwordController.text;
                final confirmValue = confirmController.text;
                final isStrong = passwordValue.length >= 8 &&
                    RegExp(r'[A-Z]').hasMatch(passwordValue) &&
                    RegExp(r'[0-9]').hasMatch(passwordValue) &&
                    RegExp(r'[@$!%*?&#]').hasMatch(passwordValue);

                if (passwordValue != confirmValue) {
                  setDialogState(() {
                    validationError = L10n.get('Passwords do not match.', lang);
                  });
                  return;
                }

                if (!isStrong) {
                  setDialogState(() {
                    validationError = L10n.get('Password must be at least 8 characters and include uppercase, number, and special character.', lang);
                  });
                  return;
                }

                Navigator.of(dialogContext).pop(passwordValue);
              },
              child: Text(L10n.get('Set Password', lang)),
            ),
          ],
        ),
      ),
    );

    passwordController.dispose();
    confirmController.dispose();

    if (password == null || password.isEmpty) {
      return;
    }

    if (!context.mounted) {
      return;
    }

    await _runAction(
      context,
      ref,
      lang,
      () => ref.read(userServiceProvider).setPassword(user.id, password),
      refreshSessions: true,
      refreshAuditLogs: true,
      successMessage: L10n.get('Password updated successfully. Existing sessions have been signed out.', lang),
    );
  }

  Widget _buildActionsCard(BuildContext context, WidgetRef ref, User user, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              L10n.get('Quick Actions', lang),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _buildActionButton(
              context,
              L10n.get('Edit Profile', lang),
              Icons.edit,
              AppTheme.primaryBlue,
              () => _showEditProfileDialog(context, ref, user, lang),
            ),
            _buildActionButton(
              context,
              L10n.get('Assign Admin / Change Role', lang),
              Icons.admin_panel_settings,
              AppTheme.primaryBlue,
              () => _showAssignRoleDialog(context, ref, user, lang),
            ),
            _buildActionButton(
              context,
              L10n.get('Set Password', lang),
              Icons.lock_reset,
              AppTheme.warning,
              () => _showSetPasswordDialog(context, ref, user, lang),
            ),
            _buildActionButton(
              context,
              L10n.get('Revoke All Sessions', lang),
              Icons.devices_other,
              AppTheme.warning,
              () async {
                final confirmed = await _confirmAction(
                  context,
                  lang,
                  L10n.get('Revoke all active sessions?', lang),
                  L10n.get('This will sign the user out on every device. They will need to sign in again.', lang),
                  L10n.get('Revoke All Sessions', lang),
                  confirmColor: AppTheme.warning,
                );
                if (!confirmed || !context.mounted) return;

                await _runAction(
                  context,
                  ref,
                  lang,
                  () => ref.read(userServiceProvider).revokeAllSessions(user.id),
                  refreshSessions: true,
                  refreshAuditLogs: true,
                  successMessage: L10n.get('All sessions revoked. The user must sign in again on each device.', lang),
                );
              },
            ),
            if (user.status == 'suspended')
              _buildActionButton(
                context,
                L10n.get('Activate User', lang),
                Icons.check_circle,
                AppTheme.success,
                () async {
                  final confirmed = await _confirmAction(
                    context,
                    lang,
                    L10n.get('Activate this user?', lang),
                    L10n.get('The user will regain access immediately.', lang),
                    L10n.get('Activate User', lang),
                    confirmColor: AppTheme.success,
                  );
                  if (!confirmed || !context.mounted) return;

                  await _runAction(
                    context,
                    ref,
                    lang,
                    () => ref.read(userServiceProvider).activateUser(user.id),
                    refreshUser: true,
                    refreshUserList: true,
                    refreshAuditLogs: true,
                    successMessage: L10n.get('User reactivated successfully.', lang),
                  );
                },
              )
            else
              _buildActionButton(
                context,
                L10n.get('Suspend User', lang),
                Icons.block,
                AppTheme.error,
                () async {
                  final confirmed = await _confirmAction(
                    context,
                    lang,
                    L10n.get('Suspend this user?', lang),
                    L10n.get('The user will not be able to sign in until you activate them again.', lang),
                    L10n.get('Suspend User', lang),
                    confirmColor: AppTheme.error,
                  );
                  if (!confirmed || !context.mounted) return;

                  await _runAction(
                    context,
                    ref,
                    lang,
                    () => ref.read(userServiceProvider).suspendUser(user.id),
                    refreshUser: true,
                    refreshSessions: true,
                    refreshUserList: true,
                    refreshAuditLogs: true,
                    successMessage: L10n.get('User suspended. Use Undo to restore access immediately.', lang),
                    successAction: SnackBarAction(
                      label: L10n.get('Undo', lang),
                      onPressed: () {
                        _runAction(
                          context,
                          ref,
                          lang,
                          () => ref.read(userServiceProvider).activateUser(user.id),
                          refreshUser: true,
                          refreshUserList: true,
                          refreshAuditLogs: true,
                          successMessage: L10n.get('User reactivated successfully.', lang),
                        );
                      },
                    ),
                    successDuration: const Duration(seconds: 8),
                  );
                },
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
            side: BorderSide(color: color.withValues(alpha: 0.3)),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    );
  }

  Widget _buildIdentitiesCard(BuildContext context, WidgetRef ref, User user, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              L10n.get('Auth Identities', lang),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            if (user.identities.isEmpty)
              Text(
                L10n.get('No linked identities', lang),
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
                                '${L10n.get('Added', lang)} ${ref.read(timezoneProvider.notifier).format(identity.createdAt, pattern: 'MMM d, yyyy')}',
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

  Widget _buildSessionsCard(BuildContext context, WidgetRef ref, String lang) {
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
                  L10n.get('Active Sessions', lang),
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
                      L10n.get('No active sessions', lang),
                      style: TextStyle(
                        color: isDark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.textSecondary,
                      ),
                    )
                  : Column(
                      children: sessions
                          .map((session) => _buildSessionItem(context, ref, session, lang))
                          .toList(),
                    ),
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, _) => Text('${L10n.get('Error', lang)}: $e'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionItem(BuildContext context, WidgetRef ref, UserSession session, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
                  '${session.ipAddress ?? L10n.get('Unknown IP', lang)} • ${session.region ?? L10n.get('Unknown location', lang)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.textSecondary,
                  ),
                ),
                if (session.lastActivityAt != null)
                  Text(
                    '${L10n.get('Last active', lang)}: ${ref.read(timezoneProvider.notifier).format(session.lastActivityAt, pattern: 'MMM d, HH:mm')}',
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
            onPressed: session.isActive
                ? () async {
                    final confirmed = await _confirmAction(
                      context,
                      lang,
                      L10n.get('Revoke this session?', lang),
                      L10n.get('This cannot be undone. The user can sign in again to create a new session.', lang),
                      L10n.get('Revoke session', lang),
                      confirmColor: AppTheme.error,
                    );
                    if (!confirmed || !context.mounted) return;

                    await _runAction(
                      context,
                      ref,
                      lang,
                      () => ref.read(userServiceProvider).revokeSession(userId, session.id),
                      refreshSessions: true,
                      refreshAuditLogs: true,
                      successMessage: L10n.get('Session revoked. The user can sign in again to create a new session.', lang),
                    );
                  }
                : null,
            icon: const Icon(Icons.logout, size: 18),
            tooltip: L10n.get('Revoke session', lang),
            color: AppTheme.error,
          ),
        ],
      ),
    );
  }

  Widget _buildAuditLogCard(BuildContext context, WidgetRef ref, String lang) {
    final logsAsync = ref.watch(userAuditLogsProvider(userId));

    return logsAsync.when(
      data: (logs) => ActivityList(
        title: L10n.get('Recent Activity', lang),
        viewAllLabel: L10n.get('View all', lang),
        emptyStateLabel: L10n.get('No data available', lang),
        lang: lang,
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
          child: Text('${L10n.get('Error', lang)}: $e'),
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

  Widget _buildError(BuildContext context, Object error, WidgetRef ref, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildBackButton(context, lang),
          const SizedBox(height: 24),
          Icon(Icons.error_outline, size: 48, color: AppTheme.error),
          const SizedBox(height: 16),
          Text(
            L10n.get('Failed to load user', lang),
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
            label: Text(L10n.get('Retry', lang)),
          ),
        ],
      ),
    );
  }
}
