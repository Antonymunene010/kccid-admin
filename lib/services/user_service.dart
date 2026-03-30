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

  Future<User> getUser(String id) async {
    final response = await _apiClient.get('/kccid/v1/admin/users/$id');
    return User.fromJson(response['user'] as Map<String, dynamic>);
  }

  Future<User> updateUser(String id, Map<String, dynamic> data) async {
    final response = await _apiClient.put(
      '/kccid/v1/admin/users/$id',
      body: data,
    );
    return User.fromJson(response['user'] as Map<String, dynamic>);
  }

  Future<void> suspendUser(String id, {String? reason}) async {
    await _apiClient.post('/kccid/v1/admin/users/$id/suspend', body: {
      if (reason != null) 'reason': reason,
    });
  }

  Future<void> activateUser(String id) async {
    await _apiClient.post('/kccid/v1/admin/users/$id/activate');
  }

  Future<void> resetPassword(String id) async {
    await _apiClient.post('/kccid/v1/admin/users/$id/reset-password');
  }

  Future<List<UserSession>> getUserSessions(String userId) async {
    final response =
        await _apiClient.get('/kccid/v1/admin/users/$userId/sessions');
    final data = response['sessions'] as List<dynamic>;
    return data
        .map((e) => UserSession.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> revokeSession(String userId, String sessionId) async {
    await _apiClient
        .delete('/kccid/v1/admin/users/$userId/sessions/$sessionId');
  }

  Future<void> revokeAllSessions(String userId) async {
    await _apiClient.delete('/kccid/v1/admin/users/$userId/sessions');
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
}
