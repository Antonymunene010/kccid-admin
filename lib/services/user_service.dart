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

    final response = await _apiClient.get(
      '/kcc-id/admin/users',
      queryParams: queryParams,
    );

    final data = response['data'] as List<dynamic>;
    final meta = response['meta'] as Map<String, dynamic>? ?? {};

    return PaginatedResponse(
      data: data.map((e) => User.fromJson(e as Map<String, dynamic>)).toList(),
      total: meta['total'] as int? ?? data.length,
      page: meta['current_page'] as int? ?? page,
      perPage: meta['per_page'] as int? ?? perPage,
      lastPage: meta['last_page'] as int? ?? 1,
    );
  }

  Future<User> getUser(String id) async {
    final response = await _apiClient.get('/kcc-id/admin/users/$id');
    return User.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<User> updateUser(String id, Map<String, dynamic> data) async {
    final response = await _apiClient.patch(
      '/kcc-id/admin/users/$id',
      body: data,
    );
    return User.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<void> suspendUser(String id, {String? reason}) async {
    await _apiClient.post('/kcc-id/admin/users/$id/suspend', body: {
      if (reason != null) 'reason': reason,
    });
  }

  Future<void> activateUser(String id) async {
    await _apiClient.post('/kcc-id/admin/users/$id/activate');
  }

  Future<void> resetPassword(String id) async {
    await _apiClient.post('/kcc-id/admin/users/$id/reset-password');
  }

  Future<List<UserSession>> getUserSessions(String userId) async {
    final response =
        await _apiClient.get('/kcc-id/admin/users/$userId/sessions');
    final data = response['data'] as List<dynamic>;
    return data
        .map((e) => UserSession.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> revokeSession(String userId, String sessionId) async {
    await _apiClient
        .delete('/kcc-id/admin/users/$userId/sessions/$sessionId');
  }

  Future<void> revokeAllSessions(String userId) async {
    await _apiClient.delete('/kcc-id/admin/users/$userId/sessions');
  }

  Future<List<AuditLog>> getUserAuditLogs(String userId,
      {int limit = 50}) async {
    final response = await _apiClient.get(
      '/kcc-id/admin/users/$userId/audit-logs',
      queryParams: {'limit': limit.toString()},
    );
    final data = response['data'] as List<dynamic>;
    return data
        .map((e) => AuditLog.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
