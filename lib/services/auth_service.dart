import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_client.dart';

class AdminUser {
  final String id;
  final String email;
  final String name;
  final List<String> roles;
  final List<String> permissions;

  AdminUser({
    required this.id,
    required this.email,
    required this.name,
    required this.roles,
    this.permissions = const [],
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: (json['kcc_user_id'] ?? json['id'] ?? '') as String,
      email: json['email'] as String? ?? '',
      name: (json['name'] ?? json['display_name']) as String? ?? '',
      roles: (json['roles'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          (json['role'] != null ? [json['role'] as String] : []),
      permissions: (json['permissions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  bool hasPermission(String permission) {
    if (isSuperAdmin) return true;
    return permissions.contains(permission);
  }

  bool hasAnyPermission(List<String> perms) {
    if (isSuperAdmin) return true;
    return perms.any((p) => permissions.contains(p));
  }

  bool get isSuperAdmin =>
      roles.any((r) => r == 'super_admin' || r == 'platform_owner');
  bool get isAdmin => roles.contains('admin') || isSuperAdmin;

  bool get canViewUsers => hasPermission('users:view');
  bool get canManageUsers => hasPermission('users:manage');
  bool get canResetPassword => hasPermission('users:reset_password');
  bool get canAssignRole => hasPermission('users:role');
  bool get canDeleteUsers => hasPermission('users:delete');

  bool get canViewClients => hasPermission('clients:view');
  bool get canManageClients => hasPermission('clients:manage');
  bool get canRotateClientSecret => hasPermission('clients:secret_rotate');

  bool get canViewSessions => hasPermission('sessions:view');
  bool get canRevokeSessions => hasPermission('sessions:revoke');

  bool get canViewSecurity => hasPermission('security:view');
  bool get canResolveAlerts => hasPermission('security:resolve_alerts');
  bool get canBlockIp => hasPermission('security:ip_block');

  bool get canViewAudit => hasPermission('audit:view');
  bool get canExportAudit => hasPermission('audit:export');

  bool get canCustomizeRoles => hasPermission('roles:customize');
  bool get canManageSettings => hasPermission('settings:manage');
  bool get canManageAdmins => canAssignRole || canDeleteUsers || isSuperAdmin;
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
