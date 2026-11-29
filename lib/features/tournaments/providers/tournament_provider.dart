import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/mpl_data_refresh_provider.dart';
import '../data/tournament_repository.dart';
import '../models/tournament_model.dart';

final tournamentRepositoryProvider = Provider<TournamentRepository>((ref) {
  return TournamentRepository();
});

final tournamentsProvider = FutureProvider<List<TournamentModel>>((ref) {
  ref.watch(mplDataRefreshProvider);
  return ref.watch(tournamentRepositoryProvider).getTournaments();
});
