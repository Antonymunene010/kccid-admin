import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../data/providers/providers.dart';
import '../data/models/models.dart';
import '../services/user_service.dart';
import '../config/l10n.dart';
import '../screens/settings_screen.dart';

class UsersScreen extends ConsumerStatefulWidget {
  final ValueChanged<String>? onUserSelected;

  const UsersScreen({super.key, this.onUserSelected});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(userListProvider);
    final params = ref.watch(userListParamsProvider);
    final settingsState = ref.watch(settingsProvider);
    final lang = settingsState.settings['default_language'] as String? ?? 'en';

    return Column(
      children: [
        SearchFilterBar(
          searchHint: L10n.get('Search users by email, handle, name, or ID...', lang),
          onSearchChanged: (value) {
            ref.read(userListParamsProvider.notifier).state =
                params.copyWith(search: value, page: 1);
          },
          filters: [
            FilterDropdown(
              label: L10n.get('Status', lang),
              value: params.status,
              items: [
                DropdownMenuItem(value: 'active', child: Text(L10n.get('Active', lang))),
              ],
              onChanged: (value) {
                ref.read(userListParamsProvider.notifier).state =
                    params.copyWith(status: value, page: 1);
              },
            ),
          ],
          onClearFilters: () {
            ref.read(userListParamsProvider.notifier).state = UserListParams();
          },
        ),
        Expanded(
          child: statsAsync.when(
            data: (response) => _buildUsersTable(context, response, lang),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => _buildError(context, e, lang),
          ),
        ),
      ],
    );
  }

  Widget _buildUsersTable(BuildContext context, PaginatedResponse<User> response, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    ref.watch(timezoneProvider);
    final tzNotifier = ref.read(timezoneProvider.notifier);
    final params = ref.watch(userListParamsProvider);
    final currentUser = ref.watch(currentUserProvider);
    final canManageUsers = currentUser?.canManageUsers ?? false;
    final canResetPassword = currentUser?.canResetPassword ?? false;
    final canAssignRole = currentUser?.canAssignRole ?? false;
    final canViewSessions = currentUser?.canViewSessions ?? false;

    Widget actionsMenu(User user) {
      final items = <PopupMenuEntry<String>>[
        PopupMenuItem(
          value: 'view',
          child: Row(
            children: [
              const Icon(Icons.visibility, size: 18),
              const SizedBox(width: 8),
              Text(L10n.get('View Details', lang)),
            ],
          ),
        ),
      ];

      if (canManageUsers) {
        items.add(
          PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                const Icon(Icons.edit, size: 18),
                const SizedBox(width: 8),
                Text(L10n.get('Edit', lang)),
              ],
            ),
          ),
        );
      }

      if (canViewSessions) {
        items.add(
          PopupMenuItem(
            value: 'sessions',
            child: Row(
              children: [
                const Icon(Icons.devices, size: 18),
                const SizedBox(width: 8),
                Text(L10n.get('Sessions', lang)),
              ],
            ),
          ),
        );
      }

      if (canResetPassword) {
        items.add(
          PopupMenuItem(
            value: 'password',
            child: Row(
              children: [
                const Icon(Icons.lock_reset, size: 18),
                const SizedBox(width: 8),
                Text(L10n.get('Set Password', lang)),
              ],
            ),
          ),
        );
      }

      if (canAssignRole) {
        items.add(
          PopupMenuItem(
            value: 'role',
            child: Row(
              children: [
                const Icon(Icons.admin_panel_settings, size: 18, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(L10n.get('Assign Role', lang)),
              ],
            ),
          ),
        );
      }

      if (canManageUsers) {
        items.add(const PopupMenuDivider());
        items.add(
          PopupMenuItem(
            value: user.status == 'suspended' ? 'activate' : 'suspend',
            child: Row(
              children: [
                Icon(
                  user.status == 'suspended'
                      ? Icons.check_circle
                      : Icons.block,
                  size: 18,
                  color: user.status == 'suspended'
                      ? AppTheme.success
                      : AppTheme.error,
                ),
                const SizedBox(width: 8),
                Text(
                  L10n.get(
                      user.status == 'suspended' ? 'Activate' : 'Suspend',
                      lang),
                  style: TextStyle(
                    color: user.status == 'suspended'
                        ? AppTheme.success
                        : AppTheme.error,
                  ),
                ),
              ],
            ),
          ),
        );
      }

      return PopupMenuButton<String>(
        icon: const Icon(Icons.more_vert, size: 20),
        itemBuilder: (context) => items,
        onSelected: (value) {
          if (value == 'view') {
            widget.onUserSelected?.call(user.id);
          } else if (value == 'edit') {
            _showEditProfileDialog(context, user, lang);
          } else if (value == 'password') {
            _showSetPasswordDialog(context, user, lang);
          } else if (value == 'role') {
            _showAssignRoleDialog(context, user, lang);
          } else if (value == 'sessions') {
            widget.onUserSelected?.call(user.id);
          } else if (value == 'suspend') {
            _suspendUser(context, user, lang);
          } else if (value == 'activate') {
            _activateUser(context, user, lang);
          }
        },
      );
    }

    return SingleChildScrollView(
      padding: context.pagePadding,
      child: DataTableCard(
        title: L10n.get('Users', lang),
        subtitle: '${response.total} ${L10n.get('total users', lang)}',
        onRefresh: () => ref.invalidate(userListProvider),
        currentPage: response.page,
        totalPages: response.lastPage,
        onPageChanged: (page) {
          ref.read(userListParamsProvider.notifier).state =
              params.copyWith(page: page);
        },
        mobileRows: response.data
            .map(
              (user) => MobileTableRow(
                title: user.displayName,
                subtitle: user.preferredUsername != null && user.preferredUsername!.isNotEmpty
                    ? '@${user.preferredUsername} • ${user.email ?? user.phone ?? ''}'
                    : (user.email ?? user.phone ?? ''),
                leading: CircleAvatar(
                  radius: 18,
                  backgroundColor:
                      AppTheme.primaryBlue.withValues(alpha: 0.1),
                  child: Text(
                    user.displayName[0].toUpperCase(),
                    style: const TextStyle(
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                badges: [
                  UserStatusBadge(status: user.status, lang: lang),
                  _build2faBadge(user.mfaEnabled, lang),
                ],
                fields: [
                  MapEntry(
                    L10n.get('Last Login', lang),
                    tzNotifier.format(user.lastLoginAt),
                  ),
                  MapEntry(
                    L10n.get('Created', lang),
                    tzNotifier.format(user.createdAt),
                  ),
                ],
                trailing: actionsMenu(user),
                onTap: () => widget.onUserSelected?.call(user.id),
              ),
            )
            .toList(),
        columns: [
          DataColumn(label: Text(L10n.get('User', lang))),
          DataColumn(label: Text(L10n.get('Status', lang))),
          DataColumn(label: Text(L10n.get('2FA', lang))),
          DataColumn(label: Text(L10n.get('Last Login', lang))),
          DataColumn(label: Text(L10n.get('Created', lang))),
          DataColumn(label: Text(L10n.get('Actions', lang))),
        ],
        rows: response.data.map((user) {
          return DataRow(
            cells: [
              DataCell(
                InkWell(
                  onTap: () => widget.onUserSelected?.call(user.id),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor:
                            AppTheme.primaryBlue.withValues(alpha: 0.1),
                        child: Text(
                          user.displayName[0].toUpperCase(),
                          style: const TextStyle(
                            color: AppTheme.primaryBlue,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Text(
                                user.displayName,
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: isDark
                                      ? AppTheme.darkTextPrimary
                                      : AppTheme.textPrimary,
                                ),
                              ),
                              if (user.preferredUsername != null &&
                                  user.preferredUsername!.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryBlue
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '@${user.preferredUsername}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: AppTheme.primaryBlue,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (user.email != null)
                            Text(
                              user.email!,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? AppTheme.darkTextSecondary
                                    : AppTheme.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              DataCell(UserStatusBadge(status: user.status, lang: lang)),
              DataCell(_build2faBadge(user.mfaEnabled, lang)),
              DataCell(
                Text(
                  tzNotifier.format(user.lastLoginAt),
                  style: TextStyle(
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.textSecondary,
                  ),
                ),
              ),
              DataCell(
                Text(
                  tzNotifier.format(user.createdAt),
                  style: TextStyle(
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.textSecondary,
                  ),
                ),
              ),
              DataCell(actionsMenu(user)),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _build2faBadge(bool enabled, String lang) {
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

  Widget _buildError(BuildContext context, Object error, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: AppTheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            L10n.get('Failed to load users', lang),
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
            onPressed: () => ref.invalidate(userListProvider),
            icon: const Icon(Icons.refresh),
            label: Text(L10n.get('Retry', lang)),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditProfileDialog(
    BuildContext context,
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

    try {
      await ref.read(userServiceProvider).updateUser(user.id, {
        'display_name': updatedName.isEmpty ? null : updatedName,
      });
      ref.invalidate(userListProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(L10n.get('Profile updated successfully.', lang)),
              backgroundColor: AppTheme.success,
            ),
          );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('${L10n.get('Failed to update profile', lang)}: $e'),
              backgroundColor: AppTheme.error,
            ),
          );
      }
    }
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

  Future<void> _suspendUser(BuildContext context, User user, String lang) async {
    final confirmed = await _confirmAction(
      context,
      lang,
      L10n.get('Suspend this user?', lang),
      L10n.get('The user will not be able to sign in until you activate them again.', lang),
      L10n.get('Suspend User', lang),
      confirmColor: AppTheme.error,
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(userServiceProvider).suspendUser(user.id);
      ref.invalidate(userListProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(L10n.get('User suspended.', lang)),
              backgroundColor: AppTheme.success,
            ),
          );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('${L10n.get('Failed to suspend user', lang)}: $e'),
              backgroundColor: AppTheme.error,
            ),
          );
      }
    }
  }

  Future<void> _activateUser(BuildContext context, User user, String lang) async {
    final confirmed = await _confirmAction(
      context,
      lang,
      L10n.get('Activate this user?', lang),
      L10n.get('The user will regain access immediately.', lang),
      L10n.get('Activate User', lang),
      confirmColor: AppTheme.success,
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(userServiceProvider).activateUser(user.id);
      ref.invalidate(userListProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(L10n.get('User reactivated successfully.', lang)),
              backgroundColor: AppTheme.success,
            ),
          );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('${L10n.get('Failed to activate user', lang)}: $e'),
              backgroundColor: AppTheme.error,
            ),
          );
      }
    }
  }

  Future<void> _showSetPasswordDialog(
    BuildContext context,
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

    try {
      await ref.read(userServiceProvider).setPassword(user.id, password);
      ref.invalidate(userListProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(L10n.get('Password updated successfully. Existing sessions have been signed out.', lang)),
              backgroundColor: AppTheme.success,
            ),
          );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('${L10n.get('Failed to set password', lang)}: $e'),
              backgroundColor: AppTheme.error,
            ),
          );
      }
    }
  }

  Future<void> _showAssignRoleDialog(
    BuildContext context,
    User user,
    String lang,
  ) async {
    String selectedRole = user.role.isNotEmpty ? user.role : 'platform_admin';
    bool isSaving = false;

    await showDialog(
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
                Text('${L10n.get("User", lang)}: ${user.displayName} (${user.email ?? user.id})'),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  decoration: InputDecoration(
                    labelText: L10n.get('Role', lang),
                    prefixIcon: const Icon(Icons.admin_panel_settings),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'platform_owner', child: Text('Platform Owner')),
                    DropdownMenuItem(value: 'platform_admin', child: Text('Platform Administrator')),
                    DropdownMenuItem(value: 'identity_ops', child: Text('Identity Operations')),
                    DropdownMenuItem(value: 'security_admin', child: Text('Security Administrator')),
                    DropdownMenuItem(value: 'app_manager', child: Text('Application Manager')),
                    DropdownMenuItem(value: 'auditor', child: Text('Auditor / Read-Only')),
                    DropdownMenuItem(value: 'custom_role', child: Text('Custom Role')),
                    DropdownMenuItem(value: 'user', child: Text('Standard User')),
                  ],
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedRole = val);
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
              onPressed: isSaving
                  ? null
                  : () async {
                      setDialogState(() => isSaving = true);
                      try {
                        await ref.read(userServiceProvider).updateUserRole(user.id, selectedRole);
                        ref.invalidate(userListProvider);
                        if (context.mounted) {
                          Navigator.of(dialogContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(L10n.get('User role updated successfully.', lang)),
                              backgroundColor: AppTheme.success,
                            ),
                          );
                        }
                      } catch (e) {
                        setDialogState(() => isSaving = false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${L10n.get('Failed to update role', lang)}: $e'),
                              backgroundColor: AppTheme.error,
                            ),
                          );
                        }
                      }
                    },
              child: isSaving
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(L10n.get('Save Role', lang)),
            ),
          ],
        ),
      ),
    );
  }
}
