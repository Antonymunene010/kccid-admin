class AppConfig {
  static const String appName = 'KCC ID Dashboard';
  static const String appVersion = '1.0.0';
  
  static const String defaultApiBaseUrl = 'http://localhost:8000';
  
  static String get apiBaseUrl {
    return const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: defaultApiBaseUrl,
    );
  }
}
