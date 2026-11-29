import 'package:flutter/material.dart';

import '../../models/admin_article_model.dart';

class AdminArticleCard extends StatelessWidget {
  final AdminArticleModel article;
  final VoidCallback onEdit;
  final VoidCallback onPublish;
  final VoidCallback onArchive;
  final VoidCallback onDelete;

  const AdminArticleCard({
    super.key,
    required this.article,
    required this.onEdit,
    required this.onPublish,
    required this.onArchive,
    required this.onDelete,
  });

  static const purple = Color(0xFF9B83FF);

  Color get statusColor {
    switch (article.status) {
      case 'PUBLISHED':
        return const Color(0xFF00D9A5);
      case 'ARCHIVED':
        return const Color(0xFF9293A5);
      default:
        return const Color(0xFFFFC66D);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF191A27),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (article.coverImageUrl?.isNotEmpty == true)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                article.coverImageUrl!,
                height: 145,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _imageFallback(),
              ),
            )
          else
            _imageFallback(),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: Text(
                  article.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
              if (article.isFeatured)
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(Icons.star, color: Color(0xFFFFC66D), size: 19),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            article.excerpt?.isNotEmpty == true
                ? article.excerpt!
                : article.slug,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF9293A5), fontSize: 11),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _tag(article.category, purple),
              _tag(article.status, statusColor),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: Text(
                  article.authorName,
                  style: const TextStyle(
                    color: Color(0xFF9293A5),
                    fontSize: 10,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Edit',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, color: purple, size: 19),
              ),
              PopupMenuButton<String>(
                color: const Color(0xFF252638),
                onSelected: (value) {
                  switch (value) {
                    case 'publish':
                      onPublish();
                    case 'archive':
                      onArchive();
                    case 'delete':
                      onDelete();
                  }
                },
                itemBuilder: (_) => [
                  if (article.status != 'PUBLISHED')
                    const PopupMenuItem(
                      value: 'publish',
                      child: Text('Publish Article'),
                    ),
                  if (article.status != 'ARCHIVED')
                    const PopupMenuItem(
                      value: 'archive',
                      child: Text('Archive Article'),
                    ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Delete Article',
                      style: TextStyle(color: Color(0xFFFF6878)),
                    ),
                  ),
                ],
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.more_vert, color: Color(0xFF9293A5)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      height: 110,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF252638),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.article_outlined, color: purple, size: 36),
    );
  }

  Widget _tag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
