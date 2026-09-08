import 'package:flutter/material.dart';
import 'sidebar.dart';
import 'top_bar.dart';
import 'desktop_experience_banner.dart';
import '../services/auth_service.dart';
import '../theme/breakpoints.dart';
import '../theme/app_theme.dart';

class DashboardShell extends StatefulWidget {
  final Widget child;
  final String title;
  final int selectedIndex;
  final ValueChanged<int> onNavigate;
  final List<String>? navigationLabels;
  final AdminUser? user;
  final VoidCallback onSignOut;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ThemeMode themeMode;
  final String lang;
  final Widget? trailing;

  const DashboardShell({
    super.key,
    required this.child,
    required this.title,
    required this.selectedIndex,
    required this.onNavigate,
    this.navigationLabels,
    this.user,
    required this.onSignOut,
    required this.onThemeModeChanged,
    required this.themeMode,
    required this.lang,
    this.trailing,
  });

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  bool _isSidebarCollapsed = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _handleNavigate(int index) {
    widget.onNavigate(index);
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final useDrawer = context.useDrawerNav;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (useDrawer) {
      return Scaffold(
        key: _scaffoldKey,
        drawer: Drawer(
          width: 280,
          backgroundColor:
              isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
          child: SafeArea(
            child: Sidebar(
              selectedIndex: widget.selectedIndex,
              onItemSelected: _handleNavigate,
              itemTitles: widget.navigationLabels,
              isCollapsed: false,
              lang: widget.lang,
              onToggleCollapse: () {},
              showCollapseControl: false,
              fillWidth: true,
              canManageAdmins: widget.user?.canManageAdmins ?? false,
              user: widget.user,
            ),
          ),
        ),
        body: Column(
          children: [
            const DesktopExperienceBanner(),
            TopBar(
              title: widget.title,
              user: widget.user,
              onSignOut: widget.onSignOut,
              onThemeModeChanged: widget.onThemeModeChanged,
              themeMode: widget.themeMode,
              lang: widget.lang,
              trailing: widget.trailing,
              onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
              compact: true,
            ),
            Expanded(child: widget.child),
          ],
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          const DesktopExperienceBanner(),
          Expanded(
            child: Row(
              children: [
                Sidebar(
                  selectedIndex: widget.selectedIndex,
                  onItemSelected: widget.onNavigate,
                  itemTitles: widget.navigationLabels,
                  isCollapsed: _isSidebarCollapsed,
                  lang: widget.lang,
                  canManageAdmins: widget.user?.canManageAdmins ?? false,
                  user: widget.user,
                  onToggleCollapse: () {
                    setState(() {
                      _isSidebarCollapsed = !_isSidebarCollapsed;
                    });
                  },
                ),
                Expanded(
                  child: Column(
                    children: [
                      TopBar(
                        title: widget.title,
                        user: widget.user,
                        onSignOut: widget.onSignOut,
                        onThemeModeChanged: widget.onThemeModeChanged,
                        themeMode: widget.themeMode,
                        lang: widget.lang,
                        trailing: widget.trailing,
                        compact: context.isTablet,
                      ),
                      Expanded(child: widget.child),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
