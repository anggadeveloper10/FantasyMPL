import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/admin_article_repository.dart';
import '../models/admin_article_model.dart';

final adminArticleRepositoryProvider = Provider<AdminArticleRepository>((ref) {
  return AdminArticleRepository();
});

final adminArticlesProvider = FutureProvider<List<AdminArticleModel>>((ref) {
  return ref.read(adminArticleRepositoryProvider).getArticles();
});
