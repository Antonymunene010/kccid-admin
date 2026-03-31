import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'theme/app_theme.dart';
import 'widgets/widgets.dart';
import 'screens/screens.dart';
import 'data/providers/providers.dart';
import 'services/api_client.dart';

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

  @override
  void initState() {
    super.initState();
    // Wire the ApiClient 401 hook so expired tokens sign the admin out immediately.
    ApiClient.onUnauthorized = _handleUnauthorized;
  }

  @override
  void dispose() {
    ApiClient.onUnauthorized = null;
    super.dispose();
  }

  void _handleUnauthorized() {
    // Don't trigger if we're already signed out.
    final authState = ref.read(authNotifierProvider);
    if (authState.valueOrNull == null) return;
    ref.read(authNotifierProvider.notifier).signOut();
  }

  Future<void> _handleSignOut() async {
    await ref.read(authNotifierProvider.notifier).signOut();
    setState(() {
      _selectedIndex = 0;
      _selectedUserId = null;
    });
  }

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
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);

    // Loading: show a blank screen while the auth service initializes.
    if (authState.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final currentUser = authState.valueOrNull;

    if (currentUser == null) {
      return LoginScreen(
        onLoginSuccess: () {
          // authNotifierProvider already holds the new user — no setState needed.
          setState(() {
            _selectedIndex = 0;
            _selectedUserId = null;
          });
        },
      );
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
      user: currentUser,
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
        return DashboardScreen(
          onViewAllActivity: () {
            setState(() => _selectedIndex = 6);
          },
        );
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
        return DashboardScreen(
          onViewAllActivity: () {
            setState(() => _selectedIndex = 6);
          },
        );
    }
  }
}
