import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'theme/app_theme.dart';
import 'widgets/widgets.dart';
import 'screens/screens.dart';
import 'data/providers/providers.dart';
import 'services/auth_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: KccIdDashboardApp()));
}

class KccIdDashboardApp extends ConsumerStatefulWidget {
  const KccIdDashboardApp({super.key});

  @override
  ConsumerState<KccIdDashboardApp> createState() => _KccIdDashboardAppState();
}

class _KccIdDashboardAppState extends ConsumerState<KccIdDashboardApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KCC ID Dashboard',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: _themeMode,
      home: _AppShell(
        themeMode: _themeMode,
        onThemeToggle: (isDark) {
          setState(() {
            _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
          });
        },
      ),
    );
  }
}

class _AppShell extends ConsumerStatefulWidget {
  final ThemeMode themeMode;
  final ValueChanged<bool> onThemeToggle;

  const _AppShell({
    required this.themeMode,
    required this.onThemeToggle,
  });

  @override
  ConsumerState<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<_AppShell> {
  int _selectedIndex = 0;
  String? _selectedUserId;
  bool _isAuthenticated = false;
  AdminUser? _currentUser;

  List<String> _pageTitles(String languageCode) {
    if (languageCode == 'zh') {
      return const [
        '仪表盘',
        '用户',
        '客户端应用',
        '认证',
        '会话',
        '安全',
        '审计日志',
        '设置',
      ];
    }

    return const [
      'Dashboard',
      'Users',
      'Client Apps',
      'Authentication',
      'Sessions',
      'Security',
      'Audit Logs',
      'Settings',
    ];
  }

  String _userDetailsTitle(String languageCode) {
    return languageCode == 'zh' ? '用户详情' : 'User Details';
  }

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final authService = AuthService();
    await authService.initialize();
    if (mounted) {
      setState(() {
        _isAuthenticated = authService.isAuthenticated;
        _currentUser = authService.currentUser;
      });
    }
  }

  void _handleLoginSuccess() {
    final authService = AuthService();
    setState(() {
      _isAuthenticated = true;
      _currentUser = authService.currentUser;
    });
  }

  Future<void> _handleSignOut() async {
    await ref.read(authNotifierProvider.notifier).signOut();
    setState(() {
      _isAuthenticated = false;
      _currentUser = null;
      _selectedIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAuthenticated) {
      return LoginScreen(onLoginSuccess: _handleLoginSuccess);
    }

    final settingsState = ref.watch(settingsProvider);
    final languageCode =
        settingsState.settings['default_language'] as String? ?? 'en';
    final pageTitles = _pageTitles(languageCode);

    return DashboardShell(
      title: _selectedUserId != null
          ? _userDetailsTitle(languageCode)
          : pageTitles[_selectedIndex],
      selectedIndex: _selectedIndex,
      navigationLabels: pageTitles,
      onNavigate: (index) {
        setState(() {
          _selectedIndex = index;
          _selectedUserId = null;
        });
      },
      user: _currentUser,
      onSignOut: _handleSignOut,
      onThemeToggle: widget.onThemeToggle,
      isDarkMode: widget.themeMode == ThemeMode.dark,
      child: _buildCurrentPage(),
    );
  }

  Widget _buildCurrentPage() {
    if (_selectedUserId != null) {
      return UserDetailScreen(
        userId: _selectedUserId!,
        onBack: () {
          setState(() {
            _selectedUserId = null;
          });
        },
      );
    }

    switch (_selectedIndex) {
      case 0:
        return const DashboardScreen();
      case 1:
        return UsersScreen(
          onUserSelected: (userId) {
            setState(() {
              _selectedUserId = userId;
            });
          },
        );
      case 2:
        return const ClientAppsScreen();
      case 3:
        return const AuthenticationScreen();
      case 4:
        return const SessionsScreen();
      case 5:
        return const SecurityScreen();
      case 6:
        return const AuditLogsScreen();
      case 7:
        return const SettingsScreen();
      default:
        return const DashboardScreen();
    }
  }
}
