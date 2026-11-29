import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/mpl_data_refresh_provider.dart';
import '../data/team_repository.dart';
import '../models/player_model.dart';
import '../models/team_model.dart';

final teamRepositoryProvider = Provider<TeamRepository>((ref) {
  return TeamRepository();
});

final teamsProvider = FutureProvider<List<TeamModel>>((ref) {
  ref.watch(mplDataRefreshProvider);
  return ref.watch(teamRepositoryProvider).getTeams();
});

final teamDetailProvider = FutureProvider.family<TeamModel, String>((ref, id) {
  ref.watch(mplDataRefreshProvider);
  return ref.watch(teamRepositoryProvider).getTeamById(id);
});

final playersProvider = FutureProvider<List<PlayerModel>>((ref) {
  ref.watch(mplDataRefreshProvider);
  return ref.watch(teamRepositoryProvider).getPlayers();
});

final playerDetailProvider = FutureProvider.family<PlayerModel, String>((
  ref,
  id,
) {
  ref.watch(mplDataRefreshProvider);
  return ref.watch(teamRepositoryProvider).getPlayerById(id);
});
