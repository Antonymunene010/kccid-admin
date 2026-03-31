import '../data/models/models.dart';
import '../config/app_config.dart';
import 'api_client.dart';
import 'auth_service.dart';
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
      '/kccid/v1/admin/audit-logs',
      queryParams: queryParams,
    );

    final data = response['logs'] as List<dynamic>;

    return PaginatedResponse(
      data: data
          .map((e) => AuditLog.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: response['total'] as int? ?? data.length,
      page: response['page'] as int? ?? page,
      perPage: response['per_page'] as int? ?? perPage,
      lastPage: response['total_pages'] as int? ?? 1,
    );
  }

  Future<AuditLog> getAuditLog(String id) async {
    final response = await _apiClient.get('/kccid/v1/admin/audit-logs/$id');
    return AuditLog.fromJson(response['log'] as Map<String, dynamic>);
  }

  Future<List<String>> getAvailableActions() async {
    final response =
        await _apiClient.get('/kccid/v1/admin/audit-logs/actions');
    final data = response['actions'] as List<dynamic>;
    return data.map((e) => e as String).toList();
  }

  Future<String> getExportUrl({String? action}) async {
    final token = await AuthService().getStoredToken();
    final baseUrl = AppConfig.apiBaseUrl;
    var url = '$baseUrl/kccid/v1/admin/audit-logs/export?token=$token';
    if (action != null && action.isNotEmpty) {
      url += '&action=$action';
    }
    return url;
  }
}
