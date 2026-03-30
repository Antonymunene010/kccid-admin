import '../data/models/models.dart';
import 'api_client.dart';

class DashboardService {
  static final DashboardService _instance = DashboardService._internal();
  factory DashboardService() => _instance;
  DashboardService._internal();

  final _apiClient = ApiClient();

  Future<DashboardStats> getStats() async {
    final response = await _apiClient.get('/kccid/v1/admin/dashboard/stats');
    return DashboardStats.fromJson(response as Map<String, dynamic>);
  }

  Future<List<LoginTrend>> getLoginTrends({int days = 30}) async {
    final response = await _apiClient.get(
      '/kccid/v1/admin/dashboard/login-trends',
      queryParams: {'days': days.toString()},
    );
    final data = response['trends'] as List<dynamic>;
    return data
        .map((e) => LoginTrend.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<ProviderDistribution>> getProviderDistribution() async {
    final response =
        await _apiClient.get('/kccid/v1/admin/dashboard/provider-distribution');
    final data = response['distribution'] as List<dynamic>;
    return data
        .map((e) => ProviderDistribution.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<TopClientApp>> getTopClientApps({int limit = 5}) async {
    final response = await _apiClient.get(
      '/kccid/v1/admin/dashboard/top-clients',
      queryParams: {'limit': limit.toString()},
    );
    final data = response['clients'] as List<dynamic>;
    return data
        .map((e) => TopClientApp.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
