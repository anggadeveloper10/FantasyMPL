import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import 'home_section_title.dart';

class ExploreMpl extends StatelessWidget {
  const ExploreMpl({super.key});

  @override
  Widget build(BuildContext context) {
    final destinations = [
      (Icons.sports_esports_rounded, 'Matches', AppConstants.matchesRoute),
      (Icons.leaderboard_rounded, 'Standings', AppConstants.standingsRoute),
      (Icons.shield_rounded, 'Teams', AppConstants.teamsRoute),
      (Icons.groups_rounded, 'Players', AppConstants.playersRoute),
      (
        Icons.emoji_events_rounded,
        'Tournaments',
        AppConstants.tournamentsRoute,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeSectionTitle(
          title: 'Explore MPL',
          subtitle: 'Jelajahi liga dan para pesertanya',
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = (constraints.maxWidth - 24) / 4;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: destinations.map((item) {
                return SizedBox(
                  width: itemWidth,
                  child: InkWell(
                    onTap: () {
                      if (item.$3 == AppConstants.playersRoute ||
                          item.$3 == AppConstants.tournamentsRoute) {
                        context.push(item.$3);
                      } else {
                        context.go(item.$3);
                      }
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Icon(item.$1, color: AppColors.secondary, size: 23),
                          const SizedBox(height: 8),
                          Text(
                            item.$2,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
