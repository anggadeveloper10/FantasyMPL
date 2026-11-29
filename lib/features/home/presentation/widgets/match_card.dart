import 'package:flutter/material.dart';

import '../../../../app/app_theme.dart';
import '../../models/match_model.dart';

class MatchCard extends StatelessWidget {
  final MatchModel match;
  final VoidCallback? onTap;

  const MatchCard({super.key, required this.match, this.onTap});

  @override
  Widget build(BuildContext context) {
    final status = match.status;
    final isLive = status == 'LIVE';
    final isCompleted = status == 'COMPLETED';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Row(
          children: [
            Expanded(child: _team(match.homeTeam, alignRight: false)),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  constraints: const BoxConstraints(minWidth: 82),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isLive
                        ? AppColors.danger.withValues(alpha: 0.14)
                        : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isCompleted
                        ? '${match.homeScore} - ${match.awayScore}'
                        : (match.status.isEmpty ? '-' : match.status[0]),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isLive ? AppColors.danger : AppColors.secondary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  match.stage ?? 'MPL Indonesia',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 8,
                  ),
                ),
              ],
            ),
            Expanded(child: _team(match.awayTeam, alignRight: true)),
          ],
        ),
      ),
    );
  }

  Widget _team(MatchTeamModel team, {required bool alignRight}) {
    final name = team.shortName.isEmpty ? team.name : team.shortName;
    final logo = team.logoUrl;
    final logoWidget = CircleAvatar(
      radius: 17,
      backgroundColor: AppColors.surfaceLight,
      child: logo == null || logo.isEmpty
          ? const Icon(
              Icons.shield_outlined,
              size: 18,
              color: AppColors.secondary,
            )
          : ClipOval(
              child: Image.network(
                logo,
                width: 34,
                height: 34,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.shield_outlined,
                  size: 18,
                  color: AppColors.secondary,
                ),
              ),
            ),
    );

    return Row(
      mainAxisAlignment: alignRight
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      children: [
        if (!alignRight) logoWidget,
        if (!alignRight) const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: alignRight
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: alignRight ? TextAlign.right : TextAlign.left,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                team.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ),
        if (alignRight) const SizedBox(width: 8),
        if (alignRight) logoWidget,
      ],
    );
  }
}
