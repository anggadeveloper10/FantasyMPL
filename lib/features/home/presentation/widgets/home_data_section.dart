import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../models/article_model.dart';
import '../../models/match_model.dart';
import '../../models/standing_model.dart';
import 'article_card.dart';
import 'match_card.dart';
import 'standings_table.dart';

class HomeDataSection extends StatelessWidget {
  final List<MatchModel> matches;
  final List<StandingModel> standings;
  final List<ArticleModel> articles;

  const HomeDataSection({
    super.key,
    required this.matches,
    required this.standings,
    required this.articles,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (matches.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Match Center',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              TextButton(
                onPressed: () => context.go(AppConstants.matchesRoute),
                child: const Text('Lihat semua'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...matches
              .take(3)
              .map(
                (match) => MatchCard(
                  match: match,
                  onTap: () {
                    context.push(AppConstants.matchDetailRoute, extra: match);
                  },
                ),
              ),
          const SizedBox(height: 20),
        ],
        if (standings.isNotEmpty) ...[
          const Text(
            'Current Standings',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          StandingsTable(standings: standings),
          const SizedBox(height: 20),
        ],
        if (articles.isNotEmpty) ...[
          const Text(
            'Latest News',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          ...articles
              .take(3)
              .map(
                (article) => ArticleCard(
                  article: article,
                  onTap: () => context.push(
                    AppConstants.articleDetailPath(article.slug),
                    extra: article,
                  ),
                ),
              ),
        ] else ...[
          const Text(
            'Latest News',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'Belum ada berita terbaru.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
          ),
        ],
      ],
    );
  }
}
