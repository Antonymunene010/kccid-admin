import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/dashboard_service.dart';
import '../models/dashboard_stats.dart';

final dashboardServiceProvider =
    Provider<DashboardService>((ref) => DashboardService());

final dashboardStatsProvider =
    FutureProvider.autoDispose<DashboardStats>((ref) async {
  final service = ref.watch(dashboardServiceProvider);
  return await service.getStats();
});

final loginTrendsProvider =
    FutureProvider.autoDispose.family<List<LoginTrend>, int>((ref, days) async {
  final service = ref.watch(dashboardServiceProvider);
  return await service.getLoginTrends(days: days);
});

final providerDistributionProvider =
    FutureProvider.autoDispose<List<ProviderDistribution>>((ref) async {
  final service = ref.watch(dashboardServiceProvider);
  return await service.getProviderDistribution();
});

final topClientAppsProvider =
    FutureProvider.autoDispose.family<List<TopClientApp>, int>(
        (ref, limit) async {
  final service = ref.watch(dashboardServiceProvider);
  return await service.getTopClientApps(limit: limit);
});
