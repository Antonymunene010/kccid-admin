import 'package:flutter/material.dart';
import 'sidebar.dart';
import 'top_bar.dart';
import '../services/auth_service.dart';

class DashboardShell extends StatefulWidget {
  final Widget child;
  final String title;
  final int selectedIndex;
  final ValueChanged<int> onNavigate;
  final List<String>? navigationLabels;
  final AdminUser? user;
  final VoidCallback onSignOut;
  final ValueChanged<bool> onThemeToggle;
  final bool isDarkMode;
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
    required this.onThemeToggle,
    required this.isDarkMode,
    required this.lang,
    this.trailing,
  });

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  bool _isSidebarCollapsed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          Sidebar(
            selectedIndex: widget.selectedIndex,
            onItemSelected: widget.onNavigate,
            itemTitles: widget.navigationLabels,
            isCollapsed: _isSidebarCollapsed,
            lang: widget.lang,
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
                  onThemeToggle: widget.onThemeToggle,
                  isDarkMode: widget.isDarkMode,
                  lang: widget.lang,
                  trailing: widget.trailing,
                ),
                Expanded(
                  child: widget.child,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
