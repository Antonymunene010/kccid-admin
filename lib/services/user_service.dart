import '../data/models/models.dart';
import 'api_client.dart';

class PaginatedResponse<T> {
  final List<T> data;
  final int total;
  final int page;
  final int perPage;
  final int lastPage;

  PaginatedResponse({
    required this.data,
    required this.total,
    required this.page,
    required this.perPage,
    required this.lastPage,
  });

  bool get hasMore => page < lastPage;
}

class UserService {
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();

  final _apiClient = ApiClient();

  Future<PaginatedResponse<User>> getUsers({
    int page = 1,
    int perPage = 20,
    String? search,
    String? status,
    String? provider,
    bool? isAdmin,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'per_page': perPage.toString(),
    };
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }
    if (status != null && status.isNotEmpty) {
      queryParams['status'] = status;
    }
    if (provider != null && provider.isNotEmpty) {
      queryParams['provider'] = provider;
    }
    if (isAdmin != null) {
      queryParams['is_admin'] = isAdmin.toString();
    }

    final response = await _apiClient.get(
      '/kccid/v1/admin/users',
      queryParams: queryParams,
    );

    final data = response['users'] as List<dynamic>;

    return PaginatedResponse(
      data: data.map((e) => User.fromJson(e as Map<String, dynamic>)).toList(),
      total: response['total'] as int? ?? data.length,
      page: response['page'] as int? ?? page,
      perPage: response['per_page'] as int? ?? perPage,
      lastPage: response['total_pages'] as int? ?? 1,
    );
  }

  Future<User> createUser(Map<String, dynamic> data) async {
    final response = await _apiClient.post(
      '/kccid/v1/admin/users',
      body: data,
    );
    final user = response['user'] as Map<String, dynamic>;
    return User.fromJson(user);
  }

  Future<User> getUser(String id) async {
    final response = await _apiClient.get('/kccid/v1/admin/users/$id');
    final user = Map<String, dynamic>.from(response['user'] as Map<String, dynamic>);
    final identities = response['identities'];
    if (identities is List<dynamic> && !user.containsKey('identities')) {
      user['identities'] = identities;
    }
    return User.fromJson(user);
  }

  Future<User> updateUser(String id, Map<String, dynamic> data) async {
    final response = await _apiClient.put(
      '/kccid/v1/admin/users/$id',
      body: data,
    );
    return User.fromJson(response['user'] as Map<String, dynamic>);
  }

  Future<String> suspendUser(String id, {String? reason}) async {
    final response = await _apiClient.post('/kccid/v1/admin/users/$id/suspend', body: {
      if (reason != null) 'reason': reason,
    });
    return response['message'] as String? ?? 'User suspended successfully.';
  }

  Future<String> activateUser(String id) async {
    final response = await _apiClient.post('/kccid/v1/admin/users/$id/activate');
    return response['message'] as String? ?? 'User activated successfully.';
  }

  Future<String> changePassword(String oldPassword, String newPassword) async {
    final response = await _apiClient.post(
      '/kccid/v1/admin/change-password',
      body: {
        'current_password': oldPassword,
        'new_password': newPassword,
      },
    );
    return response['message'] as String? ?? 'Password updated successfully.';
  }

  Future<String> setPassword(String id, String password) async {
    final response = await _apiClient.post(
      '/kccid/v1/admin/users/$id/reset-password',
      body: {
        'password': password,
        'password_confirmation': password,
      },
    );
    return response['message'] as String? ??
        'Password updated successfully.';
  }

  Future<String> updateUserRole(String id, String role, {String? clientId}) async {
    final response = await _apiClient.post(
      '/kccid/v1/admin/users/$id/role',
      body: {
        'role': role,
        if (clientId != null) 'client_id': clientId,
      },
    );
    return response['message'] as String? ?? 'User role updated successfully.';
  }

  Future<List<UserSession>> getUserSessions(String userId) async {
    final response =
        await _apiClient.get('/kccid/v1/admin/users/$userId/sessions');
    final data = response['sessions'] as List<dynamic>;
    return data
        .map((e) => UserSession.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<String> revokeSession(String userId, String sessionId) async {
    final response = await _apiClient.post('/kccid/v1/admin/sessions/$sessionId/revoke');
    return response['message'] as String? ?? 'Session revoked successfully.';
  }

  Future<String> revokeAllSessions(String userId) async {
    final response =
        await _apiClient.post('/kccid/v1/admin/users/$userId/sessions/revoke-all');
    return response['message'] as String? ?? 'All sessions revoked successfully.';
  }

  Future<List<AuditLog>> getUserAuditLogs(String userId,
      {int limit = 50}) async {
    final response = await _apiClient.get(
      '/kccid/v1/admin/users/$userId/audit-logs',
      queryParams: {'limit': limit.toString()},
    );
    final data = response['logs'] as List<dynamic>;
    return data
        .map((e) => AuditLog.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<String> revokeAdminUser(String userId) async {
    final response = await _apiClient.post('/kccid/v1/admin/users/$userId/revoke');
    return response['message'] as String? ?? 'Admin access revoked successfully.';
  }

  Future<String> deleteAdminUser(String userId) async {
    final response = await _apiClient.delete('/kccid/v1/admin/users/$userId');
    return response['message'] as String? ?? 'Admin user deleted successfully.';
  }

  // ========== Roles & Permissions Matrix ==========
  Future<Map<String, dynamic>> getRolesMatrix() async {
    return await _apiClient.get('/kccid/v1/admin/roles/matrix');
  }

  Future<void> updateRolePermissions(String role, List<String> permissions) async {
    await _apiClient.put(
      '/kccid/v1/admin/roles/$role/permissions',
      body: {'permissions': permissions},
    );
  }

  Future<void> resetRolePermissions(String role) async {
    await _apiClient.post('/kccid/v1/admin/roles/$role/reset');
  }
}
