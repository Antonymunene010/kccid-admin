import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGeneralSettings(context),
          const SizedBox(height: 24),
          _buildSecuritySettings(context),
          const SizedBox(height: 24),
          _buildNotificationSettings(context),
          const SizedBox(height: 24),
          _buildApiSettings(context),
        ],
      ),
    );
  }

  Widget _buildGeneralSettings(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
              'KCC ID',
              Icons.badge,
              trailing: OutlinedButton(
                onPressed: () {},
                child: const Text('Edit'),
              ),
            ),
            _buildSettingItem(
              context,
              'Default Language',
              'English',
              Icons.language,
              trailing: DropdownButton<String>(
                value: 'en',
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: 'en', child: Text('English')),
                  DropdownMenuItem(value: 'zh', child: Text('Chinese')),
                ],
                onChanged: (value) {},
              ),
            ),
            _buildSettingItem(
              context,
              'Timezone',
              'UTC+3 (Africa/Nairobi)',
              Icons.schedule,
              trailing: OutlinedButton(
                onPressed: () {},
                child: const Text('Change'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecuritySettings(BuildContext context) {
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
              'Require MFA for Admin Login',
              'All admin users must use multi-factor authentication',
              Icons.security,
              true,
              (value) {},
            ),
            _buildToggleSetting(
              context,
              'Auto-lock Accounts',
              'Lock accounts after 5 failed login attempts',
              Icons.lock,
              true,
              (value) {},
            ),
            _buildSettingItem(
              context,
              'Session Timeout',
              '30 minutes',
              Icons.timer,
              trailing: OutlinedButton(
                onPressed: () {},
                child: const Text('Configure'),
              ),
            ),
            _buildSettingItem(
              context,
              'Password Policy',
              'Strong (min 12 chars, special chars required)',
              Icons.password,
              trailing: OutlinedButton(
                onPressed: () {},
                child: const Text('Edit'),
              ),
            ),
            _buildToggleSetting(
              context,
              'IP Allowlist',
              'Restrict admin access to specific IP addresses',
              Icons.vpn_lock,
              false,
              (value) {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationSettings(BuildContext context) {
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
              true,
              (value) {},
            ),
            _buildToggleSetting(
              context,
              'New User Registrations',
              'Notify when new users register',
              Icons.person_add,
              false,
              (value) {},
            ),
            _buildToggleSetting(
              context,
              'System Health Alerts',
              'Notify when system issues are detected',
              Icons.monitor_heart,
              true,
              (value) {},
            ),
            _buildSettingItem(
              context,
              'Email Recipients',
              'admin@kcc.com, security@kcc.com',
              Icons.email,
              trailing: OutlinedButton(
                onPressed: () {},
                child: const Text('Manage'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApiSettings(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'API Configuration',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            _buildSettingItem(
              context,
              'API Base URL',
              'https://kccid-production.up.railway.app',
              Icons.link,
              trailing: OutlinedButton(
                onPressed: () {},
                child: const Text('Edit'),
              ),
            ),
            _buildSettingItem(
              context,
              'Rate Limiting',
              '1000 requests/minute per client',
              Icons.speed,
              trailing: OutlinedButton(
                onPressed: () {},
                child: const Text('Configure'),
              ),
            ),
            _buildToggleSetting(
              context,
              'API Versioning',
              'Enable /v1/ route prefix',
              Icons.history,
              true,
              (value) {},
            ),
            _buildSettingItem(
              context,
              'CORS Origins',
              '3 domains configured',
              Icons.public,
              trailing: OutlinedButton(
                onPressed: () {},
                child: const Text('Manage'),
              ),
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
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.primaryBlue,
          ),
        ],
      ),
    );
  }
}
