import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/audit_service.dart';
import '../../services/user_service.dart';
import '../models/models.dart';

final auditServiceProvider = Provider<AuditService>((ref) => AuditService());

class AuditLogParams {
  final int page;
  final int perPage;
  final String? action;
  final String? actorId;
  final String? targetType;
  final String? clientId;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool? success;

  AuditLogParams({
    this.page = 1,
    this.perPage = 50,
    this.action,
    this.actorId,
    this.targetType,
    this.clientId,
    this.startDate,
    this.endDate,
    this.success,
  });

  AuditLogParams copyWith({
    int? page,
    int? perPage,
    String? action,
    String? actorId,
    String? targetType,
    String? clientId,
    DateTime? startDate,
    DateTime? endDate,
    bool? success,
  }) {
    return AuditLogParams(
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
      action: action ?? this.action,
      actorId: actorId ?? this.actorId,
      targetType: targetType ?? this.targetType,
      clientId: clientId ?? this.clientId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      success: success ?? this.success,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuditLogParams &&
        other.page == page &&
        other.perPage == perPage &&
        other.action == action &&
        other.actorId == actorId &&
        other.targetType == targetType &&
        other.clientId == clientId &&
        other.startDate == startDate &&
        other.endDate == endDate &&
        other.success == success;
  }

  @override
  int get hashCode =>
      page.hashCode ^
      perPage.hashCode ^
      action.hashCode ^
      actorId.hashCode ^
      targetType.hashCode ^
      clientId.hashCode ^
      startDate.hashCode ^
      endDate.hashCode ^
      success.hashCode;
}

final auditLogParamsProvider = StateProvider<AuditLogParams>((ref) {
  return AuditLogParams();
});

final auditLogListProvider =
    FutureProvider.autoDispose<PaginatedResponse<AuditLog>>((ref) async {
  final service = ref.watch(auditServiceProvider);
  final params = ref.watch(auditLogParamsProvider);
  return await service.getAuditLogs(
    page: params.page,
    perPage: params.perPage,
    action: params.action,
    actorId: params.actorId,
    targetType: params.targetType,
    clientId: params.clientId,
    startDate: params.startDate,
    endDate: params.endDate,
    success: params.success,
  );
});

final availableActionsProvider =
    FutureProvider.autoDispose<List<String>>((ref) async {
  final service = ref.watch(auditServiceProvider);
  return await service.getAvailableActions();
});
