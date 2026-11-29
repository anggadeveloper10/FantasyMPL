import 'package:dio/dio.dart';

import '../../../core/network/dio_client.dart';
import '../models/admin_article_model.dart';

class AdminArticleRepository {
  final Dio _dio = DioClient.instance;

  Future<List<AdminArticleModel>> getArticles() async {
    try {
      final response = await _dio.get('/articles/admin');
      final body = response.data;

      dynamic data = body;

      if (body is Map) {
        data = body['data'] ?? body['articles'] ?? body['items'];
      }

      // Beberapa response menggunakan data: { articles: [...] }
      if (data is Map) {
        data = data['articles'] ?? data['items'] ?? data['results'];
      }

      if (data is! List) return [];

      return data
          .whereType<Map>()
          .map(
            (item) =>
                AdminArticleModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal mengambil artikel'));
    }
  }

  Future<void> createArticle(AdminArticleModel article) async {
    try {
      await _dio.post('/articles', data: article.toJson());
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal membuat artikel'));
    }
  }

  Future<void> updateArticle(AdminArticleModel article) async {
    try {
      await _dio.put('/articles/${article.id}', data: article.toJson());
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal memperbarui artikel'));
    }
  }

  Future<void> publishArticle(String id) async {
    try {
      await _dio.patch('/articles/$id/publish');
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal memublikasikan artikel'));
    }
  }

  Future<void> archiveArticle(String id) async {
    try {
      await _dio.patch('/articles/$id/archive');
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal mengarsipkan artikel'));
    }
  }

  Future<void> deleteArticle(String id) async {
    try {
      await _dio.delete('/articles/$id');
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal menghapus artikel'));
    }
  }

  Future<String> uploadCover(String filePath) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
      });

      final response = await _dio.post('/media/image', data: formData);

      final body = response.data;
      final data = body is Map ? body['data'] : null;
      final url = data is Map ? data['url'] : null;

      if (url == null || url.toString().isEmpty) {
        throw Exception('Server tidak mengembalikan URL gambar');
      }

      return _absoluteUploadUrl(url.toString());
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal upload cover image'));
    }
  }

  String _absoluteUploadUrl(String url) {
    final parsed = Uri.parse(url);

    if (parsed.hasScheme) return url;

    final base = Uri.parse(_dio.options.baseUrl);

    // Base API menggunakan /api. File statis berada di /uploads.
    return base
        .replace(
          path: parsed.path.startsWith('/') ? parsed.path : '/${parsed.path}',
          query: parsed.hasQuery ? parsed.query : null,
        )
        .toString();
  }

  String _message(DioException e, String fallback) {
    final data = e.response?.data;

    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }

    return e.message ?? fallback;
  }
}
