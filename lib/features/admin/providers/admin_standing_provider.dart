import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/mpl_data_refresh_provider.dart';
import '../data/admin_standing_repository.dart';
import '../../home/models/standing_model.dart';

final adminStandingRepositoryProvider = Provider<AdminStandingRepository>((
  ref,
) {
  return AdminStandingRepository();
});

final adminStandingsProvider =
    FutureProvider.family<List<StandingModel>, String>((ref, seasonId) {
      ref.watch(mplDataRefreshProvider);
      return ref.read(adminStandingRepositoryProvider).getStandings(seasonId);
    });
