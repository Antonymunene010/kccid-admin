import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/user_service.dart';
import '../models/models.dart';

final userServiceProvider = Provider<UserService>((ref) => UserService());

class UserListParams {
  final int page;
  final int perPage;
  final String? search;
  final String? status;
  final String? provider;
  final bool? isAdmin;

  UserListParams({
    this.page = 1,
    this.perPage = 20,
    this.search,
    this.status,
    this.provider,
    this.isAdmin,
  });

  UserListParams copyWith({
    int? page,
    int? perPage,
    String? search,
    String? status,
    String? provider,
    bool? isAdmin,
  }) {
    return UserListParams(
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
      search: search ?? this.search,
      status: status ?? this.status,
      provider: provider ?? this.provider,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserListParams &&
        other.page == page &&
        other.perPage == perPage &&
        other.search == search &&
        other.status == status &&
        other.provider == provider &&
        other.isAdmin == isAdmin;
  }

  @override
  int get hashCode =>
      page.hashCode ^
      perPage.hashCode ^
      search.hashCode ^
      status.hashCode ^
      provider.hashCode ^
      (isAdmin?.hashCode ?? 0);
}

final userListParamsProvider = StateProvider<UserListParams>((ref) {
  return UserListParams();
});

final userListProvider =
    FutureProvider.autoDispose<PaginatedResponse<User>>((ref) async {
  final service = ref.watch(userServiceProvider);
  final params = ref.watch(userListParamsProvider);
  return await service.getUsers(
    page: params.page,
    perPage: params.perPage,
    search: params.search,
    status: params.status,
    provider: params.provider,
    isAdmin: params.isAdmin,
  );
});

final adminUserListParamsProvider = StateProvider<UserListParams>((ref) {
  return UserListParams(isAdmin: true);
});

final adminUserListProvider =
    FutureProvider.autoDispose<PaginatedResponse<User>>((ref) async {
  final service = ref.watch(userServiceProvider);
  final params = ref.watch(adminUserListParamsProvider);
  return await service.getUsers(
    page: params.page,
    perPage: params.perPage,
    search: params.search,
    status: params.status,
    provider: params.provider,
    isAdmin: true,
  );
});

final userDetailProvider =
    FutureProvider.autoDispose.family<User, String>((ref, userId) async {
  final service = ref.watch(userServiceProvider);
  return await service.getUser(userId);
});

final userSessionsProvider = FutureProvider.autoDispose
    .family<List<UserSession>, String>((ref, userId) async {
  final service = ref.watch(userServiceProvider);
  return await service.getUserSessions(userId);
});

final userAuditLogsProvider = FutureProvider.autoDispose
    .family<List<AuditLog>, String>((ref, userId) async {
  final service = ref.watch(userServiceProvider);
  return await service.getUserAuditLogs(userId);
});
