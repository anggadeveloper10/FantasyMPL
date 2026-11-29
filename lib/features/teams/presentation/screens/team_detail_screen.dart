import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../players/presentation/widgets/player_card.dart';
import '../../models/team_model.dart';
import '../../providers/team_provider.dart';

class TeamDetailScreen extends ConsumerWidget {
  const TeamDetailScreen({super.key, required this.teamId});

  final String teamId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final team = ref.watch(teamDetailProvider(teamId));
    return team.when(
      data: (team) => _TeamDetailContent(team: team),
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Detail tim')),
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
                  onPressed: () => ref.invalidate(teamDetailProvider(teamId)),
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

class _TeamDetailContent extends StatelessWidget {
  const _TeamDetailContent({required this.team});

  final TeamModel team;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 220,
            title: Text(team.name),
            flexibleSpace: FlexibleSpaceBar(
              background: _TeamBanner(team: team),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          team.shortName.isEmpty ? team.name : team.shortName,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      if (team.foundedYear != null)
                        Text(
                          'Since ${team.foundedYear}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    team.country,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  if (team.description != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      team.description!,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.6,
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),
                  Text(
                    'Roster (${team.players.length})',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (team.players.isEmpty)
                    const Text(
                      'Roster tim belum tersedia.',
                      style: TextStyle(color: AppColors.textSecondary),
                    )
                  else
                    ...team.players.map(
                      (player) => PlayerCard(
                        player: player,
                        onTap: () => context.push(
                          AppConstants.playerDetailPath(player.id),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamBanner extends StatelessWidget {
  const _TeamBanner({required this.team});

  final TeamModel team;

  @override
  Widget build(BuildContext context) {
    final imageUrl = team.bannerUrl;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (imageUrl != null && imageUrl.isNotEmpty)
          CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.cover,
            errorWidget: (_, _, _) => const _BannerFallback(),
            placeholder: (_, _) => const _BannerFallback(),
          )
        else
          const _BannerFallback(),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.1),
                AppColors.background.withValues(alpha: 0.95),
              ],
            ),
          ),
          child: Center(child: _TeamLogo(url: team.logoUrl)),
        ),
      ],
    );
  }
}

class _TeamLogo extends StatelessWidget {
  const _TeamLogo({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final imageUrl = url;
    if (imageUrl == null || imageUrl.isEmpty) {
      return const Icon(
        Icons.shield_rounded,
        color: AppColors.secondary,
        size: 72,
      );
    }
    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: 88,
      height: 88,
      fit: BoxFit.contain,
      errorWidget: (_, _, _) => const Icon(
        Icons.shield_rounded,
        color: AppColors.secondary,
        size: 72,
      ),
    );
  }
}

class _BannerFallback extends StatelessWidget {
  const _BannerFallback();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(color: AppColors.surfaceLight);
  }
}
