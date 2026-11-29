import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../providers/home_provider.dart';
import 'article_card.dart';
import 'home_section_title.dart';

class NewsCarousel extends ConsumerWidget {
  const NewsCarousel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(newsArticlesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionTitle(
          title: 'Latest News',
          subtitle: 'Kabar terbaru MPL Indonesia',
          actionLabel: 'Semua',
          onAction: () => context.push(AppConstants.newsRoute),
        ),
        const SizedBox(height: 12),
        articles.when(
          data: (items) {
            if (items.isEmpty) {
              return const _NewsMessage('Belum ada berita terbaru.');
            }
            return SizedBox(
              height: 132,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final article = items[index];
                  return SizedBox(
                    width: 310,
                    child: ArticleCard(
                      article: article,
                      onTap: () => context.push(
                        AppConstants.articleDetailPath(article.slug),
                        extra: article,
                      ),
                    ),
                  );
                },
              ),
            );
          },
          loading: () => const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => _NewsMessage(
            'Berita gagal dimuat.\n$error',
            action: TextButton(
              onPressed: () => ref.invalidate(newsArticlesProvider),
              child: const Text('Coba lagi'),
            ),
          ),
        ),
      ],
    );
  }
}

class _NewsMessage extends StatelessWidget {
  const _NewsMessage(this.message, {this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          ?action,
        ],
      ),
    );
  }
}
