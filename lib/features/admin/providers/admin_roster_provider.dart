import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/mpl_data_refresh_provider.dart';
import '../data/admin_roster_repository.dart';
import '../models/admin_roster_model.dart';

final adminRosterRepositoryProvider = Provider<AdminRosterRepository>((ref) {
  return AdminRosterRepository();
});

final adminPlayerRosterProvider =
    FutureProvider.family<List<AdminRosterModel>, String>((ref, playerId) {
      ref.watch(mplDataRefreshProvider);
      return ref.read(adminRosterRepositoryProvider).getPlayerRoster(playerId);
    });
