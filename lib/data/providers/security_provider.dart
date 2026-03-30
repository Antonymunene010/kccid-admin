import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/security_service.dart';
import '../../services/user_service.dart';
import '../models/models.dart';

final securityServiceProvider =
    Provider<SecurityService>((ref) => SecurityService());

class SecurityAlertParams {
  final int page;
  final int perPage;
  final String? type;
  final String? severity;
  final bool? resolved;

  SecurityAlertParams({
    this.page = 1,
    this.perPage = 20,
    this.type,
    this.severity,
    this.resolved,
  });

  SecurityAlertParams copyWith({
    int? page,
    int? perPage,
    String? type,
    String? severity,
    bool? resolved,
  }) {
    return SecurityAlertParams(
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
      type: type ?? this.type,
      severity: severity ?? this.severity,
      resolved: resolved ?? this.resolved,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SecurityAlertParams &&
        other.page == page &&
        other.perPage == perPage &&
        other.type == type &&
        other.severity == severity &&
        other.resolved == resolved;
  }

  @override
  int get hashCode =>
      page.hashCode ^
      perPage.hashCode ^
      type.hashCode ^
      severity.hashCode ^
      resolved.hashCode;
}

final securityAlertParamsProvider = StateProvider<SecurityAlertParams>((ref) {
  return SecurityAlertParams();
});

final securityAlertListProvider =
    FutureProvider.autoDispose<PaginatedResponse<SecurityAlert>>((ref) async {
  final service = ref.watch(securityServiceProvider);
  final params = ref.watch(securityAlertParamsProvider);
  return await service.getAlerts(
    page: params.page,
    perPage: params.perPage,
    type: params.type,
    severity: params.severity,
    resolved: params.resolved,
  );
});

final securityMetricsProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final service = ref.watch(securityServiceProvider);
  return await service.getSecurityMetrics();
});

final suspiciousIpsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final service = ref.watch(securityServiceProvider);
  return await service.getSuspiciousIps();
});

final blockedIpsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final service = ref.watch(securityServiceProvider);
  return await service.getBlockedIps();
});
