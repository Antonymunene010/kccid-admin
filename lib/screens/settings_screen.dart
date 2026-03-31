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

class _Tx {
  static const Map<String, Map<String, String>> strings = {
    'en': {
      'General Settings': 'General Settings',
      'Application Name': 'Application Name',
      'Default Language': 'Default Language',
      'Security Settings': 'Security Settings',
      'Auto-lock Accounts': 'Auto-lock Accounts',
      'Lock accounts after 5 failed login attempts': 'Lock accounts after 5 failed login attempts',
      'Session Timeout': 'Session Timeout',
      'Password Policy': 'Password Policy',
      'Min 8 chars, uppercase, number, special character required': 'Min 8 chars, uppercase, number, special character required',
      'IP Allowlist': 'IP Allowlist',
      'Restrict admin access to specific IP addresses': 'Restrict admin access to specific IP addresses',
      'Notification Settings': 'Notification Settings',
      'Security Alerts': 'Security Alerts',
      'Receive alerts for suspicious activity': 'Receive alerts for suspicious activity',
      'New User Registrations': 'New User Registrations',
      'Notify when new users register': 'Notify when new users register',
      'System Health Alerts': 'System Health Alerts',
      'Notify when system issues are detected': 'Notify when system issues are detected',
      'Allowed IPs (comma separated)': 'Allowed IPs (comma separated)',
    },
    'zh': {
      'General Settings': '常规设置',
      'Application Name': '应用名称',
      'Default Language': '默认语言',
      'Security Settings': '安全设置',
      'Auto-lock Accounts': '自动锁定账户',
      'Lock accounts after 5 failed login attempts': '登录失败5次后锁定账户',
      'Session Timeout': '会话超时',
      'Password Policy': '密码策略',
      'Min 8 chars, uppercase, number, special character required': '最少8个字符，需要大写、数字和特殊字符',
      'IP Allowlist': 'IP 白名单',
      'Restrict admin access to specific IP addresses': '限制特定IP访问',
      'Notification Settings': '通知设置',
      'Security Alerts': '安全报警',
      'Receive alerts for suspicious activity': '接收可疑活动报警',
      'New User Registrations': '新用户注册',
      'Notify when new users register': '新用户注册时通知',
      'System Health Alerts': '系统健康报警',
      'Notify when system issues are detected': '检测到系统问题时通知',
      'Allowed IPs (comma separated)': '允许的IP (逗号分隔)',
    }
  };
  static String get(String key, String lang) => strings[lang]?[key] ?? strings['en']?[key] ?? key;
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
              _Tx.get('General Settings', currentLanguage),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            _buildSettingItem(
              context,
              _Tx.get('Application Name', currentLanguage),
              settings['app_name'] as String? ?? 'KCC ID',
              Icons.badge,
            ),
            _buildSettingItem(
              context,
              _Tx.get('Default Language', currentLanguage),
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
              _Tx.get('Security Settings', currentLanguage),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            _buildToggleSetting(
              context,
              _Tx.get('Auto-lock Accounts', currentLanguage),
              _Tx.get('Lock accounts after 5 failed login attempts', currentLanguage),
              Icons.lock,
              settings['auto_lock_accounts'] as bool? ?? false,
              (value) => ref.read(settingsProvider.notifier).updateSetting('auto_lock_accounts', value),
            ),
            _buildSettingItem(
              context,
              _Tx.get('Session Timeout', currentLanguage),
              '${settings['session_timeout'] ?? 30} minutes',
              Icons.timer,
            ),
            _buildSettingItem(
              context,
              _Tx.get('Password Policy', currentLanguage),
              _Tx.get('Min 8 chars, uppercase, number, special character required', currentLanguage),
              Icons.password,
            ),
            _buildToggleSetting(
              context,
              _Tx.get('IP Allowlist', currentLanguage),
              _Tx.get('Restrict admin access to specific IP addresses', currentLanguage),
              Icons.vpn_lock,
              settings['ip_allowlist_enabled'] as bool? ?? false,
              (value) => ref.read(settingsProvider.notifier).updateSetting('ip_allowlist_enabled', value),
            ),
            if (settings['ip_allowlist_enabled'] == true)
              Padding(
                padding: const EdgeInsets.only(left: 52, bottom: 16),
                child: TextField(
                  controller: TextEditingController(text: settings['ip_allowlist_ips'] as String? ?? ''),
                  decoration: InputDecoration(
                    labelText: _Tx.get('Allowed IPs (comma separated)', currentLanguage),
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
              _Tx.get('Notification Settings', currentLanguage),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            _buildToggleSetting(
              context,
              _Tx.get('Security Alerts', currentLanguage),
              _Tx.get('Receive alerts for suspicious activity', currentLanguage),
              Icons.warning,
              settings['security_alerts_enabled'] as bool? ?? false,
              (value) => ref.read(settingsProvider.notifier).updateSetting('security_alerts_enabled', value),
            ),
            _buildToggleSetting(
              context,
              _Tx.get('New User Registrations', currentLanguage),
              _Tx.get('Notify when new users register', currentLanguage),
              Icons.person_add,
              settings['new_user_notifications'] as bool? ?? false,
              (value) => ref.read(settingsProvider.notifier).updateSetting('new_user_notifications', value),
            ),
            _buildToggleSetting(
              context,
              _Tx.get('System Health Alerts', currentLanguage),
              _Tx.get('Notify when system issues are detected', currentLanguage),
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
