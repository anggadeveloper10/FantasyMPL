import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/mpl_data_refresh_provider.dart';
import '../data/admin_player_repository.dart';
import '../models/admin_player_model.dart';

final adminPlayerRepositoryProvider = Provider<AdminPlayerRepository>((ref) {
  return AdminPlayerRepository();
});

final adminPlayersProvider = FutureProvider<List<AdminPlayerModel>>((ref) {
  ref.watch(mplDataRefreshProvider);
  return ref.read(adminPlayerRepositoryProvider).getPlayers();
});
