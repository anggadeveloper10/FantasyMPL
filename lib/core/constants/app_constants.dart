class AppConstants {
  AppConstants._();

  static const appName = 'MPL Indonesia';
  static const appVersion = '1.0.0';

  static const loginRoute = '/login';
  static const registerRoute = '/register';
  static const homeRoute = '/home';
  static const matchesRoute = '/matches';
  static const standingsRoute = '/standings';
  static const teamsRoute = '/teams';
  static const teamDetailRoute = '/teams/:teamId';
  static const profileRoute = '/profile';
  static const profileSettingsRoute = '/profile/settings';
  static const personalInformationRoute = '/profile/personal-information';
  static const favoriteTeamsRoute = '/profile/favorite-teams';
  static const helpSupportRoute = '/profile/help';
  static const aboutRoute = '/profile/about';
  static const playersRoute = '/players';
  static const playerDetailRoute = '/players/:playerId';
  static const newsRoute = '/news';
  static const articleDetailRoute = '/news/:slug';
  static const tournamentsRoute = '/tournaments';
  static const adminDashboardRoute = '/admin';
  static const adminArticlesRoute = '/admin/articles';
  static const adminTeamsRoute = '/admin/teams';
  static const adminPlayersRoute = '/admin/players';
  static const adminRostersRoute = '/admin/rosters';
  static const adminMatchesRoute = '/admin/matches';
  static const adminStatisticsRoute = '/admin/statistics';
  static const adminBulkStatisticsRoute = '/admin/statistics/bulk';
  static const adminSingleStatisticsRoute = '/admin/statistics/player';
  static const adminStandingsRoute = '/admin/standings';
  static const adminTournamentsRoute = '/admin/tournaments';
  static const adminFantasyRoute = '/admin/fantasy';
  static const fantasyRoute = '/fantasy';
  static const fantasyLeaguesRoute = '/fantasy/leagues';
  static const fantasyLeagueDetailRoute = '/fantasy/leagues/:leagueId';
  static const matchDetailRoute = '/match-detail';

  static String articleDetailPath(String slug) =>
      '/news/${Uri.encodeComponent(slug)}';
  static String teamDetailPath(String id) =>
      '/teams/${Uri.encodeComponent(id)}';
  static String playerDetailPath(String id) =>
      '/players/${Uri.encodeComponent(id)}';
}
