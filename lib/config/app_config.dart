class AppConfig {
  static const String appName = 'KCC ID Dashboard';
  static const String appVersion = '1.0.0';

  static String get apiBaseUrl {
    return const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://kccid-production.up.railway.app',
    );
  }

  // Demo credentials for testing (remove in production)
  static const String demoEmail = 'admin@kcc.com';
  static const String demoPassword = 'admin123';
}
