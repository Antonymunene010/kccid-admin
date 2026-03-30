import '../data/models/models.dart';
import 'api_client.dart';
import 'user_service.dart';

class AuditService {
  static final AuditService _instance = AuditService._internal();
  factory AuditService() => _instance;
  AuditService._internal();

  final _apiClient = ApiClient();

  Future<PaginatedResponse<AuditLog>> getAuditLogs({
    int page = 1,
    int perPage = 50,
    String? action,
    String? actorId,
    String? targetType,
    String? clientId,
    DateTime? startDate,
    DateTime? endDate,
    bool? success,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'per_page': perPage.toString(),
    };
    if (action != null && action.isNotEmpty) {
      queryParams['action'] = action;
    }
    if (actorId != null && actorId.isNotEmpty) {
      queryParams['actor_id'] = actorId;
    }
    if (targetType != null && targetType.isNotEmpty) {
      queryParams['target_type'] = targetType;
    }
    if (clientId != null && clientId.isNotEmpty) {
      queryParams['client_id'] = clientId;
    }
    if (startDate != null) {
      queryParams['start_date'] = startDate.toIso8601String();
    }
    if (endDate != null) {
      queryParams['end_date'] = endDate.toIso8601String();
    }
    if (success != null) {
      queryParams['success'] = success.toString();
    }

    final response = await _apiClient.get(
      '/kcc-id/admin/audit-logs',
      queryParams: queryParams,
    );

    final data = response['data'] as List<dynamic>;
    final meta = response['meta'] as Map<String, dynamic>? ?? {};

    return PaginatedResponse(
      data: data
          .map((e) => AuditLog.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: meta['total'] as int? ?? data.length,
      page: meta['current_page'] as int? ?? page,
      perPage: meta['per_page'] as int? ?? perPage,
      lastPage: meta['last_page'] as int? ?? 1,
    );
  }

  Future<AuditLog> getAuditLog(String id) async {
    final response = await _apiClient.get('/kcc-id/admin/audit-logs/$id');
    return AuditLog.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<List<String>> getAvailableActions() async {
    final response =
        await _apiClient.get('/kcc-id/admin/audit-logs/actions');
    final data = response['data'] as List<dynamic>;
    return data.map((e) => e as String).toList();
  }
}
