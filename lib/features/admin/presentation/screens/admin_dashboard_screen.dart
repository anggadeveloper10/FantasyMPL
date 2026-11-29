import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../providers/admin_provider.dart';
import '../widgets/admin_stat_card.dart';
import '../widgets/admin_menu_card.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  static const Color background = Color(0xFF0D0E17);
  static const Color purple = Color(0xFF9B83FF);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(adminDashboardProvider);

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: RefreshIndicator(
          color: purple,
          backgroundColor: const Color(0xFF191A27),
          onRefresh: () => ref.refresh(adminDashboardProvider.future),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 25, 20, 30),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildHeader(),
                    const SizedBox(height: 30),

                    const Text(
                      'OVERVIEW',
                      style: TextStyle(
                        color: Color(0xFF9293A5),
                        fontSize: 11,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 15),

                    dashboard.when(
                      loading: () => const SizedBox(
                        height: 200,
                        child: Center(
                          child: CircularProgressIndicator(color: purple),
                        ),
                      ),
                      error: (error, stack) => _buildError(ref, error),
                      data: (data) => _buildStatistics(data),
                    ),

                    const SizedBox(height: 30),

                    const Text(
                      'CONTENT MANAGEMENT',
                      style: TextStyle(
                        color: Color(0xFF9293A5),
                        fontSize: 11,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 15),

                    AdminMenuCard(
                      title: 'Teams Management',
                      description: 'Kelola tim MPL Indonesia',
                      icon: Icons.shield_outlined,
                      color: Color(0xFF9B83FF),
                      onTap: () => context.push(AppConstants.adminTeamsRoute),
                    ),

                    const SizedBox(height: 12),

                    AdminMenuCard(
                      title: 'Players Management',
                      description: 'Kelola data pemain',
                      icon: Icons.person_outline,
                      color: Color(0xFF00D9A5),
                      onTap: () => context.push(AppConstants.adminPlayersRoute),
                    ),

                    const SizedBox(height: 12),

                    AdminMenuCard(
                      title: 'Roster Management',
                      description: 'Atur pemain dalam tim dan season',
                      icon: Icons.groups_outlined,
                      color: Color(0xFF00D9A5),
                      onTap: () => context.push(AppConstants.adminRostersRoute),
                    ),

                    const SizedBox(height: 12),

                    AdminMenuCard(
                      title: 'Tournaments',
                      description: 'Kelola turnamen dan season',
                      icon: Icons.emoji_events_outlined,
                      color: Color(0xFFFFD166),
                      onTap: () =>
                          context.push(AppConstants.adminTournamentsRoute),
                    ),

                    const SizedBox(height: 12),

                    AdminMenuCard(
                      title: 'News Management',
                      description: 'Buat dan kelola artikel MPL',
                      icon: Icons.article_outlined,
                      color: Color(0xFF72C7FF),
                      onTap: () =>
                          context.push(AppConstants.adminArticlesRoute),
                    ),

                    const SizedBox(height: 12),

                    AdminMenuCard(
                      title: 'Match Management',
                      description: 'Kelola pertandingan dan game',
                      icon: Icons.sports_esports_outlined,
                      color: Color(0xFFFFA44C),
                      onTap: () => context.push(AppConstants.adminMatchesRoute),
                    ),

                    const SizedBox(height: 12),

                    AdminMenuCard(
                      title: 'Standings Management',
                      description: 'Lihat klasemen berdasarkan season',
                      icon: Icons.leaderboard_outlined,
                      color: Color(0xFF9B83FF),
                      onTap: () =>
                          context.push(AppConstants.adminStandingsRoute),
                    ),

                    const SizedBox(height: 12),

                    AdminMenuCard(
                      title: 'Statistics Management',
                      description: 'Lihat statistik pemain dan tim',
                      icon: Icons.analytics_outlined,
                      color: Color(0xFF66CDAA),
                      onTap: () =>
                          context.push(AppConstants.adminStatisticsRoute),
                    ),

                    const SizedBox(height: 12),

                    AdminMenuCard(
                      title: 'Input Match Statistics',
                      description: 'Input K/D/A pemain dalam satu pertandingan',
                      icon: Icons.bar_chart_rounded,
                      color: Color(0xFFB69CFF),
                      onTap: () =>
                          context.push(AppConstants.adminBulkStatisticsRoute),
                    ),

                    const SizedBox(height: 12),

                    AdminMenuCard(
                      title: 'Fantasy MPL',
                      description:
                          'Atur harga DM dan statistik per-game Fantasy',
                      icon: Icons.stars_outlined,
                      color: Color(0xFFFFD166),
                      onTap: () => context.push(AppConstants.adminFantasyRoute),
                    ),

                    const SizedBox(height: 35),

                    const Center(
                      child: Text(
                        'MPL INDONESIA ADMIN PANEL',
                        style: TextStyle(
                          color: Color(0xFF555666),
                          fontSize: 10,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: purple.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.admin_panel_settings_outlined,
            color: purple,
            size: 26,
          ),
        ),
        const SizedBox(width: 13),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MPL INDONESIA',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Administrator Dashboard',
                style: TextStyle(color: Color(0xFF9293A5), fontSize: 12),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF191A27),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.dashboard_outlined, color: purple),
        ),
      ],
    );
  }

  Widget _buildStatistics(dynamic data) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: AdminStatCard(
                title: 'Total Teams',
                value: data.totalTeams,
                icon: Icons.shield_outlined,
                color: const Color(0xFF9B83FF),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AdminStatCard(
                title: 'Total Players',
                value: data.totalPlayers,
                icon: Icons.people_outline,
                color: const Color(0xFF00D9A5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: AdminStatCard(
                title: 'Total Matches',
                value: data.totalMatches,
                icon: Icons.sports_esports_outlined,
                color: const Color(0xFFFFA44C),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AdminStatCard(
                title: 'Live Matches',
                value: data.liveMatches,
                icon: Icons.live_tv_outlined,
                color: const Color(0xFFFF5263),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: AdminStatCard(
                title: 'Tournaments',
                value: data.totalTournaments,
                icon: Icons.emoji_events_outlined,
                color: const Color(0xFFFFD166),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AdminStatCard(
                title: 'Articles',
                value: data.totalArticles,
                icon: Icons.article_outlined,
                color: const Color(0xFF54B7FF),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildError(WidgetRef ref, Object error) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF191A27),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            color: Color(0xFFFF6B6B),
            size: 35,
          ),
          const SizedBox(height: 12),
          const Text(
            'Dashboard belum dapat dimuat',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 7),
          Text(
            error.toString(),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF9293A5), fontSize: 11),
          ),
          const SizedBox(height: 15),
          TextButton.icon(
            onPressed: () => ref.invalidate(adminDashboardProvider),
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
            style: TextButton.styleFrom(foregroundColor: purple),
          ),
        ],
      ),
    );
  }
}
