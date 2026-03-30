class DashboardStats {
  final int totalUsers;
  final int activeUsersToday;
  final int activeUsers7Days;
  final int activeUsers30Days;
  final int newUsersThisWeek;
  final int successfulLogins;
  final int failedLogins;
  final int activeSessions;
  final int connectedApps;
  final int mfaEnabledUsers;
  final int pendingMigrations;
  final double systemUptime;
  final List<LoginTrend> loginTrends;
  final List<ProviderDistribution> providerDistribution;
  final List<TopClientApp> topClientApps;

  DashboardStats({
    required this.totalUsers,
    required this.activeUsersToday,
    required this.activeUsers7Days,
    required this.activeUsers30Days,
    required this.newUsersThisWeek,
    required this.successfulLogins,
    required this.failedLogins,
    required this.activeSessions,
    required this.connectedApps,
    required this.mfaEnabledUsers,
    required this.pendingMigrations,
    required this.systemUptime,
    this.loginTrends = const [],
    this.providerDistribution = const [],
    this.topClientApps = const [],
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalUsers: json['total_users'] as int? ?? 0,
      activeUsersToday: json['active_users_today'] as int? ?? 0,
      activeUsers7Days: json['active_users_7_days'] as int? ?? 0,
      activeUsers30Days: json['active_users_30_days'] as int? ?? 0,
      newUsersThisWeek: json['new_users_this_week'] as int? ?? 0,
      successfulLogins: json['successful_logins'] as int? ?? 0,
      failedLogins: json['failed_logins'] as int? ?? 0,
      activeSessions: json['active_sessions'] as int? ?? 0,
      connectedApps: json['connected_apps'] as int? ?? 0,
      mfaEnabledUsers: json['mfa_enabled_users'] as int? ?? 0,
      pendingMigrations: json['pending_migrations'] as int? ?? 0,
      systemUptime: (json['system_uptime'] as num?)?.toDouble() ?? 100.0,
      loginTrends: (json['login_trends'] as List<dynamic>?)
              ?.map((e) => LoginTrend.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      providerDistribution: (json['provider_distribution'] as List<dynamic>?)
              ?.map((e) =>
                  ProviderDistribution.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      topClientApps: (json['top_client_apps'] as List<dynamic>?)
              ?.map((e) => TopClientApp.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  factory DashboardStats.empty() {
    return DashboardStats(
      totalUsers: 0,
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
  }

  double get loginSuccessRate {
    final total = successfulLogins + failedLogins;
    if (total == 0) return 100.0;
    return (successfulLogins / total) * 100;
  }

  double get mfaAdoptionRate {
    if (totalUsers == 0) return 0.0;
    return (mfaEnabledUsers / totalUsers) * 100;
  }
}

class LoginTrend {
  final DateTime date;
  final int successful;
  final int failed;

  LoginTrend({
    required this.date,
    required this.successful,
    required this.failed,
  });

  factory LoginTrend.fromJson(Map<String, dynamic> json) {
    return LoginTrend(
      date: DateTime.parse(json['date'] as String),
      successful: json['successful'] as int? ?? 0,
      failed: json['failed'] as int? ?? 0,
    );
  }

  int get total => successful + failed;
}

class ProviderDistribution {
  final String provider;
  final int count;
  final double percentage;

  ProviderDistribution({
    required this.provider,
    required this.count,
    required this.percentage,
  });

  factory ProviderDistribution.fromJson(Map<String, dynamic> json) {
    return ProviderDistribution(
      provider: json['provider'] as String,
      count: json['count'] as int? ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }

  String get providerLabel {
    switch (provider) {
      case 'email':
        return 'Email/Password';
      case 'google':
        return 'Google';
      case 'apple':
        return 'Apple';
      case 'shuyi':
        return 'Shuyi';
      default:
        return provider;
    }
  }
}

class TopClientApp {
  final String name;
  final String clientId;
  final int authRequests;
  final double successRate;

  TopClientApp({
    required this.name,
    required this.clientId,
    required this.authRequests,
    required this.successRate,
  });

  factory TopClientApp.fromJson(Map<String, dynamic> json) {
    return TopClientApp(
      name: json['name'] as String,
      clientId: json['client_id'] as String,
      authRequests: json['auth_requests'] as int? ?? 0,
      successRate: (json['success_rate'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
