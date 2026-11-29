import 'package:go_router/go_router.dart';

import '../features/home/presentation/screens/home_dashboard_screen.dart';
import '../features/home/models/match_model.dart';
import '../features/home/presentation/screens/standings_screen.dart'
    as feature_standings;
import '../features/home/models/article_model.dart';
import '../features/home/presentation/screens/article_detail_screen.dart';
import '../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../features/admin/presentation/screens/articles_management_screen.dart';
import '../features/admin/presentation/screens/bulk_match_statistics_screen.dart';
import '../features/admin/presentation/screens/matches_management_screen.dart';
import '../features/admin/presentation/screens/match_player_stat_form_screen.dart';
import '../features/admin/presentation/screens/players_management_screen.dart';
import '../features/admin/presentation/screens/roster_management_screen.dart';
import '../features/admin/presentation/screens/statistics_management_screen.dart';
import '../features/admin/presentation/screens/standings_management_screen.dart';
import '../features/admin/presentation/screens/fantasy_management_screen.dart';
import '../features/admin/presentation/screens/teams_management_screen.dart';
import '../features/admin/presentation/tournaments_management_screen.dart';
import '../features/admin/presentation/widgets/admin_route_guard.dart';
import '../features/matches/presentation/screens/matches_screen.dart'
    as feature_matches;
import '../features/statistics/presentation/screens/match_detail_screen.dart'
    as feature_match_detail;
import '../features/players/presentation/screens/player_detail_screen.dart'
    as feature_player_detail;
import '../features/players/presentation/screens/players_screen.dart'
    as feature_players;
import '../features/teams/presentation/screens/team_detail_screen.dart'
    as feature_team_detail;
import '../features/teams/presentation/screens/teams_screen.dart'
    as feature_teams;
import '../features/tournaments/presentation/screens/tournament_screen.dart';
import '../core/constants/app_constants.dart';
import '../core/features/auth/presentation/login_screen.dart';
import '../core/features/auth/presentation/register_screen.dart';
import '../navigation/main_navigation.dart';
import '../screens/fantasy/fantasy_screen.dart';
import '../screens/fantasy/fantasy_leagues_screen.dart';
import '../screens/match_detail/match_detail_screen.dart'
    as legacy_match_detail;
import '../screens/news/news_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/profile_subscreens.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppConstants.homeRoute,
    routes: [
      GoRoute(
        path: AppConstants.loginRoute,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppConstants.registerRoute,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppConstants.profileSettingsRoute,
        builder: (context, state) => const ProfileSettingsScreen(),
      ),
      GoRoute(
        path: AppConstants.personalInformationRoute,
        builder: (context, state) => const PersonalInformationScreen(),
      ),
      GoRoute(
        path: AppConstants.favoriteTeamsRoute,
        builder: (context, state) => const FavoriteTeamsScreen(),
      ),
      GoRoute(
        path: AppConstants.helpSupportRoute,
        builder: (context, state) => const HelpSupportScreen(),
      ),
      GoRoute(
        path: AppConstants.aboutRoute,
        builder: (context, state) => const AboutMplScreen(),
      ),
      GoRoute(
        path: AppConstants.adminDashboardRoute,
        builder: (context, state) =>
            const AdminRouteGuard(child: AdminDashboardScreen()),
      ),
      GoRoute(
        path: AppConstants.adminArticlesRoute,
        builder: (context, state) =>
            const AdminRouteGuard(child: ArticlesManagementScreen()),
      ),
      GoRoute(
        path: AppConstants.adminTeamsRoute,
        builder: (context, state) =>
            const AdminRouteGuard(child: TeamsManagementScreen()),
      ),
      GoRoute(
        path: AppConstants.adminPlayersRoute,
        builder: (context, state) =>
            const AdminRouteGuard(child: PlayersManagementScreen()),
      ),
      GoRoute(
        path: AppConstants.adminRostersRoute,
        builder: (context, state) =>
            const AdminRouteGuard(child: RosterManagementScreen()),
      ),
      GoRoute(
        path: AppConstants.adminMatchesRoute,
        builder: (context, state) =>
            const AdminRouteGuard(child: MatchesManagementScreen()),
      ),
      GoRoute(
        path: AppConstants.adminStatisticsRoute,
        builder: (context, state) =>
            const AdminRouteGuard(child: StatisticsManagementScreen()),
      ),
      GoRoute(
        path: AppConstants.adminBulkStatisticsRoute,
        builder: (context, state) =>
            const AdminRouteGuard(child: BulkMatchStatisticsScreen()),
      ),
      GoRoute(
        path: AppConstants.adminSingleStatisticsRoute,
        builder: (context, state) =>
            const AdminRouteGuard(child: MatchPlayerStatFormScreen()),
      ),
      GoRoute(
        path: AppConstants.adminStandingsRoute,
        builder: (context, state) =>
            const AdminRouteGuard(child: StandingsManagementScreen()),
      ),
      GoRoute(
        path: AppConstants.adminTournamentsRoute,
        builder: (context, state) =>
            const AdminRouteGuard(child: TournamentsManagementScreen()),
      ),
      GoRoute(
        path: AppConstants.adminFantasyRoute,
        builder: (context, state) =>
            const AdminRouteGuard(child: FantasyManagementScreen()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainNavigation(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.homeRoute,
                builder: (context, state) => const HomeDashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.matchesRoute,
                builder: (context, state) =>
                    const feature_matches.MatchesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.fantasyRoute,
                builder: (context, state) => const FantasyScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.standingsRoute,
                builder: (context, state) =>
                    const feature_standings.StandingsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.teamsRoute,
                builder: (context, state) => const feature_teams.TeamsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.profileRoute,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppConstants.playersRoute,
        builder: (context, state) => const feature_players.PlayersScreen(),
      ),
      GoRoute(
        path: AppConstants.playerDetailRoute,
        builder: (context, state) => feature_player_detail.PlayerDetailScreen(
          playerId: state.pathParameters['playerId']!,
        ),
      ),
      GoRoute(
        path: AppConstants.newsRoute,
        builder: (context, state) => const NewsScreen(),
      ),
      GoRoute(
        path: AppConstants.articleDetailRoute,
        builder: (context, state) {
          final article = state.extra;
          return ArticleDetailPage(
            slug: state.pathParameters['slug']!,
            initialArticle: article is ArticleModel ? article : null,
          );
        },
      ),
      GoRoute(
        path: AppConstants.tournamentsRoute,
        builder: (context, state) => const TournamentScreen(),
      ),
      GoRoute(
        path: AppConstants.teamDetailRoute,
        builder: (context, state) => feature_team_detail.TeamDetailScreen(
          teamId: state.pathParameters['teamId']!,
        ),
      ),
      GoRoute(
        path: AppConstants.matchDetailRoute,
        builder: (context, state) {
          final match = state.extra;
          return match is MatchModel
              ? feature_match_detail.MatchDetailScreen(match: match)
              : const legacy_match_detail.MatchDetailScreen();
        },
      ),
      GoRoute(
        path: AppConstants.fantasyLeaguesRoute,
        builder: (context, state) => const FantasyLeaguesScreen(),
      ),
      GoRoute(
        path: AppConstants.fantasyLeagueDetailRoute,
        builder: (context, state) => FantasyLeagueDetailScreen(
          leagueId: state.pathParameters['leagueId']!,
        ),
      ),
    ],
  );
}
