import '../data/models/models.dart';
import 'api_client.dart';
import 'user_service.dart';

class SecurityService {
  static final SecurityService _instance = SecurityService._internal();
  factory SecurityService() => _instance;
  SecurityService._internal();

  final _apiClient = ApiClient();

  Future<PaginatedResponse<SecurityAlert>> getAlerts({
    int page = 1,
    int perPage = 20,
    String? type,
    String? severity,
    bool? resolved,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'per_page': perPage.toString(),
    };
    if (type != null && type.isNotEmpty) {
      queryParams['type'] = type;
    }
    if (severity != null && severity.isNotEmpty) {
      queryParams['severity'] = severity;
    }
    if (resolved != null) {
      queryParams['resolved'] = resolved.toString();
    }

    final response = await _apiClient.get(
      '/kcc-id/admin/security/alerts',
      queryParams: queryParams,
    );

    final data = response['data'] as List<dynamic>;
    final meta = response['meta'] as Map<String, dynamic>? ?? {};

    return PaginatedResponse(
      data: data
          .map((e) => SecurityAlert.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: meta['total'] as int? ?? data.length,
      page: meta['current_page'] as int? ?? page,
      perPage: meta['per_page'] as int? ?? perPage,
      lastPage: meta['last_page'] as int? ?? 1,
    );
  }

  Future<void> resolveAlert(String id, {String? notes}) async {
    await _apiClient.post('/kcc-id/admin/security/alerts/$id/resolve', body: {
      if (notes != null) 'notes': notes,
    });
  }

  Future<Map<String, dynamic>> getSecurityMetrics() async {
    final response =
        await _apiClient.get('/kcc-id/admin/security/metrics');
    return response['data'] as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> getSuspiciousIps({int limit = 20}) async {
    final response = await _apiClient.get(
      '/kcc-id/admin/security/suspicious-ips',
      queryParams: {'limit': limit.toString()},
    );
    final data = response['data'] as List<dynamic>;
    return data.map((e) => e as Map<String, dynamic>).toList();
  }

  Future<void> blockIp(String ip, {String? reason, int? durationHours}) async {
    await _apiClient.post('/kcc-id/admin/security/block-ip', body: {
      'ip': ip,
      if (reason != null) 'reason': reason,
      if (durationHours != null) 'duration_hours': durationHours,
    });
  }

  Future<void> unblockIp(String ip) async {
    await _apiClient.post('/kcc-id/admin/security/unblock-ip', body: {
      'ip': ip,
    });
  }

  Future<List<Map<String, dynamic>>> getBlockedIps() async {
    final response = await _apiClient.get('/kcc-id/admin/security/blocked-ips');
    final data = response['data'] as List<dynamic>;
    return data.map((e) => e as Map<String, dynamic>).toList();
  }
}
