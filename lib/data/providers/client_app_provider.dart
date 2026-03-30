import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/client_app_service.dart';
import '../../services/user_service.dart';
import '../models/models.dart';

final clientAppServiceProvider =
    Provider<ClientAppService>((ref) => ClientAppService());

class ClientAppListParams {
  final int page;
  final int perPage;
  final String? search;
  final String? status;
  final String? environment;

  ClientAppListParams({
    this.page = 1,
    this.perPage = 20,
    this.search,
    this.status,
    this.environment,
  });

  ClientAppListParams copyWith({
    int? page,
    int? perPage,
    String? search,
    String? status,
    String? environment,
  }) {
    return ClientAppListParams(
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
      search: search ?? this.search,
      status: status ?? this.status,
      environment: environment ?? this.environment,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ClientAppListParams &&
        other.page == page &&
        other.perPage == perPage &&
        other.search == search &&
        other.status == status &&
        other.environment == environment;
  }

  @override
  int get hashCode =>
      page.hashCode ^
      perPage.hashCode ^
      search.hashCode ^
      status.hashCode ^
      environment.hashCode;
}

final clientAppListParamsProvider = StateProvider<ClientAppListParams>((ref) {
  return ClientAppListParams();
});

final clientAppListProvider =
    FutureProvider.autoDispose<PaginatedResponse<ClientApp>>((ref) async {
  final service = ref.watch(clientAppServiceProvider);
  final params = ref.watch(clientAppListParamsProvider);
  return await service.getClientApps(
    page: params.page,
    perPage: params.perPage,
    search: params.search,
    status: params.status,
    environment: params.environment,
  );
});

final clientAppDetailProvider =
    FutureProvider.autoDispose.family<ClientApp, String>((ref, clientId) async {
  final service = ref.watch(clientAppServiceProvider);
  return await service.getClientApp(clientId);
});

final clientAppMetricsProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>((ref, clientId) async {
  final service = ref.watch(clientAppServiceProvider);
  return await service.getClientMetrics(clientId);
});
