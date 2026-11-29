import 'package:flutter/material.dart';

import '../widgets/explore_mpl.dart';
import '../widgets/home_header.dart';
import '../widgets/home_hero_banner.dart';
import '../widgets/match_center.dart';
import '../widgets/news_carousel.dart';
import '../widgets/standings_preview.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          children: const [
            HomeHeader(),
            SizedBox(height: 26),
            HomeHeroBanner(),
            SizedBox(height: 28),
            ExploreMpl(),
            SizedBox(height: 28),
            MatchCenter(),
            SizedBox(height: 28),
            StandingsPreview(),
            SizedBox(height: 28),
            NewsCarousel(),
          ],
        ),
      ),
    );
  }
}
