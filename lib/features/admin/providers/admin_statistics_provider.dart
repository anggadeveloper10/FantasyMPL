import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/admin_statistics_repository.dart';
import '../models/admin_statistics_model.dart';

final adminStatisticsRepositoryProvider = Provider<AdminStatisticsRepository>((
  ref,
) {
  return AdminStatisticsRepository();
});

final adminPlayerStatisticsProvider =
    FutureProvider.family<List<AdminPlayerStatistic>, String>((ref, seasonId) {
      return ref
          .read(adminStatisticsRepositoryProvider)
          .getPlayerStatistics(seasonId: seasonId);
    });

final adminTeamStatisticsProvider =
    FutureProvider.family<List<AdminTeamStatistic>, String>((ref, seasonId) {
      return ref
          .read(adminStatisticsRepositoryProvider)
          .getTeamStatistics(seasonId: seasonId);
    });
