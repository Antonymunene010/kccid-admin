import 'package:flutter_test/flutter_test.dart';
import 'package:kccid_dashboard/data/models/dashboard_stats.dart';

void main() {
  group('DashboardStats', () {
    test('fromJson creates DashboardStats correctly', () {
      final json = {
        'total_users': 10000,
        'active_users_today': 500,
        'active_users_7_days': 2000,
        'active_users_30_days': 5000,
        'new_users_this_week': 100,
        'successful_logins': 4500,
        'failed_logins': 50,
        'active_sessions': 1200,
        'connected_apps': 5,
        'mfa_enabled_users': 3000,
        'pending_migrations': 200,
        'system_uptime': 99.95,
      };

      final stats = DashboardStats.fromJson(json);

      expect(stats.totalUsers, 10000);
      expect(stats.activeUsersToday, 500);
      expect(stats.activeUsers7Days, 2000);
      expect(stats.activeUsers30Days, 5000);
      expect(stats.newUsersThisWeek, 100);
      expect(stats.successfulLogins, 4500);
      expect(stats.failedLogins, 50);
      expect(stats.activeSessions, 1200);
      expect(stats.connectedApps, 5);
      expect(stats.mfaEnabledUsers, 3000);
      expect(stats.pendingMigrations, 200);
      expect(stats.systemUptime, 99.95);
    });

    test('empty factory creates empty stats', () {
      final stats = DashboardStats.empty();

      expect(stats.totalUsers, 0);
      expect(stats.activeUsersToday, 0);
      expect(stats.successfulLogins, 0);
      expect(stats.failedLogins, 0);
      expect(stats.systemUptime, 100.0);
    });

    test('loginSuccessRate calculates correctly', () {
      final stats = DashboardStats(
        totalUsers: 1000,
        activeUsersToday: 100,
        activeUsers7Days: 500,
        activeUsers30Days: 800,
        newUsersThisWeek: 50,
        successfulLogins: 900,
        failedLogins: 100,
        activeSessions: 200,
        connectedApps: 3,
        mfaEnabledUsers: 500,
        pendingMigrations: 0,
        systemUptime: 99.9,
      );

      expect(stats.loginSuccessRate, 90.0);
    });

    test('loginSuccessRate returns 100 when no logins', () {
      final stats = DashboardStats(
        totalUsers: 1000,
        activeUsersToday: 0,
        activeUsers7Days: 0,
        activeUsers30Days: 0,
        newUsersThisWeek: 0,
        successfulLogins: 0,
        failedLogins: 0,
        activeSessions: 0,
        connectedApps: 0,
        mfaEnabledUsers: 0,
        pendingMigrations: 0,
        systemUptime: 100.0,
      );

      expect(stats.loginSuccessRate, 100.0);
    });

    test('mfaAdoptionRate calculates correctly', () {
      final stats = DashboardStats(
        totalUsers: 1000,
        activeUsersToday: 100,
        activeUsers7Days: 500,
        activeUsers30Days: 800,
        newUsersThisWeek: 50,
        successfulLogins: 900,
        failedLogins: 100,
        activeSessions: 200,
        connectedApps: 3,
        mfaEnabledUsers: 300,
        pendingMigrations: 0,
        systemUptime: 99.9,
      );

      expect(stats.mfaAdoptionRate, 30.0);
    });

    test('mfaAdoptionRate returns 0 when no users', () {
      final stats = DashboardStats.empty();
      expect(stats.mfaAdoptionRate, 0.0);
    });
  });

  group('LoginTrend', () {
    test('fromJson creates LoginTrend correctly', () {
      final json = {
        'date': '2024-01-15',
        'successful': 100,
        'failed': 10,
      };

      final trend = LoginTrend.fromJson(json);

      expect(trend.successful, 100);
      expect(trend.failed, 10);
      expect(trend.total, 110);
    });
  });

  group('ProviderDistribution', () {
    test('fromJson creates ProviderDistribution correctly', () {
      final json = {
        'provider': 'email',
        'count': 5000,
        'percentage': 50.0,
      };

      final distribution = ProviderDistribution.fromJson(json);

      expect(distribution.provider, 'email');
      expect(distribution.count, 5000);
      expect(distribution.percentage, 50.0);
    });

    test('providerLabel returns correct labels', () {
      final emailDist = ProviderDistribution(
        provider: 'email',
        count: 100,
        percentage: 50.0,
      );

      final googleDist = ProviderDistribution(
        provider: 'google',
        count: 50,
        percentage: 25.0,
      );

      expect(emailDist.providerLabel, 'Email/Password');
      expect(googleDist.providerLabel, 'Google');
    });
  });

  group('TopClientApp', () {
    test('fromJson creates TopClientApp correctly', () {
      final json = {
        'name': 'BigK Wallet',
        'client_id': 'bigk-wallet',
        'auth_requests': 10000,
        'success_rate': 98.5,
      };

      final client = TopClientApp.fromJson(json);

      expect(client.name, 'BigK Wallet');
      expect(client.clientId, 'bigk-wallet');
      expect(client.authRequests, 10000);
      expect(client.successRate, 98.5);
    });
  });
}
