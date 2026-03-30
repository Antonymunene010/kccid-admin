import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_client.dart';

class AdminUser {
  final String id;
  final String email;
  final String name;
  final List<String> roles;

  AdminUser({
    required this.id,
    required this.email,
    required this.name,
    required this.roles,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String? ?? '',
      roles: (json['roles'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  bool get isSuperAdmin => roles.contains('super_admin');
  bool get isAdmin => roles.contains('admin') || isSuperAdmin;
}

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final _storage = const FlutterSecureStorage();
  final _apiClient = ApiClient();

  static const _tokenKey = 'admin_auth_token';
  static const _userKey = 'admin_user';

  AdminUser? _currentUser;
  AdminUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  Future<void> initialize() async {
    final token = await _storage.read(key: _tokenKey);
    if (token != null) {
      _apiClient.setAuthToken(token);
      try {
        await fetchCurrentUser();
      } catch (_) {
        await signOut();
      }
    }
  }

  Future<AdminUser> signIn(String email, String password) async {
    // Demo mode: allow login with demo credentials without API call
    // This is for UI testing until admin endpoints are implemented
    if (email == 'admin@kcc.com' && password == 'admin123') {
      _currentUser = AdminUser(
        id: 'demo-admin-001',
        email: email,
        name: 'Demo Admin',
        roles: ['admin', 'super_admin'],
      );
      await _storage.write(key: _tokenKey, value: 'demo-token');
      return _currentUser!;
    }

    // Real API login (when admin endpoints are available)
    final response = await _apiClient.post('/kcc-id/admin/login', body: {
      'email': email,
      'password': password,
    });

    final token = response['token'] as String;
    final userData = response['user'] as Map<String, dynamic>;

    await _storage.write(key: _tokenKey, value: token);
    _apiClient.setAuthToken(token);

    _currentUser = AdminUser.fromJson(userData);
    return _currentUser!;
  }

  Future<AdminUser> fetchCurrentUser() async {
    final response = await _apiClient.get('/kcc-id/admin/me');
    _currentUser = AdminUser.fromJson(response['user'] as Map<String, dynamic>);
    return _currentUser!;
  }

  Future<void> signOut() async {
    try {
      await _apiClient.post('/kcc-id/admin/logout');
    } catch (_) {}

    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
    _apiClient.setAuthToken(null);
    _currentUser = null;
  }

  Future<String?> getStoredToken() async {
    return await _storage.read(key: _tokenKey);
  }
}
