import 'package:flutter/foundation.dart' show kIsWeb;

class AppConfig {
  static const String appName = 'KCC ID Dashboard';
  static const String appVersion = '1.0.0';

  static const String _envApiBaseUrl = String.fromEnvironment('API_BASE_URL');

  static bool get _isUatHost {
    if (!kIsWeb) return false;
    try {
      final host = Uri.base.host.toLowerCase();
      return host.startsWith('uat-') || host.contains('.uat.') || host.startsWith('uat.');
    } catch (_) {
      return false;
    }
  }

  static String get apiBaseUrl {
    if (_envApiBaseUrl.isNotEmpty) return _envApiBaseUrl;
    if (_isUatHost) return 'https://uat-auth.bigkpay.com';
    return 'https://auth.bigkpay.com';
  }
}
