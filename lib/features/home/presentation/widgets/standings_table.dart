import 'package:flutter/material.dart';

import '../../../../app/app_theme.dart';
import '../../models/standing_model.dart';

class StandingsTable extends StatelessWidget {
  final List<StandingModel> standings;
  final int limit;

  const StandingsTable({super.key, required this.standings, this.limit = 5});

  @override
  Widget build(BuildContext context) {
    final rows = standings.take(limit).toList();
    if (rows.isEmpty) {
      return const Text(
        'Klasemen belum tersedia.',
        style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: Row(
              children: [
                SizedBox(width: 24, child: _HeaderCell('#')),
                Expanded(child: _HeaderCell('TEAM')),
                SizedBox(width: 32, child: _HeaderCell('MP')),
                SizedBox(width: 62, child: _HeaderCell('W-D-L')),
                SizedBox(width: 38, child: _HeaderCell('PTS')),
              ],
            ),
          ),
          ...rows.map((standing) => _StandingRow(standing: standing)),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    textAlign: TextAlign.center,
    style: const TextStyle(
      color: AppColors.textSecondary,
      fontSize: 8,
      fontWeight: FontWeight.w900,
    ),
  );
}

class _StandingRow extends StatelessWidget {
  const _StandingRow({required this.standing});

  final StandingModel standing;

  @override
  Widget build(BuildContext context) {
    final team = standing.team;
    final logoUrl = team.logoUrl;
    final gameDifference = standing.gameDifference > 0
        ? '+${standing.gameDifference}'
        : '${standing.gameDifference}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0x12FFFFFF))),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '${standing.position}',
              style: const TextStyle(
                color: AppColors.secondary,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: AppColors.surfaceLight,
                  child: logoUrl == null || logoUrl.isEmpty
                      ? const Icon(
                          Icons.shield_outlined,
                          size: 16,
                          color: AppColors.secondary,
                        )
                      : ClipOval(
                          child: Image.network(
                            logoUrl,
                            width: 30,
                            height: 30,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.shield_outlined,
                              size: 16,
                              color: AppColors.secondary,
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        team.shortName.isEmpty ? team.name : team.shortName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Game ${standing.gameWins}-${standing.gameLosses} ($gameDifference)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 8,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 32,
            child: Text(
              '${standing.played}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10),
            ),
          ),
          SizedBox(
            width: 62,
            child: Text(
              '${standing.won}-${standing.drawn}-${standing.lost}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
            ),
          ),
          SizedBox(
            width: 38,
            child: Text(
              '${standing.points}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.accent,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
