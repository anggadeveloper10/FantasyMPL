import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../features/home/presentation/widgets/article_card.dart';
import '../../features/home/providers/home_provider.dart';

class NewsScreen extends ConsumerWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(newsArticlesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'News',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _introBanner(),
          const SizedBox(height: 26),
          const Text(
            'LATEST UPDATES',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 14),
          articles.when(
            data: (items) => items.isEmpty
                ? _emptyState()
                : Column(
                    children: items
                        .map(
                          (article) => ArticleCard(
                            article: article,
                            onTap: () => context.push(
                              AppConstants.articleDetailPath(article.slug),
                              extra: article,
                            ),
                          ),
                        )
                        .toList(),
                  ),
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => _emptyState(
              message: 'Berita gagal dimuat. Periksa koneksi ke server.',
            ),
          ),
        ],
      ),
    );
  }

  Widget _introBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF39206F), Color(0xFF19152F)],
        ),
      ),
      child: const Row(
        children: [
          Icon(Icons.article_rounded, color: AppColors.secondary, size: 40),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MPL News',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
                ),
                SizedBox(height: 5),
                Text(
                  'Follow the latest stories from the league.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState({
    String message =
        'Berita dan artikel MPL Indonesia akan muncul setelah sumber berita resmi terhubung.',
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 45),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.newspaper_rounded,
            color: AppColors.primary,
            size: 44,
          ),
          const SizedBox(height: 16),
          const Text(
            'No News Yet',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
