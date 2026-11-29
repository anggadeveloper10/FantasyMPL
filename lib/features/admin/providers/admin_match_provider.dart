import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/mpl_data_refresh_provider.dart';
import '../data/admin_match_repository.dart';
import '../models/admin_match_model.dart';

final adminMatchRepositoryProvider = Provider<AdminMatchRepository>((ref) {
  return AdminMatchRepository();
});

final adminMatchesProvider = FutureProvider<List<AdminMatchModel>>((ref) {
  ref.watch(mplDataRefreshProvider);
  return ref.read(adminMatchRepositoryProvider).getMatches();
});

final adminMatchDetailProvider = FutureProvider.family<AdminMatchModel, String>(
  (ref, id) {
    ref.watch(mplDataRefreshProvider);
    return ref.read(adminMatchRepositoryProvider).getMatchDetail(id);
  },
);
