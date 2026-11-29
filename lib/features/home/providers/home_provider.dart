import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/mpl_data_refresh_provider.dart';
import '../data/home_repository.dart';
import '../models/article_model.dart';
import '../models/match_model.dart';
import '../models/player_model.dart';
import '../models/standing_model.dart';
import '../models/team_summary_model.dart';

class HomeData {
  final List<ArticleModel> articles;
  final List<MatchModel> matches;
  final List<StandingModel> standings;
  final List<TeamSummaryModel> teams;

  const HomeData({
    this.articles = const [],
    this.matches = const [],
    this.standings = const [],
    this.teams = const [],
  });
}

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository();
});

final homeDataProvider = FutureProvider<HomeData>((ref) async {
  ref.watch(mplDataRefreshProvider);
  final repository = ref.watch(homeRepositoryProvider);

  final results = await Future.wait<Object>([
    repository.getFeaturedMatches(),
    repository.getFeaturedArticles(),
    repository.getStandings(),
    repository.getFeaturedTeams(),
  ]);

  return HomeData(
    matches: results[0] as List<MatchModel>,
    articles: results[1] as List<ArticleModel>,
    standings: results[2] as List<StandingModel>,
    teams: results[3] as List<TeamSummaryModel>,
  );
});

final newsArticlesProvider = FutureProvider<List<ArticleModel>>((ref) {
  return ref.watch(homeRepositoryProvider).getArticles();
});

final articleBySlugProvider = FutureProvider.family<ArticleModel, String>((
  ref,
  slug,
) {
  return ref.watch(homeRepositoryProvider).getArticleBySlug(slug);
});

final matchesProvider = FutureProvider<List<MatchModel>>((ref) {
  ref.watch(mplDataRefreshProvider);
  return ref.watch(homeRepositoryProvider).getMatches();
});

final teamsProvider = FutureProvider<List<TeamSummaryModel>>((ref) {
  ref.watch(mplDataRefreshProvider);
  return ref.watch(homeRepositoryProvider).getTeams();
});

final playersProvider = FutureProvider<List<PlayerModel>>((ref) {
  ref.watch(mplDataRefreshProvider);
  return ref.watch(homeRepositoryProvider).getPlayers();
});

final standingsProvider = FutureProvider<List<StandingModel>>((ref) {
  ref.watch(mplDataRefreshProvider);
  return ref.watch(homeRepositoryProvider).getStandings();
});
