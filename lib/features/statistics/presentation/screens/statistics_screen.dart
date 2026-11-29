import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../players/presentation/widgets/player_jersey_avatar.dart';
import '../../models/statistic_model.dart';
import '../../providers/statistics_provider.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final overview = ref.watch(statisticsOverviewProvider);
    final players = ref.watch(playerStatisticsProvider);
    final teams = ref.watch(teamStatisticsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF090A12),
      appBar: AppBar(
        backgroundColor: const Color(0xFF11111B),
        foregroundColor: Colors.white,
        title: const Text(
          'STATISTICS CENTER',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
        ),
      ),
      body: RefreshIndicator(
        color: const Color(0xFFB69CFF),
        onRefresh: () async {
          await Future.wait([
            ref.refresh(statisticsOverviewProvider.future),
            ref.refresh(playerStatisticsProvider.future),
            ref.refresh(teamStatisticsProvider.future),
          ]);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            overview.when(
              loading: () => const SizedBox(
                height: 110,
                child: Center(
                  child: CircularProgressIndicator(color: Color(0xFFB69CFF)),
                ),
              ),
              error: (error, _) => _StatisticsMessage(
                title: 'Overview unavailable',
                message: 'Statistics data could not be loaded.',
                onRetry: () => ref.invalidate(statisticsOverviewProvider),
              ),
              data: (data) => _OverviewGrid(data: data),
            ),
            const SizedBox(height: 28),
            const Text(
              'LEADERBOARD',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.7,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _TabButton(
                  label: 'PLAYERS',
                  selected: _selectedTab == 0,
                  onTap: () => setState(() => _selectedTab = 0),
                ),
                const SizedBox(width: 9),
                _TabButton(
                  label: 'TEAMS',
                  selected: _selectedTab == 1,
                  onTap: () => setState(() => _selectedTab = 1),
                ),
              ],
            ),
            const SizedBox(height: 15),
            if (_selectedTab == 0)
              players.when(
                loading: () => const _LoadingIndicator(),
                error: (error, _) => _StatisticsMessage(
                  title: 'Player statistics unavailable',
                  message: 'Could not load player leaderboard.',
                  onRetry: () => ref.invalidate(playerStatisticsProvider),
                ),
                data: (items) => _Leaderboard(entries: items, isPlayers: true),
              )
            else
              teams.when(
                loading: () => const _LoadingIndicator(),
                error: (error, _) => _StatisticsMessage(
                  title: 'Team statistics unavailable',
                  message: 'Could not load team leaderboard.',
                  onRetry: () => ref.invalidate(teamStatisticsProvider),
                ),
                data: (items) => _Leaderboard(entries: items, isPlayers: false),
              ),
          ],
        ),
      ),
    );
  }
}

class _OverviewGrid extends StatelessWidget {
  final StatisticsOverview data;

  const _OverviewGrid({required this.data});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('MATCHES', data.totalMatches, Icons.sports_esports_rounded),
      ('COMPLETED', data.completedMatches, Icons.check_circle_outline),
      ('UPCOMING', data.upcomingMatches, Icons.schedule_rounded),
      ('TEAMS', data.totalTeams, Icons.groups_rounded),
      ('PLAYERS', data.totalPlayers, Icons.person_rounded),
    ];

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: items.map((item) {
        return SizedBox(
          width: (MediaQuery.sizeOf(context).width - 50) / 2,
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFF191A27),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(item.$3, color: const Color(0xFFB69CFF), size: 20),
                const SizedBox(height: 13),
                Text(
                  '${item.$2}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.$1,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF71304B) : const Color(0xFF191A27),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : Colors.white54,
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

class _Leaderboard extends StatelessWidget {
  final List<StatisticEntry> entries;
  final bool isPlayers;

  const _Leaderboard({required this.entries, required this.isPlayers});

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const _StatisticsMessage(
        title: 'No statistics available',
        message: 'Leaderboard data will appear here when published.',
      );
    }

    return Column(
      children: entries.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xFF191A27),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: index < 3 ? const Color(0xFFB69CFF) : Colors.white54,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (isPlayers)
                PlayerJerseyAvatar(
                  width: 42,
                  height: 42,
                  photoUrl: item.image,
                  teamName: item.subtitle,
                  borderRadius: BorderRadius.circular(21),
                )
              else
                CircleAvatar(
                  radius: 21,
                  backgroundColor: const Color(0xFF292638),
                  backgroundImage: item.image != null && item.image!.isNotEmpty
                      ? NetworkImage(item.image!)
                      : null,
                  child: item.image == null || item.image!.isEmpty
                      ? const Icon(
                          Icons.shield_rounded,
                          color: Color(0xFFB69CFF),
                        )
                      : null,
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (item.subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.subtitle!,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Text(
                item.valueLabel,
                style: const TextStyle(
                  color: Color(0xFF00D6A0),
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(30),
      child: Center(child: CircularProgressIndicator(color: Color(0xFFB69CFF))),
    );
  }
}

class _StatisticsMessage extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const _StatisticsMessage({
    required this.title,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF191A27),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.analytics_outlined,
            color: Color(0xFFB69CFF),
            size: 35,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('TRY AGAIN')),
        ],
      ),
    );
  }
}
