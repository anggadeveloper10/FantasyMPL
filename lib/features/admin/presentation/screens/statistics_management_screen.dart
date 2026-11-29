import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../players/presentation/widgets/player_jersey_avatar.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../models/admin_statistics_model.dart';
import '../../providers/admin_competition_provider.dart';
import '../../providers/admin_statistics_provider.dart';

class StatisticsManagementScreen extends ConsumerStatefulWidget {
  const StatisticsManagementScreen({super.key});

  @override
  ConsumerState<StatisticsManagementScreen> createState() =>
      _StatisticsManagementScreenState();
}

class _StatisticsManagementScreenState
    extends ConsumerState<StatisticsManagementScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String? _seasonId;

  static const purple = Color(0xFF9B83FF);
  static const background = Color(0xFF0D0E17);
  static const cardColor = Color(0xFF191A27);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tournamentsState = ref.watch(adminTournamentsProvider);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: Colors.white,
        title: const Text(
          'Statistics Management',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Input match statistics',
            onPressed: () =>
                context.push(AppConstants.adminSingleStatisticsRoute),
            icon: const Icon(Icons.add_chart_rounded),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: purple,
          labelColor: purple,
          unselectedLabelColor: Colors.white54,
          tabs: const [
            Tab(text: 'PLAYERS'),
            Tab(text: 'TEAMS'),
          ],
        ),
      ),
      body: tournamentsState.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: purple)),
        error: (error, stack) => _error(error),
        data: (tournaments) {
          final seasons = tournaments
              .expand((tournament) => tournament.seasons)
              .toList();
          if (seasons.isEmpty) {
            return _empty('Belum ada season. Buat season terlebih dahulu.');
          }

          final valid = seasons.any((s) => s.id == _seasonId);
          final selectedId = valid ? _seasonId! : seasons.first.id;

          if (_seasonId != selectedId) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() => _seasonId = selectedId);
            });
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: DropdownButtonFormField<String>(
                  initialValue: selectedId,
                  dropdownColor: cardColor,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Pilih season',
                    labelStyle: const TextStyle(color: Colors.white60),
                    filled: true,
                    fillColor: cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: seasons.map((season) {
                    return DropdownMenuItem<String>(
                      value: season.id,
                      child: Text(season.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _seasonId = value);
                    }
                  },
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [_playersTab(selectedId), _teamsTab(selectedId)],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _playersTab(String seasonId) {
    final state = ref.watch(adminPlayerStatisticsProvider(seasonId));

    return RefreshIndicator(
      color: purple,
      onRefresh: () async {
        ref.invalidate(adminPlayerStatisticsProvider(seasonId));
        await ref.read(adminPlayerStatisticsProvider(seasonId).future);
      },
      child: state.when(
        loading: () => _loading(),
        error: (error, stack) => _scrollMessage(
          'Gagal memuat statistik pemain: $error',
          retry: () => ref.invalidate(adminPlayerStatisticsProvider(seasonId)),
        ),
        data: (players) {
          if (players.isEmpty) {
            return _scrollMessage(
              'Belum ada statistik pemain untuk season ini.',
            );
          }

          final sorted = [...players]
            ..sort((a, b) {
              final mvp = b.mvpCount.compareTo(a.mvpCount);
              if (mvp != 0) return mvp;
              return b.kills.compareTo(a.kills);
            });

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              _sectionHeading('PLAYER LEADERBOARD', '${players.length} pemain'),
              const SizedBox(height: 12),
              ...sorted.asMap().entries.map(
                (entry) => _playerCard(entry.value, entry.key + 1),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _teamsTab(String seasonId) {
    final state = ref.watch(adminTeamStatisticsProvider(seasonId));

    return RefreshIndicator(
      color: purple,
      onRefresh: () async {
        ref.invalidate(adminTeamStatisticsProvider(seasonId));
        await ref.read(adminTeamStatisticsProvider(seasonId).future);
      },
      child: state.when(
        loading: () => _loading(),
        error: (error, stack) => _scrollMessage(
          'Gagal memuat statistik tim: $error',
          retry: () => ref.invalidate(adminTeamStatisticsProvider(seasonId)),
        ),
        data: (teams) {
          if (teams.isEmpty) {
            return _scrollMessage('Belum ada statistik tim untuk season ini.');
          }

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              _sectionHeading('TEAM PERFORMANCE', '${teams.length} tim'),
              const SizedBox(height: 12),
              _teamTableHeader(),
              const SizedBox(height: 8),
              ...teams.asMap().entries.map(
                (entry) => _teamRow(entry.value, entry.key + 1),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sectionHeading(String title, String subtitle) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(color: Colors.white54, fontSize: 10),
        ),
      ],
    );
  }

  Widget _playerCard(AdminPlayerStatistic player, int rank) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.045)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: purple.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  '#$rank',
                  style: const TextStyle(
                    color: purple,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              PlayerJerseyAvatar(
                width: 42,
                height: 42,
                photoUrl: player.photoUrl,
                teamName: player.teamName,
                borderRadius: BorderRadius.circular(10),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      player.playerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        if (player.teamName != null) player.teamName!,
                        if (player.role != null) player.role!,
                      ].join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    player.kda.toStringAsFixed(2),
                    style: const TextStyle(
                      color: purple,
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                    ),
                  ),
                  const Text(
                    'KDA',
                    style: TextStyle(color: Colors.white54, fontSize: 9),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              _statCell('KILLS', player.kills.toString()),
              _statCell('DEATHS', player.deaths.toString()),
              _statCell('ASSISTS', player.assists.toString()),
              _statCell('MVP', player.mvpCount.toString()),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _progressInfo(
                  'MATCH WIN RATE',
                  '${player.winRate.toStringAsFixed(1)}%',
                  player.winRate / 100,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  '${player.matchesWon}/${player.matchesPlayed} matches won',
                  textAlign: TextAlign.end,
                  style: const TextStyle(color: Colors.white54, fontSize: 10),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statCell(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 8,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _progressInfo(String label, String value, double progress) {
    final safeProgress = progress.clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.white54, fontSize: 8),
            ),
            Text(
              value,
              style: const TextStyle(
                color: purple,
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: safeProgress,
            minHeight: 5,
            backgroundColor: Colors.white10,
            color: purple,
          ),
        ),
      ],
    );
  }

  Widget _teamTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF252638),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        children: [
          SizedBox(width: 25, child: _HeaderText('#')),
          Expanded(flex: 4, child: _HeaderText('TEAM')),
          Expanded(child: _HeaderText('MP', center: true)),
          Expanded(child: _HeaderText('W', center: true)),
          Expanded(child: _HeaderText('L', center: true)),
          Expanded(child: _HeaderText('WR', center: true)),
          SizedBox(
            width: 32,
            child: _HeaderText('PTS', center: true, accent: true),
          ),
        ],
      ),
    );
  }

  Widget _teamRow(AdminTeamStatistic team, int rank) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 25,
            child: Text(
              rank.toString(),
              style: TextStyle(
                color: rank <= 3 ? purple : Colors.white54,
                fontWeight: FontWeight.w900,
                fontSize: 11,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              team.teamName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ),
          _teamNumber(team.played),
          _teamNumber(team.won),
          _teamNumber(team.lost),
          _teamNumber('${team.winRate.toStringAsFixed(0)}%'),
          SizedBox(
            width: 32,
            child: Text(
              team.points.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: purple,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _teamNumber(Object value) {
    return Expanded(
      child: Text(
        value.toString(),
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _loading() {
    return const Center(child: CircularProgressIndicator(color: purple));
  }

  Widget _scrollMessage(String message, {VoidCallback? retry}) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 100),
        Icon(
          retry == null ? Icons.analytics_outlined : Icons.cloud_off_outlined,
          color: Colors.white38,
          size: 42,
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white60, fontSize: 12),
          ),
        ),
        if (retry != null) ...[
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: retry,
              child: const Text('COBA LAGI', style: TextStyle(color: purple)),
            ),
          ),
        ],
      ],
    );
  }

  Widget _error(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Gagal memuat season: $error',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.redAccent),
        ),
      ),
    );
  }

  Widget _empty(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white54),
        ),
      ),
    );
  }
}

class _HeaderText extends StatelessWidget {
  final String text;
  final bool center;
  final bool accent;

  const _HeaderText(this.text, {this.center = false, this.accent = false});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: center ? TextAlign.center : TextAlign.start,
      style: TextStyle(
        color: accent ? const Color(0xFF9B83FF) : Colors.white54,
        fontSize: 9,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}
