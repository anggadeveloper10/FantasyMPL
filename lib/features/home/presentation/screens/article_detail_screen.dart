import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_theme.dart';
import '../../providers/home_provider.dart';
import '../../models/article_model.dart';
import '../widgets/weekly_award_poll_widget.dart';

class ArticleDetailPage extends ConsumerWidget {
  const ArticleDetailPage({super.key, required this.slug, this.initialArticle});

  final String slug;
  final ArticleModel? initialArticle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final article = initialArticle;
    if (article != null) {
      return ArticleDetailScreen(article: article);
    }

    final articleState = ref.watch(articleBySlugProvider(slug));
    return articleState.when(
      data: (article) => ArticleDetailScreen(article: article),
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Artikel')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.article_outlined,
                  size: 44,
                  color: AppColors.secondary,
                ),
                const SizedBox(height: 14),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                TextButton(
                  onPressed: () => ref.invalidate(articleBySlugProvider(slug)),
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

class ArticleDetailScreen extends StatelessWidget {
  final ArticleModel article;

  const ArticleDetailScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.background,
            foregroundColor: Colors.white,
            pinned: true,
            expandedHeight: 280,
            title: const Text(
              'MPL NEWS',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _buildCover(),
              collapseMode: CollapseMode.parallax,
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _categoryBadge(article.category),
                  const SizedBox(height: 16),
                  Text(
                    article.title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 25,
                      height: 1.25,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _articleMetadata(),
                  if (article.excerpt.trim().isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      article.excerpt,
                      style: const TextStyle(
                        color: Color(0xFFB8B8C5),
                        fontSize: 15,
                        height: 1.7,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Divider(color: Colors.white.withValues(alpha: 0.08)),
                  const SizedBox(height: 24),
                  SelectableText(
                    article.content.trim().isNotEmpty
                        ? article.content.trim()
                        : 'Konten lengkap artikel belum tersedia.',
                    style: const TextStyle(
                      color: Color(0xFFD5D5DF),
                      fontSize: 15,
                      height: 1.8,
                    ),
                  ),
                  if (article.weeklyAwardPollId != null)
                    WeeklyAwardPollWidget(
                      pollId: article.weeklyAwardPollId!,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCover() {
    final imageUrl = article.coverImageUrl;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (imageUrl != null && imageUrl.isNotEmpty)
          CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.cover,
            placeholder: (_, _) => _coverFallback(),
            errorWidget: (_, _, _) => _coverFallback(),
          )
        else
          _coverFallback(),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.05),
                Colors.black.withValues(alpha: 0.75),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _coverFallback() {
    return const ColoredBox(
      color: AppColors.surfaceLight,
      child: Center(
        child: Icon(
          Icons.newspaper_rounded,
          size: 64,
          color: AppColors.secondary,
        ),
      ),
    );
  }

  Widget _categoryBadge(String category) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        category.replaceAll('_', ' ').toUpperCase(),
        style: const TextStyle(
          color: AppColors.secondary,
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _articleMetadata() {
    final date = article.publishedAt ?? article.createdAt;
    final formattedDate = date == null
        ? 'Tanggal tidak tersedia'
        : '${date.toLocal().day.toString().padLeft(2, '0')}/'
              '${date.toLocal().month.toString().padLeft(2, '0')}/'
              '${date.toLocal().year}';

    return Row(
      children: [
        const Icon(Icons.person_outline, color: Colors.white38, size: 16),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            article.authorName,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ),
        const Icon(
          Icons.calendar_today_outlined,
          color: Colors.white38,
          size: 13,
        ),
        const SizedBox(width: 6),
        Text(
          formattedDate,
          style: const TextStyle(color: Colors.white54, fontSize: 12),
        ),
      ],
    );
  }
}
