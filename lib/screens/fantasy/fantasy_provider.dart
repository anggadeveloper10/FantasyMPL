import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fantasy_models.dart';
import 'fantasy_repository.dart';

final fantasyRepositoryProvider = Provider<FantasyRepository>(
  (ref) => FantasyRepository(),
);

final fantasySeasonsProvider = FutureProvider<List<FantasySeasonOption>>(
  (ref) => ref.read(fantasyRepositoryProvider).getSeasons(),
);

final fantasySeasonDataProvider =
    FutureProvider.family<FantasySeasonData, ({String seasonId, int? week})>(
      (ref, query) => ref
          .read(fantasyRepositoryProvider)
          .getSeason(seasonId: query.seasonId, week: query.week),
    );

final fantasyLeaguesProvider =
    FutureProvider.family<List<FantasyLeagueOption>, String>(
      (ref, seasonId) =>
          ref.read(fantasyRepositoryProvider).getLeagues(seasonId),
    );

final fantasyLeagueLeaderboardProvider =
    FutureProvider.family<FantasyLeagueLeaderboard, String>(
      (ref, leagueId) =>
          ref.read(fantasyRepositoryProvider).getLeagueLeaderboard(leagueId),
    );
