import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/providers/providers.dart';
import '../theme/app_theme.dart';
import '../theme/breakpoints.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../config/l10n.dart';

class TopBar extends StatelessWidget {
  final String title;
  final AdminUser? user;
  final VoidCallback onSignOut;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ThemeMode themeMode;
  final String lang;
  final Widget? trailing;
  final VoidCallback? onMenuPressed;
  final bool compact;

  const TopBar({
    super.key,
    required this.title,
    this.user,
    required this.onSignOut,
    required this.onThemeModeChanged,
    required this.themeMode,
    required this.lang,
    this.trailing,
    this.onMenuPressed,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final horizontalPad = context.isMobile ? 12.0 : 24.0;
    final showSearch = !compact && !context.isMobile;
    final showTrailing = trailing != null && !context.isMobile;

    return SafeArea(
      bottom: false,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: EdgeInsets.symmetric(horizontal: horizontalPad, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
          border: Border(
            bottom: BorderSide(
              color: isDark ? AppTheme.darkBorder : AppTheme.border,
            ),
          ),
        ),
        child: Row(
          children: [
            if (onMenuPressed != null) ...[
              IconButton(
                onPressed: onMenuPressed,
                tooltip: L10n.get('Menu', lang),
                icon: Icon(
                  Icons.menu,
                  color: isDark
                      ? AppTheme.darkTextPrimary
                      : AppTheme.textPrimary,
                ),
              ),
              const SizedBox(width: 4),
            ],
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: context.titleFontSize,
                  fontWeight: FontWeight.w600,
                  color:
                      isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (showTrailing) ...[
              Flexible(child: trailing!),
              const SizedBox(width: 8),
            ],
            if (showSearch) ...[
              _buildSearchButton(isDark),
              const SizedBox(width: 4),
            ],
            _buildNotificationButton(isDark),
            const SizedBox(width: 4),
            _buildTimezoneToggle(isDark),
            const SizedBox(width: 4),
            _buildThemeToggle(isDark),
            const SizedBox(width: 8),
            _buildUserMenu(context, isDark, lang),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchButton(bool isDark) {
    return IconButton(
      onPressed: () {},
      icon: Icon(
        Icons.search,
        color: isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
      ),
      tooltip: L10n.get('Search', lang),
    );
  }

  Widget _buildNotificationButton(bool isDark) {
    return _NotificationMenu(isDark: isDark, lang: lang);
  }

  IconData _themeIconForMode(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => Icons.brightness_auto_outlined,
      ThemeMode.light => Icons.light_mode_outlined,
      ThemeMode.dark => Icons.dark_mode_outlined,
    };
  }

  String _themeLabelForMode(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => L10n.get('System', lang),
      ThemeMode.light => L10n.get('Light', lang),
      ThemeMode.dark => L10n.get('Dark', lang),
    };
  }

  Widget _buildThemeToggle(bool isDark) {
    return PopupMenuButton<ThemeMode>(
      tooltip: L10n.get('Theme', lang),
      onSelected: onThemeModeChanged,
      itemBuilder: (context) => ThemeMode.values
          .map(
            (mode) => PopupMenuItem<ThemeMode>(
              value: mode,
              child: Row(
                children: [
                  if (themeMode == mode)
                    const Icon(Icons.check, size: 18)
                  else
                    const SizedBox(width: 18),
                  const SizedBox(width: 8),
                  Icon(_themeIconForMode(mode), size: 18),
                  const SizedBox(width: 8),
                  Text(_themeLabelForMode(mode)),
                ],
              ),
            ),
          )
          .toList(),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(
          _themeIconForMode(themeMode),
          color: isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
        ),
      ),
    );
  }

  Widget _buildTimezoneToggle(bool isDark) {
    return Consumer(
      builder: (context, ref, _) {
        final currentTz = ref.watch(timezoneProvider);
        return PopupMenuButton<DashboardTimezone>(
          tooltip: 'Select Display Timezone',
          offset: const Offset(0, 40),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          onSelected: (tz) => ref.read(timezoneProvider.notifier).setTimezone(tz),
          itemBuilder: (context) => DashboardTimezone.values
              .map(
                (tz) => PopupMenuItem<DashboardTimezone>(
                  value: tz,
                  child: Row(
                    children: [
                      if (currentTz == tz)
                        const Icon(Icons.check, size: 18, color: AppTheme.primaryBlue)
                      else
                        const SizedBox(width: 18),
                      const SizedBox(width: 8),
                      Text(
                        tz.label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: currentTz == tz ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkCard.withValues(alpha: 0.5) : AppTheme.lightBackground,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isDark ? AppTheme.darkBorder : AppTheme.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.public,
                  size: 15,
                  color: isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  currentTz.code,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down,
                  size: 16,
                  color: isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    bool isOldPasswordVisible = false;
    bool isNewPasswordVisible = false;
    bool isSaving = false;
    String newPwdValue = '';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final hasMinLength = newPwdValue.length >= 8;
          final hasUppercase = RegExp(r'[A-Z]').hasMatch(newPwdValue);
          final hasDigit = RegExp(r'[0-9]').hasMatch(newPwdValue);
          final hasSpecial = RegExp(r'[@$!%*?&#]').hasMatch(newPwdValue);
          final allPassed = hasMinLength && hasUppercase && hasDigit && hasSpecial;

          Widget ruleRow(String label, bool passed) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Icon(
                    passed ? Icons.check_circle : Icons.cancel,
                    size: 16,
                    color: passed ? Colors.green : Colors.red.shade300,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: passed ? Colors.green : Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Change Admin Password'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Reset password for ${user?.email ?? user?.name ?? "Admin"}.'),
                const SizedBox(height: 16),
                TextField(
                  controller: oldPasswordController,
                  obscureText: !isOldPasswordVisible,
                  decoration: InputDecoration(
                    labelText: 'Current (Old) Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(isOldPasswordVisible ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setDialogState(() => isOldPasswordVisible = !isOldPasswordVisible),
                      tooltip: isOldPasswordVisible ? 'Hide password' : 'Show password',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: newPasswordController,
                  obscureText: !isNewPasswordVisible,
                  onChanged: (v) => setDialogState(() => newPwdValue = v),
                  decoration: InputDecoration(
                    labelText: 'New Password',
                    prefixIcon: const Icon(Icons.lock_reset),
                    suffixIcon: IconButton(
                      icon: Icon(isNewPasswordVisible ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setDialogState(() => isNewPasswordVisible = !isNewPasswordVisible),
                      tooltip: isNewPasswordVisible ? 'Hide password' : 'Show password',
                    ),
                  ),
                ),
                if (newPwdValue.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  ruleRow('At least 8 characters', hasMinLength),
                  ruleRow('At least 1 uppercase letter (A-Z)', hasUppercase),
                  ruleRow('At least 1 digit (0-9)', hasDigit),
                  ruleRow('At least 1 special character (@\$!%*?&#)', hasSpecial),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: (isSaving || !allPassed)
                    ? null
                    : () async {
                        final oldPwd = oldPasswordController.text.trim();
                        if (oldPwd.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please enter your current password'), backgroundColor: AppTheme.error),
                          );
                          return;
                        }
                        setDialogState(() => isSaving = true);
                        try {
                          final service = UserService();
                          await service.changePassword(oldPwd, newPwdValue.trim());
                          if (context.mounted) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Password updated successfully'), backgroundColor: Colors.green),
                            );
                          }
                        } catch (e) {
                          setDialogState(() => isSaving = false);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Failed to update password: $e'), backgroundColor: AppTheme.error),
                            );
                          }
                        }
                      },
                child: isSaving
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Update Password'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showProfileDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppTheme.primaryBlue,
              child: Text(
                (user?.name.isNotEmpty == true ? user!.name[0] : 'A').toUpperCase(),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.name ?? 'Admin User', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(user?.email ?? '', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.badge_outlined),
              title: const Text('Role', style: TextStyle(fontSize: 12, color: Colors.grey)),
              subtitle: Text(user?.roles.isNotEmpty == true ? user!.roles.join(', ') : 'Super Admin', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.email_outlined),
              title: const Text('Email', style: TextStyle(fontSize: 12, color: Colors.grey)),
              subtitle: Text(user?.email ?? 'N/A', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.security),
              title: const Text('Status', style: TextStyle(fontSize: 12, color: Colors.grey)),
              subtitle: const Text('Active & Verified', style: TextStyle(fontSize: 14, color: Colors.green, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              _showChangePasswordDialog(context);
            },
            icon: const Icon(Icons.lock_reset, size: 18),
            label: const Text('Change Password'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.error),
            onPressed: () {
              Navigator.pop(ctx);
              onSignOut();
            },
            icon: const Icon(Icons.logout, size: 18),
            label: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  Widget _buildUserMenu(BuildContext context, bool isDark, String lang) {
    final showDetails = !compact && !context.isMobile;
    final name = user?.name.isNotEmpty == true ? user!.name : 'Admin';
    final email = user?.email ?? '';
    final initial = user?.name.isNotEmpty == true
        ? user!.name[0].toUpperCase()
        : (user?.email.isNotEmpty == true
            ? user!.email[0].toUpperCase()
            : 'A');

    return PopupMenuButton<String>(
      offset: const Offset(0, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: showDetails ? 12 : 6,
          vertical: 6,
        ),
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
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: AppTheme.primaryBlue,
              child: Text(
                initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (showDetails) ...[
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? AppTheme.darkTextPrimary
                            : AppTheme.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      email,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down,
                size: 18,
                color: isDark
                    ? AppTheme.darkTextSecondary
                    : AppTheme.textSecondary,
              ),
            ],
          ],
        ),
      ),
      itemBuilder: (context) => [
        if (!showDetails)
          PopupMenuItem(
            enabled: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppTheme.darkTextPrimary
                        : AppTheme.textPrimary,
                  ),
                ),
                if (email.isNotEmpty)
                  Text(
                    email,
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
        if (!showDetails) const PopupMenuDivider(),
        PopupMenuItem(
          value: 'profile',
          child: Row(
            children: [
              Icon(
                Icons.person_outline,
                size: 18,
                color: isDark
                    ? AppTheme.darkTextSecondary
                    : AppTheme.textSecondary,
              ),
              const SizedBox(width: 12),
              Text(L10n.get('Profile', lang)),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'change_password',
          child: Row(
            children: [
              Icon(
                Icons.lock_reset,
                size: 18,
                color: isDark
                    ? AppTheme.darkTextSecondary
                    : AppTheme.textSecondary,
              ),
              const SizedBox(width: 12),
              Text('Change Password'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'signout',
          child: Row(
            children: [
              Icon(
                Icons.logout,
                size: 18,
                color: AppTheme.error,
              ),
              const SizedBox(width: 12),
              Text(
                L10n.get('Sign out', lang),
                style: TextStyle(color: AppTheme.error),
              ),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        if (value == 'signout') {
          onSignOut();
        } else if (value == 'profile') {
          _showProfileDialog(context);
        } else if (value == 'change_password') {
          _showChangePasswordDialog(context);
        }
      },
    );
  }
}

class _NotificationMenu extends StatefulWidget {
  final bool isDark;
  final String lang;

  const _NotificationMenu({required this.isDark, required this.lang});

  @override
  State<_NotificationMenu> createState() => _NotificationMenuState();
}

class _NotificationMenuState extends State<_NotificationMenu> {
  final List<Map<String, String>> _notifications = [
    {
      'id': '1',
      'title': 'High Failure Rate Detected',
      'subtitle':
          'Multiple login failures detected for kccid_admin from unknown IP.'
    },
    {
      'id': '2',
      'title': 'New User Registration',
      'subtitle': 'User user@example.com registered successfully.'
    }
  ];

  void _dismissNotification(String id) {
    setState(() {
      _notifications.removeWhere((n) => n['id'] == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      offset: const Offset(0, 48),
      constraints: BoxConstraints(
        maxWidth: context.dialogWidth(preferred: 320),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      tooltip: L10n.get('Notifications', widget.lang),
      onSelected: _dismissNotification,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(
            Icons.notifications_outlined,
            color: widget.isDark
                ? AppTheme.darkTextSecondary
                : AppTheme.textSecondary,
          ),
          if (_notifications.isNotEmpty)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppTheme.error,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
      itemBuilder: (context) {
        if (_notifications.isEmpty) {
          return [
            PopupMenuItem(
              enabled: false,
              child: Text(
                L10n.get('No new notifications', widget.lang),
                style: TextStyle(
                  color: widget.isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.textSecondary,
                ),
              ),
            ),
          ];
        }

        final items = <PopupMenuEntry<String>>[
          PopupMenuItem(
            enabled: false,
            child: Text(
              L10n.get('Recent Notifications', widget.lang),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: widget.isDark
                    ? AppTheme.darkTextPrimary
                    : AppTheme.textPrimary,
              ),
            ),
          ),
          const PopupMenuDivider(),
        ];

        for (int i = 0; i < _notifications.length; i++) {
          final notify = _notifications[i];
          items.add(
            PopupMenuItem(
              value: notify['id'],
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          L10n.get(notify['title']!, widget.lang),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: widget.isDark
                                ? AppTheme.darkTextPrimary
                                : AppTheme.textPrimary,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          L10n.get(notify['subtitle']!, widget.lang),
                          style: TextStyle(
                            fontSize: 12,
                            color: widget.isDark
                                ? AppTheme.darkTextSecondary
                                : AppTheme.textSecondary,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.close,
                    size: 16,
                    color: widget.isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.textSecondary,
                  ),
                ],
              ),
            ),
          );

          if (i < _notifications.length - 1) {
            items.add(const PopupMenuDivider());
          }
        }

        return items;
      },
    );
  }
}
