import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../teams/models/player_model.dart';
import '../../../teams/providers/team_provider.dart';
import '../widgets/player_jersey_avatar.dart';

class PlayerDetailScreen extends ConsumerWidget {
  const PlayerDetailScreen({super.key, required this.playerId});

  final String playerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerDetailProvider(playerId));
    return player.when(
      data: (player) => _PlayerDetailContent(player: player),
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Detail pemain')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off_outlined,
                  color: AppColors.secondary,
                  size: 44,
                ),
                const SizedBox(height: 12),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                TextButton(
                  onPressed: () =>
                      ref.invalidate(playerDetailProvider(playerId)),
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayerDetailContent extends StatelessWidget {
  const _PlayerDetailContent({required this.player});

  final PlayerModel player;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(player.nickname)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: PlayerJerseyAvatar(
              width: 170,
              height: 190,
              photoUrl: player.photoUrl,
              teamName: player.teamName,
              teamLogoUrl: player.teamLogoUrl,
              borderRadius: BorderRadius.circular(28),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            player.nickname,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
          ),
          if (player.realName != null) ...[
            const SizedBox(height: 6),
            Text(
              player.realName!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            [
              if (player.role.isNotEmpty) player.role.replaceAll('_', ' '),
              player.nationality,
            ].join(' · '),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.secondary, fontSize: 12),
          ),
          if (player.teamName != null) ...[
            const SizedBox(height: 14),
            Center(
              child: ActionChip(
                avatar: const Icon(Icons.shield_outlined, size: 18),
                label: Text(player.teamName!),
                onPressed: player.teamId == null
                    ? null
                    : () => context.push(
                        AppConstants.teamDetailPath(player.teamId!),
                      ),
              ),
            ),
          ],
          if (player.bio != null) ...[
            const SizedBox(height: 24),
            Text(
              player.bio!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),
          ],
          const SizedBox(height: 28),
          const Text(
            'SEASON STATS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          if (player.seasonStats.isEmpty)
            const Text(
              'Statistik musim belum tersedia.',
              style: TextStyle(color: AppColors.textSecondary),
            )
          else
            ...player.seasonStats.map(
              (stats) => _SeasonStatsCard(stats: stats),
            ),
        ],
      ),
    );
  }
}

class _SeasonStatsCard extends StatelessWidget {
  const _SeasonStatsCard({required this.stats});

  final PlayerSeasonStat stats;

  @override
  Widget build(BuildContext context) {
    final title = stats.year == null
        ? stats.seasonName
        : '${stats.seasonName} · ${stats.year}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                _Stat(label: 'Matches', value: stats.matchesPlayed),
                _Stat(label: 'Wins', value: stats.matchesWon),
                _Stat(label: 'Kills', value: stats.kills),
                _Stat(label: 'Deaths', value: stats.deaths),
                _Stat(label: 'Assists', value: stats.assists),
                _Stat(label: 'MVP', value: stats.mvpCount),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: const TextStyle(
              color: AppColors.accent,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
