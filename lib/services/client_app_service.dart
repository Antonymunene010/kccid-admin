import '../data/models/models.dart';
import 'api_client.dart';
import 'user_service.dart';

class ClientAppService {
  static final ClientAppService _instance = ClientAppService._internal();
  factory ClientAppService() => _instance;
  ClientAppService._internal();

  final _apiClient = ApiClient();

  Future<PaginatedResponse<ClientApp>> getClientApps({
    int page = 1,
    int perPage = 20,
    String? search,
    String? status,
    String? environment,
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
    if (environment != null && environment.isNotEmpty) {
      queryParams['environment'] = environment;
    }

    final response = await _apiClient.get(
      '/kcc-id/admin/clients',
      queryParams: queryParams,
    );

    final data = response['data'] as List<dynamic>;
    final meta = response['meta'] as Map<String, dynamic>? ?? {};

    return PaginatedResponse(
      data: data
          .map((e) => ClientApp.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: meta['total'] as int? ?? data.length,
      page: meta['current_page'] as int? ?? page,
      perPage: meta['per_page'] as int? ?? perPage,
      lastPage: meta['last_page'] as int? ?? 1,
    );
  }

  Future<ClientApp> getClientApp(String id) async {
    final response = await _apiClient.get('/kcc-id/admin/clients/$id');
    return ClientApp.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<ClientApp> createClientApp(Map<String, dynamic> data) async {
    final response = await _apiClient.post(
      '/kcc-id/admin/clients',
      body: data,
    );
    return ClientApp.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<ClientApp> updateClientApp(String id, Map<String, dynamic> data) async {
    final response = await _apiClient.patch(
      '/kcc-id/admin/clients/$id',
      body: data,
    );
    return ClientApp.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<void> deleteClientApp(String id) async {
    await _apiClient.delete('/kcc-id/admin/clients/$id');
  }

  Future<String> rotateClientSecret(String id) async {
    final response =
        await _apiClient.post('/kcc-id/admin/clients/$id/rotate-secret');
    return response['client_secret'] as String;
  }

  Future<Map<String, dynamic>> getClientMetrics(String id,
      {int days = 30}) async {
    final response = await _apiClient.get(
      '/kcc-id/admin/clients/$id/metrics',
      queryParams: {'days': days.toString()},
    );
    return response['data'] as Map<String, dynamic>;
  }
}
