import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/admin_article_model.dart';
import '../../providers/admin_article_provider.dart';
import '../widgets/admin_article_card.dart';
import 'article_form_screen.dart';

class ArticlesManagementScreen extends ConsumerStatefulWidget {
  const ArticlesManagementScreen({super.key});

  @override
  ConsumerState<ArticlesManagementScreen> createState() =>
      _ArticlesManagementScreenState();
}

class _ArticlesManagementScreenState
    extends ConsumerState<ArticlesManagementScreen> {
  String _filter = 'ALL';

  static const purple = Color(0xFF9B83FF);

  Future<void> _openForm({AdminArticleModel? article}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ArticleFormScreen(article: article)),
    );

    if (result == true && mounted) {
      ref.invalidate(adminArticlesProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Artikel berhasil disimpan')),
      );
    }
  }

  Future<void> _performAction(AdminArticleModel article, String action) async {
    final actionText = switch (action) {
      'publish' => 'memublikasikan',
      'archive' => 'mengarsipkan',
      _ => 'menghapus',
    };

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF191A27),
        title: Text(
          'Konfirmasi ${actionText[0].toUpperCase()}${actionText.substring(1)}',
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          'Apakah kamu yakin ingin $actionText artikel "${article.title}"?',
          style: const TextStyle(color: Color(0xFF9293A5)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('BATAL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'LANJUTKAN',
              style: TextStyle(
                color: action == 'delete' ? const Color(0xFFFF6878) : purple,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      final repository = ref.read(adminArticleRepositoryProvider);

      switch (action) {
        case 'publish':
          await repository.publishArticle(article.id);
          break;
        case 'archive':
          await repository.archiveArticle(article.id);
          break;
        case 'delete':
          await repository.deleteArticle(article.id);
          break;
      }

      ref.invalidate(adminArticlesProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Berhasil $actionText artikel')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal $actionText artikel: $e')));
    }
  }

  Future<void> _refresh() async {
    ref.invalidate(adminArticlesProvider);
    await ref.read(adminArticlesProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final articlesState = ref.watch(adminArticlesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0E17),
        foregroundColor: Colors.white,
        title: const Text(
          'News Management',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(adminArticlesProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: purple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('NEW ARTICLE'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 62,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              children: [
                _filterChip('ALL'),
                _filterChip('DRAFT'),
                _filterChip('PUBLISHED'),
                _filterChip('ARCHIVED'),
              ],
            ),
          ),
          Expanded(
            child: articlesState.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator(color: purple)),
              error: (error, stack) => _error(error),
              data: (articles) {
                final filtered = _filter == 'ALL'
                    ? articles
                    : articles
                          .where((article) => article.status == _filter)
                          .toList();

                filtered.sort((a, b) {
                  final aDate = a.createdAt;
                  final bDate = b.createdAt;

                  if (aDate == null && bDate == null) return 0;
                  if (aDate == null) return 1;
                  if (bDate == null) return -1;

                  return bDate.compareTo(aDate);
                });

                if (filtered.isEmpty) {
                  return RefreshIndicator(
                    color: purple,
                    onRefresh: _refresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 130),
                        Icon(
                          Icons.article_outlined,
                          size: 55,
                          color: Color(0xFF55566A),
                        ),
                        SizedBox(height: 15),
                        Center(
                          child: Text(
                            'Belum ada artikel pada kategori ini.',
                            style: TextStyle(color: Color(0xFF9293A5)),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  color: purple,
                  onRefresh: _refresh,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final article = filtered[index];

                      return AdminArticleCard(
                        article: article,
                        onEdit: () => _openForm(article: article),
                        onPublish: () => _performAction(article, 'publish'),
                        onArchive: () => _performAction(article, 'archive'),
                        onDelete: () => _performAction(article, 'delete'),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String value) {
    final selected = _filter == value;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(value),
        selected: selected,
        onSelected: (_) => setState(() => _filter = value),
        selectedColor: purple,
        backgroundColor: const Color(0xFF191A27),
        side: BorderSide.none,
        labelStyle: TextStyle(
          color: selected ? Colors.white : const Color(0xFF9293A5),
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _error(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              color: Color(0xFFFF6878),
              size: 42,
            ),
            const SizedBox(height: 12),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF9293A5), fontSize: 12),
            ),
            TextButton(
              onPressed: () => ref.invalidate(adminArticlesProvider),
              child: const Text('COBA LAGI', style: TextStyle(color: purple)),
            ),
          ],
        ),
      ),
    );
  }
}
