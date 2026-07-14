import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../theme/breakpoints.dart';
import '../services/api_client.dart';
import '../config/l10n.dart';

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  final notifier = SettingsNotifier();

  ref.listen<AsyncValue<dynamic>>(authNotifierProvider, (previous, next) {
    final wasAuthenticated = previous?.valueOrNull != null;
    final isAuthenticated = next.valueOrNull != null;

    if (!wasAuthenticated && isAuthenticated) {
      notifier.ensureLoaded();
    }

    if (wasAuthenticated && !isAuthenticated) {
      notifier.reset();
    }
  });

  if (ref.read(authNotifierProvider).valueOrNull != null) {
    notifier.ensureLoaded();
  }

  return notifier;
});

class SettingsState {
  final bool isLoading;
  final String? error;
  final Map<String, dynamic> settings;

  SettingsState({
    this.isLoading = true,
    this.error,
    this.settings = const {},
  });

  SettingsState copyWith({
    bool? isLoading,
    String? error,
    Map<String, dynamic>? settings,
  }) {
    return SettingsState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      settings: settings ?? this.settings,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(SettingsState(isLoading: false));

  final _apiClient = ApiClient();
  bool _hasLoaded = false;
  bool _isLoadingRequest = false;

  Future<void> ensureLoaded() async {
    if (_hasLoaded || _isLoadingRequest) {
      return;
    }

    await loadSettings();
  }

  void reset() {
    _hasLoaded = false;
    _isLoadingRequest = false;
    state = SettingsState(isLoading: false);
  }

  Future<void> loadSettings() async {
    if (_isLoadingRequest) {
      return;
    }

    _isLoadingRequest = true;
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _apiClient.get('/kccid/v1/admin/settings');
      final settings = response['settings'] as Map<String, dynamic>? ?? {};
      _hasLoaded = true;
      state = state.copyWith(isLoading: false, settings: settings);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    } finally {
      _isLoadingRequest = false;
    }
  }

  Future<void> updateSetting(String key, dynamic value) async {
    final previousSettings = Map<String, dynamic>.from(state.settings);
    final newSettings = Map<String, dynamic>.from(state.settings);
    newSettings[key] = value;
    state = state.copyWith(settings: newSettings, error: null);

    try {
      final response = await _apiClient.put('/kccid/v1/admin/settings', body: {key: value});
      final settings = response['settings'] as Map<String, dynamic>? ?? newSettings;
      state = state.copyWith(settings: settings, error: null);
    } catch (e) {
      state = state.copyWith(settings: previousSettings, error: e.toString());
    }
  }
}

// Legacy _Tx class removed in favor of global L10n utility

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsState = ref.watch(settingsProvider);

    if (settingsState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final lang = settingsState.settings['default_language'] as String? ?? 'en';
    if (settingsState.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${L10n.get('Error', lang)}: ${settingsState.error}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () =>
                  ref.read(settingsProvider.notifier).loadSettings(),
              child: Text(L10n.get('Retry', lang)),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: context.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGeneralSettings(context, ref, settingsState.settings),
          const SizedBox(height: 24),
          _buildSecuritySettings(context, ref, settingsState.settings),
          const SizedBox(height: 24),
          _buildNotificationSettings(context, ref, settingsState.settings),
        ],
      ),
    );
  }

  Widget _buildGeneralSettings(BuildContext context, WidgetRef ref, Map<String, dynamic> settings) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentLanguage = settings['default_language'] as String? ?? 'en';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              L10n.get('General Settings', currentLanguage),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            _buildSettingItem(
              context,
              L10n.get('Application Name', currentLanguage),
              settings['app_name'] as String? ?? 'KCC ID',
              Icons.badge,
            ),
            _buildSettingItem(
              context,
              L10n.get('Default Language', currentLanguage),
              currentLanguage == 'en' ? 'English' : 'Chinese',
              Icons.language,
              trailing: DropdownButton<String>(
                value: currentLanguage,
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: 'en', child: Text('English')),
                  DropdownMenuItem(value: 'zh', child: Text('Chinese')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    ref.read(settingsProvider.notifier).updateSetting('default_language', value);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecuritySettings(BuildContext context, WidgetRef ref, Map<String, dynamic> settings) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentLanguage = settings['default_language'] as String? ?? 'en';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              L10n.get('Security Settings', currentLanguage),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            _buildToggleSetting(
              context,
              L10n.get('Auto-lock Accounts', currentLanguage),
              L10n.get('Lock accounts after 5 failed login attempts', currentLanguage),
              Icons.lock,
              settings['auto_lock_accounts'] as bool? ?? false,
              (value) => ref.read(settingsProvider.notifier).updateSetting('auto_lock_accounts', value),
            ),
            _buildSettingItem(
              context,
              L10n.get('Session Timeout', currentLanguage),
              '${settings['session_timeout'] ?? 30} minutes',
              Icons.timer,
            ),
            _buildSettingItem(
              context,
              L10n.get('Password Policy', currentLanguage),
              L10n.get('Min 8 chars, uppercase, number, special character required', currentLanguage),
              Icons.password,
            ),
            _buildToggleSetting(
              context,
              L10n.get('IP Allowlist', currentLanguage),
              L10n.get('Restrict admin access to specific IP addresses', currentLanguage),
              Icons.vpn_lock,
              settings['ip_allowlist_enabled'] as bool? ?? false,
              (value) => ref.read(settingsProvider.notifier).updateSetting('ip_allowlist_enabled', value),
            ),
            if (settings['ip_allowlist_enabled'] == true)
              Padding(
                padding: EdgeInsets.only(
                  left: context.isMobile ? 0 : 52,
                  bottom: 16,
                ),
                child: TextField(
                  controller: TextEditingController(text: settings['ip_allowlist_ips'] as String? ?? ''),
                  decoration: InputDecoration(
                    labelText: L10n.get('Allowed IPs (comma separated)', currentLanguage),
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onSubmitted: (value) {
                    ref.read(settingsProvider.notifier).updateSetting('ip_allowlist_ips', value);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationSettings(BuildContext context, WidgetRef ref, Map<String, dynamic> settings) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentLanguage = settings['default_language'] as String? ?? 'en';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              L10n.get('Notification Settings', currentLanguage),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            _buildToggleSetting(
              context,
              L10n.get('Security Alerts', currentLanguage),
              L10n.get('Receive alerts for suspicious activity', currentLanguage),
              Icons.warning,
              settings['security_alerts_enabled'] as bool? ?? false,
              (value) => ref.read(settingsProvider.notifier).updateSetting('security_alerts_enabled', value),
            ),
            _buildToggleSetting(
              context,
              L10n.get('New User Registrations', currentLanguage),
              L10n.get('Notify when new users register', currentLanguage),
              Icons.person_add,
              settings['new_user_notifications'] as bool? ?? false,
              (value) => ref.read(settingsProvider.notifier).updateSetting('new_user_notifications', value),
            ),
            _buildToggleSetting(
              context,
              L10n.get('System Health Alerts', currentLanguage),
              L10n.get('Notify when system issues are detected', currentLanguage),
              Icons.monitor_heart,
              settings['system_health_alerts'] as bool? ?? false,
              (value) => ref.read(settingsProvider.notifier).updateSetting('system_health_alerts', value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingItem(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon, {
    Widget? trailing,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 20,
              color: AppTheme.primaryBlue,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color:
                        isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _buildToggleSetting(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 20,
              color: AppTheme.primaryBlue,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color:
                        isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppTheme.primaryBlue,
          ),
        ],
      ),
    );
  }
}
