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
      '/kccid/v1/admin/clients',
      queryParams: queryParams,
    );

    final data = response['clients'] as List<dynamic>;

    return PaginatedResponse(
      data: data
          .map((e) => ClientApp.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: response['total'] as int? ?? data.length,
      page: response['page'] as int? ?? page,
      perPage: response['per_page'] as int? ?? perPage,
      lastPage: response['total_pages'] as int? ?? 1,
    );
  }

  Future<ClientApp> getClientApp(String id) async {
    final response = await _apiClient.get('/kccid/v1/admin/clients/$id');
    return ClientApp.fromJson(response['client'] as Map<String, dynamic>);
  }

  Future<ClientApp> createClientApp(Map<String, dynamic> data) async {
    final response = await _apiClient.post(
      '/kccid/v1/admin/clients',
      body: data,
    );
    return ClientApp.fromJson(response['client'] as Map<String, dynamic>);
  }

  Future<ClientApp> updateClientApp(String id, Map<String, dynamic> data) async {
    final response = await _apiClient.put(
      '/kccid/v1/admin/clients/$id',
      body: data,
    );
    return ClientApp.fromJson(response['client'] as Map<String, dynamic>);
  }

  Future<void> deleteClientApp(String id) async {
    await _apiClient.delete('/kccid/v1/admin/clients/$id');
  }

  Future<String> rotateClientSecret(String id) async {
    final response =
        await _apiClient.post('/kccid/v1/admin/clients/$id/rotate-secret');
    return response['client_secret'] as String;
  }

  Future<Map<String, dynamic>> getClientMetrics(String id,
      {int days = 30}) async {
    final response = await _apiClient.get(
      '/kccid/v1/admin/clients/$id/metrics',
      queryParams: {'days': days.toString()},
    );
    return response as Map<String, dynamic>;
  }
}
