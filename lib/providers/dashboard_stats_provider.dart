import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../YepAdmin/models/dashboard_stats_model.dart';
import '../YepAdmin/services/dashboard_service.dart';

final dashboardTimeFilterProvider = StateProvider<String>((ref) => 'This Month');

final dashboardStatsProvider = FutureProvider<DashboardStatsModel>((ref) async {
  final timeframe = ref.watch(dashboardTimeFilterProvider);
  return await DashboardService.fetchDashboardStats(timeframe: timeframe);
});
