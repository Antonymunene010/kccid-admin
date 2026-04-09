import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../config/l10n.dart';

class TopBar extends StatelessWidget {
  final String title;
  final AdminUser? user;
  final VoidCallback onSignOut;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ThemeMode themeMode;
  final String lang;
  final Widget? trailing;

  const TopBar({
    super.key,
    required this.title,
    this.user,
    required this.onSignOut,
    required this.onThemeModeChanged,
    required this.themeMode,
    required this.lang,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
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
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
            ),
          ),
          const Spacer(),
          if (trailing != null) ...[
            trailing!,
            const SizedBox(width: 16),
          ],
          _buildSearchButton(isDark),
          const SizedBox(width: 8),
          _buildNotificationButton(isDark),
          const SizedBox(width: 8),
          _buildThemeToggle(isDark),
          const SizedBox(width: 16),
          _buildUserMenu(context, isDark, lang),
        ],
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
      child: Icon(
        _themeIconForMode(themeMode),
        color: isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
      ),
    );
  }

  Widget _buildUserMenu(BuildContext context, bool isDark, String lang) {
    return PopupMenuButton<String>(
      offset: const Offset(0, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                user?.name.isNotEmpty == true
                    ? user!.name[0].toUpperCase()
                    : user?.email[0].toUpperCase() ?? 'A',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.name.isNotEmpty == true ? user!.name : 'Admin',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color:
                        isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                  ),
                ),
                Text(
                  user?.email ?? '',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.keyboard_arrow_down,
              size: 18,
              color:
                  isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
            ),
          ],
        ),
      ),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'profile',
          child: Row(
            children: [
              Icon(
                Icons.person_outline,
                size: 18,
                color:
                    isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
              ),
              const SizedBox(width: 12),
              Text(L10n.get('Profile', lang)),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'settings',
          child: Row(
            children: [
              Icon(
                Icons.settings_outlined,
                size: 18,
                color:
                    isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
              ),
              const SizedBox(width: 12),
              Text(L10n.get('Settings', lang)),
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
      'subtitle': 'Multiple login failures detected for kccid_admin from unknown IP.'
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
    // Normally you would pop the menu after a state change but PopupMenuButton rebuilds internally.
    // However, to keep it simple, we let the user manually click X and it disappears.
    // Oh wait, PopupMenuButton closes when ANY item is tapped!
    // If they click X, it closes. Next time they open it, it's gone. That's perfectly fine for a mock.
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      offset: const Offset(0, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      tooltip: L10n.get('Notifications', widget.lang),
      onSelected: _dismissNotification,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(
            Icons.notifications_outlined,
            color: widget.isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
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
                  color: widget.isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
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
                color: widget.isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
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
                            color: widget.isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          L10n.get(notify['subtitle']!, widget.lang),
                          style: TextStyle(
                            fontSize: 12,
                            color: widget.isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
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
                    color: widget.isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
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
