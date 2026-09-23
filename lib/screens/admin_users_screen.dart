import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../data/providers/providers.dart';
import '../data/models/models.dart';
import '../services/user_service.dart';
import '../config/l10n.dart';
import '../screens/settings_screen.dart';

class AdminUsersScreen extends ConsumerStatefulWidget {
  final ValueChanged<String>? onUserSelected;

  const AdminUsersScreen({super.key, this.onUserSelected});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddAdminDialog(BuildContext context, String lang) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final passwordController = TextEditingController();
    String selectedRole = 'platform_admin';
    bool obscurePassword = true;
    bool isSaving = false;
    final isSuper = ref.read(currentUserProvider)?.isSuperAdmin ?? false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.person_add_alt_1, color: AppTheme.primaryBlue, size: 20),
              ),
              const SizedBox(width: 12),
              const Text('Add Admin User'),
            ],
          ),
          content: SizedBox(
            width: 440,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Display Name *',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Name is required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email Address *',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return 'Email is required';
                        if (!val.contains('@')) return 'Enter a valid email';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number (Optional)',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedRole,
                      decoration: const InputDecoration(
                        labelText: 'Admin Role *',
                        prefixIcon: Icon(Icons.security),
                      ),
                      items: [
                        if (isSuper) ...[
                          const DropdownMenuItem(value: 'platform_owner', child: Text('Platform Owner')),
                          const DropdownMenuItem(value: 'super_admin', child: Text('Super Admin')),
                        ],
                        const DropdownMenuItem(value: 'platform_admin', child: Text('Platform Administrator')),
                        const DropdownMenuItem(value: 'identity_ops', child: Text('Identity Operations')),
                        const DropdownMenuItem(value: 'security_admin', child: Text('Security Administrator')),
                        const DropdownMenuItem(value: 'app_manager', child: Text('Application Manager')),
                        const DropdownMenuItem(value: 'auditor', child: Text('Auditor')),
                        const DropdownMenuItem(value: 'admin', child: Text('Admin')),
                      ],
                      onChanged: (val) {
                        if (val != null) setDialogState(() => selectedRole = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: passwordController,
                      obscureText: obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Password *',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(obscurePassword ? Icons.visibility_off : Icons.visibility),
                          onPressed: () => setDialogState(() => obscurePassword = !obscurePassword),
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return 'Password is required';
                        if (val.trim().length < 8) return 'Password must be at least 8 characters';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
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
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => isSaving = true);
                      try {
                        final payload = {
                          'display_name': nameController.text.trim(),
                          'email': emailController.text.trim(),
                          'role': selectedRole,
                          'password': passwordController.text.trim(),
                          if (phoneController.text.trim().isNotEmpty)
                            'phone': phoneController.text.trim(),
                        };

                        await ref.read(userServiceProvider).createUser(payload);
                        ref.invalidate(adminUserListProvider);
                        if (context.mounted) {
                          Navigator.of(dialogContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Admin user created successfully.'),
                              backgroundColor: AppTheme.success,
                            ),
                          );
                        }
                      } catch (e) {
                        setDialogState(() => isSaving = false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to create admin user: $e'),
                              backgroundColor: AppTheme.error,
                            ),
                          );
                        }
                      }
                    },
              child: isSaving
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Create Admin'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAssignRoleDialog(BuildContext context, User user, String lang) {
    String selectedRole = user.role.isNotEmpty && user.role != 'user' ? user.role : 'platform_admin';
    bool isSaving = false;
    final isSuper = ref.read(currentUserProvider)?.isSuperAdmin ?? false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(L10n.get('Assign User Role', lang)),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${L10n.get("User", lang)}: ${user.displayName} (${user.email ?? user.id})'),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedRole,
                  decoration: InputDecoration(
                    labelText: L10n.get('Role', lang),
                    prefixIcon: const Icon(Icons.admin_panel_settings),
                  ),
                  items: [
                    if (isSuper) ...[
                      const DropdownMenuItem(value: 'platform_owner', child: Text('Platform Owner')),
                      const DropdownMenuItem(value: 'super_admin', child: Text('Super Admin')),
                    ],
                    const DropdownMenuItem(value: 'platform_admin', child: Text('Platform Administrator')),
                    const DropdownMenuItem(value: 'identity_ops', child: Text('Identity Operations')),
                    const DropdownMenuItem(value: 'security_admin', child: Text('Security Administrator')),
                    const DropdownMenuItem(value: 'app_manager', child: Text('Application Manager')),
                    const DropdownMenuItem(value: 'auditor', child: Text('Auditor')),
                    const DropdownMenuItem(value: 'admin', child: Text('Admin')),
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
                        ref.invalidate(adminUserListProvider);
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

  void _showSetPasswordDialog(BuildContext context, User user, String lang) {
    final passwordController = TextEditingController();
    bool isSaving = false;
    bool obscure = true;

    showDialog(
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
                Text('${L10n.get("User", lang)}: ${user.displayName} (${user.email ?? user.id})'),
                const SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  obscureText: obscure,
                  decoration: InputDecoration(
                    labelText: L10n.get('New Password', lang),
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(obscure ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setDialogState(() => obscure = !obscure),
                    ),
                  ),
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
                      final newPw = passwordController.text.trim();
                      if (newPw.length < 8) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Password must be at least 8 characters long'),
                            backgroundColor: AppTheme.warning,
                          ),
                        );
                        return;
                      }
                      setDialogState(() => isSaving = true);
                      try {
                        await ref.read(userServiceProvider).setPassword(user.id, newPw);
                        if (context.mounted) {
                          Navigator.of(dialogContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(L10n.get('Password updated successfully.', lang)),
                              backgroundColor: AppTheme.success,
                            ),
                          );
                        }
                      } catch (e) {
                        setDialogState(() => isSaving = false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${L10n.get('Failed to update password', lang)}: $e'),
                              backgroundColor: AppTheme.error,
                            ),
                          );
                        }
                      }
                    },
              child: isSaving
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(L10n.get('Save', lang)),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, User user, String lang) {
    final nameController = TextEditingController(text: user.name ?? '');
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(L10n.get('Edit Profile', lang)),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: L10n.get('Display Name', lang),
                    prefixIcon: const Icon(Icons.person),
                  ),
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
                        await ref.read(userServiceProvider).updateUser(
                          user.id,
                          {'display_name': nameController.text.trim()},
                        );
                        ref.invalidate(adminUserListProvider);
                        if (context.mounted) {
                          Navigator.of(dialogContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(L10n.get('Profile updated successfully.', lang)),
                              backgroundColor: AppTheme.success,
                            ),
                          );
                        }
                      } catch (e) {
                        setDialogState(() => isSaving = false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${L10n.get('Failed to update profile', lang)}: $e'),
                              backgroundColor: AppTheme.error,
                            ),
                          );
                        }
                      }
                    },
              child: isSaving
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(L10n.get('Save', lang)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmRevokeAdmin(BuildContext context, User user, String lang) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Revoke Admin Access'),
        content: Text('Are you sure you want to revoke admin access for ${user.displayName}? They will no longer be able to log in to the admin portal.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(L10n.get('Cancel', lang)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Revoke Access'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await ref.read(userServiceProvider).revokeAdminUser(user.id);
        ref.invalidate(adminUserListProvider);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Admin access revoked successfully.'),
              backgroundColor: AppTheme.success,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to revoke admin access: $e'),
              backgroundColor: AppTheme.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _confirmDeleteAdmin(BuildContext context, User user, String lang) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Admin User'),
        content: Text('Are you sure you want to delete ${user.displayName}? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(L10n.get('Cancel', lang)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await ref.read(userServiceProvider).deleteAdminUser(user.id);
        ref.invalidate(adminUserListProvider);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Admin user deleted successfully.'),
              backgroundColor: AppTheme.success,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete admin user: $e'),
              backgroundColor: AppTheme.error,
            ),
          );
        }
      }
    }
  }

  String _formatRoleLabel(String role) {
    switch (role) {
      case 'platform_owner':
        return 'Platform Owner';
      case 'platform_admin':
        return 'Platform Admin';
      case 'identity_ops':
        return 'Identity Ops';
      case 'security_admin':
        return 'Security Admin';
      case 'app_manager':
        return 'App Manager';
      case 'auditor':
        return 'Auditor';
      case 'super_admin':
        return 'Super Admin';
      case 'admin':
        return 'Admin';
      default:
        return role.isNotEmpty ? role : 'Admin';
    }
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'platform_owner':
      case 'super_admin':
        return Colors.red;
      case 'platform_admin':
      case 'admin':
        return AppTheme.primaryBlue;
      case 'security_admin':
        return Colors.purple;
      case 'identity_ops':
        return Colors.teal;
      case 'app_manager':
        return Colors.orange;
      case 'auditor':
        return Colors.grey.shade700;
      default:
        return AppTheme.primaryBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(adminUserListProvider);
    final params = ref.watch(adminUserListParamsProvider);
    final settingsState = ref.watch(settingsProvider);
    final lang = settingsState.settings['default_language'] as String? ?? 'en';

    return Column(
      children: [
        SearchFilterBar(
          searchHint: L10n.get('Search admin users by email, name, or ID...', lang),
          onSearchChanged: (value) {
            ref.read(adminUserListParamsProvider.notifier).state =
                params.copyWith(search: value, page: 1);
          },
          filters: [
            FilterDropdown(
              label: L10n.get('Status', lang),
              value: params.status,
              items: [
                DropdownMenuItem(value: 'active', child: Text(L10n.get('Active', lang))),
                DropdownMenuItem(value: 'suspended', child: Text(L10n.get('Suspended', lang))),
              ],
              onChanged: (value) {
                ref.read(adminUserListParamsProvider.notifier).state =
                    params.copyWith(status: value, page: 1);
              },
            ),
          ],
          onClearFilters: () {
            ref.read(adminUserListParamsProvider.notifier).state = UserListParams(isAdmin: true);
          },
        ),
        Expanded(
          child: statsAsync.when(
            data: (response) => _buildTable(context, response, lang),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Error: $e', style: const TextStyle(color: AppTheme.error)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTable(BuildContext context, PaginatedResponse<User> response, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final params = ref.watch(adminUserListParamsProvider);
    final currentUser = ref.watch(currentUserProvider);
    final canManageAdmins = currentUser?.canManageAdmins ?? false;
    final canAssignRole = currentUser?.canAssignRole ?? false;
    final canResetPassword = currentUser?.canResetPassword ?? false;
    final canManageUsers = currentUser?.canManageUsers ?? false;
    final canDeleteUsers = currentUser?.canDeleteUsers ?? false;
    final canCustomizeRoles = (currentUser?.canCustomizeRoles ?? false) || (currentUser?.canViewUsers ?? false);

    Widget actionsMenu(User user) {
      final menuItems = <PopupMenuEntry<String>>[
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

      if (canAssignRole) {
        menuItems.add(
          const PopupMenuItem(
            value: 'role',
            child: Row(
              children: [
                Icon(Icons.security, size: 18, color: AppTheme.primaryBlue),
                SizedBox(width: 8),
                Text('Change Admin Role'),
              ],
            ),
          ),
        );
      }

      if (canResetPassword) {
        menuItems.add(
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

      if (canManageUsers) {
        menuItems.add(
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

      if (canManageUsers) {
        menuItems.add(
          const PopupMenuItem(
            value: 'revoke',
            child: Row(
              children: [
                Icon(Icons.block, size: 18, color: Colors.orange),
                SizedBox(width: 8),
                Text('Revoke Access', style: TextStyle(color: Colors.orange)),
              ],
            ),
          ),
        );
      }

      if (canDeleteUsers) {
        menuItems.add(
          const PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete_outline, size: 18, color: AppTheme.error),
                SizedBox(width: 8),
                Text('Delete', style: TextStyle(color: AppTheme.error)),
              ],
            ),
          ),
        );
      }

      return PopupMenuButton<String>(
        icon: const Icon(Icons.more_vert, size: 20),
        itemBuilder: (context) => menuItems,
        onSelected: (value) {
          if (value == 'view') {
            widget.onUserSelected?.call(user.id);
          } else if (value == 'role') {
            _showAssignRoleDialog(context, user, lang);
          } else if (value == 'password') {
            _showSetPasswordDialog(context, user, lang);
          } else if (value == 'edit') {
            _showEditProfileDialog(context, user, lang);
          } else if (value == 'revoke') {
            _confirmRevokeAdmin(context, user, lang);
          } else if (value == 'delete') {
            _confirmDeleteAdmin(context, user, lang);
          }
        },
      );
    }

    return SingleChildScrollView(
      padding: context.pagePadding,
      child: DataTableCard(
        title: 'Admin Users',
        subtitle: '${response.total} platform administrators',
        trailing: Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (canCustomizeRoles)
              OutlinedButton.icon(
                onPressed: () => RolesMatrixDialog.show(context),
                icon: const Icon(Icons.shield_outlined, size: 18),
                label: const Text('Roles & Permissions'),
              ),
            if (canManageAdmins)
              FilledButton.icon(
                onPressed: () => _showAddAdminDialog(context, lang),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Admin'),
              ),
          ],
        ),
        onRefresh: () => ref.invalidate(adminUserListProvider),
        currentPage: response.page,
        totalPages: response.lastPage,
        onPageChanged: (page) {
          ref.read(adminUserListParamsProvider.notifier).state =
              params.copyWith(page: page);
        },
        mobileRows: response.data
            .map(
              (user) => MobileTableRow(
                title: user.displayName,
                subtitle: user.email,
                onTap: () => widget.onUserSelected?.call(user.id),
                leading: CircleAvatar(
                  radius: 18,
                  backgroundColor: _getRoleColor(user.role).withValues(alpha: 0.15),
                  child: Text(
                    user.displayName.isNotEmpty ? user.displayName[0].toUpperCase() : 'A',
                    style: TextStyle(
                      color: _getRoleColor(user.role),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                badges: [
                  StatusBadge(
                    label: user.statusLabel,
                    variant: user.status == 'active' ? BadgeVariant.success : BadgeVariant.error,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getRoleColor(user.role).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _getRoleColor(user.role).withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      _formatRoleLabel(user.role),
                      style: TextStyle(
                        color: _getRoleColor(user.role),
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      user.mfaEnabled ? 'MFA: On' : 'MFA: Off',
                      style: TextStyle(
                        fontSize: 11,
                        color: user.mfaEnabled ? AppTheme.success : Colors.grey,
                      ),
                    ),
                  ),
                ],
                trailing: actionsMenu(user),
              ),
            )
            .toList(),
        columns: [
          DataColumn(label: Text(L10n.get('User', lang))),
          DataColumn(label: Text(L10n.get('Status', lang))),
          const DataColumn(label: Text('Role')),
          const DataColumn(label: Text('MFA')),
          DataColumn(label: Text(L10n.get('Actions', lang))),
        ],
        rows: response.data.map((user) {
          final roleColor = _getRoleColor(user.role);
          return DataRow(
            cells: [
              DataCell(
                InkWell(
                  onTap: () => widget.onUserSelected?.call(user.id),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: roleColor.withValues(alpha: 0.15),
                          child: Text(
                            user.displayName.isNotEmpty ? user.displayName[0].toUpperCase() : 'A',
                            style: TextStyle(
                              color: roleColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.displayName,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                            if (user.email != null)
                              Text(
                                user.email!,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? Colors.white60 : Colors.black54,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              DataCell(StatusBadge(label: user.statusLabel, variant: user.status == 'active' ? BadgeVariant.success : BadgeVariant.error)),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: roleColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: roleColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    _formatRoleLabel(user.role),
                    style: TextStyle(
                      color: roleColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      user.mfaEnabled ? Icons.check_circle : Icons.cancel,
                      size: 16,
                      color: user.mfaEnabled ? AppTheme.success : Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(user.mfaEnabled ? 'Enabled' : 'Disabled', style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              DataCell(actionsMenu(user)),
            ],
          );
        }).toList(),
      ),
    );
  }
}
