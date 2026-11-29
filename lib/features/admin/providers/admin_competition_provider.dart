import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/mpl_data_refresh_provider.dart';
import '../data/admin_competition_repository.dart';
import '../models/admin_competition_model.dart';

final adminCompetitionRepositoryProvider = Provider<AdminCompetitionRepository>(
  (ref) {
    return AdminCompetitionRepository();
  },
);

final adminTournamentsProvider = FutureProvider<List<AdminTournamentModel>>((
  ref,
) {
  ref.watch(mplDataRefreshProvider);
  return ref.read(adminCompetitionRepositoryProvider).getTournaments();
});

final adminSeasonsProvider =
    FutureProvider.family<List<AdminSeasonModel>, String>((ref, tournamentId) {
      ref.watch(mplDataRefreshProvider);
      return ref
          .read(adminCompetitionRepositoryProvider)
          .getSeasons(tournamentId);
    });
