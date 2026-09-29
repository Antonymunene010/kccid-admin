import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../config/l10n.dart';
import '../services/auth_service.dart';

class SidebarItem {
  final String title;
  final IconData icon;
  final IconData? activeIcon;
  final String route;

  const SidebarItem({
    required this.title,
    required this.icon,
    this.activeIcon,
    required this.route,
  });
}

class Sidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final bool isCollapsed;
  final VoidCallback onToggleCollapse;
  final List<String>? itemTitles;
  final String lang;
  final bool showCollapseControl;
  final bool fillWidth;
  final bool canManageAdmins;
  final AdminUser? user;

  const Sidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    this.isCollapsed = false,
    required this.onToggleCollapse,
    this.itemTitles,
    required this.lang,
    this.showCollapseControl = true,
    this.fillWidth = false,
    this.canManageAdmins = true,
    this.user,
  });

  static const List<SidebarItem> items = [
    SidebarItem(
      title: 'Dashboard',
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard,
      route: '/dashboard',
    ),
    SidebarItem(
      title: 'Users',
      icon: Icons.people_outline,
      activeIcon: Icons.people,
      route: '/users',
    ),
    SidebarItem(
      title: 'Client Apps',
      icon: Icons.apps_outlined,
      activeIcon: Icons.apps,
      route: '/clients',
    ),
    SidebarItem(
      title: 'Authentication',
      icon: Icons.login_outlined,
      activeIcon: Icons.login,
      route: '/authentication',
    ),
    SidebarItem(
      title: 'Sessions',
      icon: Icons.devices_outlined,
      activeIcon: Icons.devices,
      route: '/sessions',
    ),
    SidebarItem(
      title: 'Security',
      icon: Icons.security_outlined,
      activeIcon: Icons.security,
      route: '/security',
    ),
    SidebarItem(
      title: 'Audit Logs',
      icon: Icons.history_outlined,
      activeIcon: Icons.history,
      route: '/audit-logs',
    ),
    SidebarItem(
      title: 'Access Control',
      icon: Icons.admin_panel_settings_outlined,
      activeIcon: Icons.admin_panel_settings,
      route: '/admin-users',
    ),
    SidebarItem(
      title: 'Settings',
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings,
      route: '/settings',
    ),
  ];

  List<SidebarItem> get currentItems {
    if (user == null) {
      return canManageAdmins
          ? items
          : items.where((i) => i.route != '/admin-users').toList();
    }
    return items.where((item) {
      switch (item.route) {
        case '/dashboard':
          return true;
        case '/users':
          return user!.canViewUsers;
        case '/clients':
          return user!.canViewClients;
        case '/authentication':
          return user!.canViewUsers;
        case '/sessions':
          return user!.canViewSessions;
        case '/security':
          return user!.canViewSecurity;
        case '/audit-logs':
          return user!.canViewAudit;
        case '/admin-users':
          return user!.canManageAdmins;
        case '/settings':
          return user!.canManageSettings;
        default:
          return true;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = isCollapsed ? 72.0 : 260.0;
    final displayItems = currentItems;

    final content = Column(
      children: [
        _buildHeader(isDark),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: displayItems.length,
            itemBuilder: (context, index) {
              return _buildNavItem(context, index, isDark, displayItems);
            },
          ),
        ),
        if (showCollapseControl) _buildCollapseButton(isDark),
      ],
    );

    if (fillWidth) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        ),
        child: content,
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: width,
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        border: Border(
          right: BorderSide(
            color: isDark ? AppTheme.darkBorder : AppTheme.border,
          ),
        ),
      ),
      child: content,
    );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(horizontal: isCollapsed ? 16 : 20),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppTheme.darkBorder : AppTheme.border,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text(
                'K',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          if (!isCollapsed) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'KCC ID',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppTheme.darkTextPrimary
                          : AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    L10n.get('Admin Dashboard', lang),
                    style: TextStyle(
                      fontSize: 12,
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
          ],
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index, bool isDark, List<SidebarItem> displayItems) {
    final item = displayItems[index];
    final originalIndex = items.indexOf(item);
    final targetIndex = originalIndex >= 0 ? originalIndex : index;
    final isSelected = selectedIndex == targetIndex;
    final title = itemTitles != null && itemTitles!.length > targetIndex
        ? itemTitles![targetIndex]
        : item.title;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: () => onItemSelected(targetIndex),
          borderRadius: BorderRadius.circular(8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: EdgeInsets.symmetric(
              horizontal: isCollapsed ? 12 : 16,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.primaryBlue.withValues(alpha: 0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: isCollapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                Icon(
                  isSelected ? (item.activeIcon ?? item.icon) : item.icon,
                  size: 22,
                  color: isSelected
                      ? AppTheme.primaryBlue
                      : isDark
                          ? AppTheme.darkTextSecondary
                          : AppTheme.textSecondary,
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected
                            ? AppTheme.primaryBlue
                            : isDark
                                ? AppTheme.darkTextPrimary
                                : AppTheme.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCollapseButton(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: isDark ? AppTheme.darkBorder : AppTheme.border,
          ),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onToggleCollapse,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: isCollapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                if (!isCollapsed) const SizedBox(width: 16),
                Icon(
                  isCollapsed
                      ? Icons.chevron_right_rounded
                      : Icons.chevron_left_rounded,
                  size: 22,
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.textSecondary,
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      L10n.get('Collapse', lang),
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
