import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme/app_theme.dart';
import 'widgets/widgets.dart';
import 'screens/screens.dart';
import 'data/providers/providers.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'config/l10n.dart';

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
  static const _themeModeKey = 'theme_mode';
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final savedMode = prefs.getString(_themeModeKey) ?? 'system';

    if (!mounted) {
      return;
    }

    setState(() {
      _themeMode = switch (savedMode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    });
  }

  Future<void> _setThemeMode(ThemeMode themeMode) async {
    final prefs = await SharedPreferences.getInstance();
    final value = switch (themeMode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };

    await prefs.setString(_themeModeKey, value);

    if (!mounted) {
      return;
    }

    setState(() {
      _themeMode = themeMode;
    });
  }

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
        onThemeModeChanged: _setThemeMode,
      ),
    );
  }
}

class _AppShell extends ConsumerStatefulWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  const _AppShell({
    required this.themeMode,
    required this.onThemeModeChanged,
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

  List<String> _pageTitles(String lang) {
    return [
      L10n.get('Dashboard', lang),
      L10n.get('Users', lang),
      L10n.get('Client Apps', lang),
      L10n.get('Authentication', lang),
      L10n.get('Sessions', lang),
      L10n.get('Security', lang),
      L10n.get('Audit Logs', lang),
      L10n.get('Admin Users', lang),
      L10n.get('Settings', lang),
    ];
  }

  String _userDetailsTitle(String lang) {
    return L10n.get('User Details', lang);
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
      themeMode: widget.themeMode,
      onThemeModeChanged: widget.onThemeModeChanged,
      lang: languageCode,
      child: _buildCurrentPage(currentUser),
    );
  }

  Widget _buildCurrentPage(AdminUser? currentUser) {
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
        if (currentUser?.canManageAdmins != true) {
          return const Center(child: Text('Access Denied'));
        }
        return AdminUsersScreen(
          onUserSelected: (userId) {
            setState(() {
              _selectedUserId = userId;
            });
          },
        );
      case 8:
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
