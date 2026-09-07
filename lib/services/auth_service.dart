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
  bool get canManageAdmins => roles.any((r) => const [
        'super_admin',
        'platform_owner',
        'platform_admin',
        'security_admin',
      ].contains(r));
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
    Map<String, dynamic> response;
    try {
      response = await _apiClient.post('/kccid/v1/admin/login', body: {
        'email': email,
        'password': password,
      });
    } catch (e) {
      // Re-throw with more context
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException(
        statusCode: 0,
        message: 'Login request failed: $e',
      );
    }

    // Validate response structure
    final token = response['token'];
    final user = response['user'];
    
    if (token == null || user == null) {
      throw ApiException(
        statusCode: 200,
        message: 'Invalid response: missing ${token == null ? "token" : "user"}. Keys: ${response.keys.toList()}',
      );
    }

    await _storage.write(key: _tokenKey, value: token as String);
    _apiClient.setAuthToken(token);

    _currentUser = AdminUser.fromJson(user as Map<String, dynamic>);
    return _currentUser!;
  }

  Future<AdminUser> fetchCurrentUser() async {
    final response = await _apiClient.get('/kccid/v1/admin/me');
    
    if (response['user'] == null) {
      throw ApiException(
        statusCode: 200,
        message: 'Invalid user data received from server.',
      );
    }

    _currentUser = AdminUser.fromJson(response['user'] as Map<String, dynamic>);
    return _currentUser!;
  }

  Future<void> signOut() async {
    try {
      await _apiClient.post('/kccid/v1/admin/logout');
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
