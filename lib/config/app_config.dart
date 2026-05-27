class AppConfig {
  static const String appName = 'KCC ID Dashboard';
  static const String appVersion = '1.0.0';

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://auth.bigkpay.com',
  );
}
