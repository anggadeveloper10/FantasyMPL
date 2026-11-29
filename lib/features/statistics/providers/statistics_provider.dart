import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/statistics_repository.dart';
import '../models/statistic_model.dart';

final statisticsRepositoryProvider = Provider<StatisticsRepository>((ref) {
  return StatisticsRepository();
});

final statisticsOverviewProvider = FutureProvider<StatisticsOverview>((ref) {
  return ref.read(statisticsRepositoryProvider).getOverview();
});

final playerStatisticsProvider = FutureProvider<List<StatisticEntry>>((ref) {
  return ref.read(statisticsRepositoryProvider).getPlayerStatistics();
});

final teamStatisticsProvider = FutureProvider<List<StatisticEntry>>((ref) {
  return ref.read(statisticsRepositoryProvider).getTeamStatistics();
});
