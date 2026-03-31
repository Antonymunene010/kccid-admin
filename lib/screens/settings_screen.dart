import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../services/api_client.dart';

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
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
  SettingsNotifier() : super(SettingsState()) {
    loadSettings();
  }

  final _apiClient = ApiClient();

  Future<void> loadSettings() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _apiClient.get('/kccid/v1/admin/settings');
      final settings = response['settings'] as Map<String, dynamic>? ?? {};
      state = state.copyWith(isLoading: false, settings: settings);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateSetting(String key, dynamic value) async {
    final previousSettings = Map<String, dynamic>.from(state.settings);
    final newSettings = Map<String, dynamic>.from(state.settings);
    newSettings[key] = value;
    state = state.copyWith(settings: newSettings);

    try {
      await _apiClient.put('/kccid/v1/admin/settings', body: {key: value});
    } catch (e) {
      state = state.copyWith(settings: previousSettings, error: e.toString());
    }
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsState = ref.watch(settingsProvider);

    if (settingsState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (settingsState.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Error: ${settingsState.error}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.read(settingsProvider.notifier).loadSettings(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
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
              'General Settings',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            _buildSettingItem(
              context,
              'Application Name',
              settings['app_name'] as String? ?? 'KCC ID',
              Icons.badge,
            ),
            _buildSettingItem(
              context,
              'Default Language',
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
            _buildSettingItem(
              context,
              'Timezone',
              settings['timezone'] as String? ?? 'UTC+3 (Africa/Nairobi)',
              Icons.schedule,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecuritySettings(BuildContext context, WidgetRef ref, Map<String, dynamic> settings) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Security Settings',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            _buildToggleSetting(
              context,
              'Auto-lock Accounts',
              'Lock accounts after 5 failed login attempts',
              Icons.lock,
              settings['auto_lock_accounts'] as bool? ?? false,
              (value) => ref.read(settingsProvider.notifier).updateSetting('auto_lock_accounts', value),
            ),
            _buildSettingItem(
              context,
              'Session Timeout',
              '${settings['session_timeout'] ?? 30} minutes',
              Icons.timer,
            ),
            _buildSettingItem(
              context,
              'Password Policy',
              settings['password_policy'] == 'strong' 
                  ? 'Strong (min 12 chars, special chars required)'
                  : 'Standard (min 8 chars)',
              Icons.password,
            ),
            _buildToggleSetting(
              context,
              'IP Allowlist',
              'Restrict admin access to specific IP addresses',
              Icons.vpn_lock,
              settings['ip_allowlist_enabled'] as bool? ?? false,
              (value) => ref.read(settingsProvider.notifier).updateSetting('ip_allowlist_enabled', value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationSettings(BuildContext context, WidgetRef ref, Map<String, dynamic> settings) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notification Settings',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            _buildToggleSetting(
              context,
              'Security Alerts',
              'Receive alerts for suspicious activity',
              Icons.warning,
              settings['security_alerts_enabled'] as bool? ?? false,
              (value) => ref.read(settingsProvider.notifier).updateSetting('security_alerts_enabled', value),
            ),
            _buildToggleSetting(
              context,
              'New User Registrations',
              'Notify when new users register',
              Icons.person_add,
              settings['new_user_notifications'] as bool? ?? false,
              (value) => ref.read(settingsProvider.notifier).updateSetting('new_user_notifications', value),
            ),
            _buildToggleSetting(
              context,
              'System Health Alerts',
              'Notify when system issues are detected',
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
              color: AppTheme.primaryBlue.withOpacity(0.1),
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
              color: AppTheme.primaryBlue.withOpacity(0.1),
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
