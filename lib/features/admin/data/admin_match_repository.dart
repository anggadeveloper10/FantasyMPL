import 'package:dio/dio.dart';

import '../../../core/network/dio_client.dart';
import '../models/admin_match_model.dart';

class AdminMatchRepository {
  final Dio _dio = DioClient.instance;

  Future<List<AdminMatchModel>> getMatches({
    String? status,
    String? seasonId,
  }) async {
    try {
      final response = await _dio.get(
        '/matches',
        queryParameters: {
          if (status != null && status != 'ALL') 'status': status,
          if (seasonId != null) 'seasonId': seasonId,
        },
      );

      final data = _extractList(response.data, 'matches');

      return data.map(AdminMatchModel.fromJson).toList();
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal mengambil pertandingan'));
    }
  }

  Future<AdminMatchModel> getMatchDetail(String id) async {
    try {
      final response = await _dio.get('/matches/$id');
      final body = response.data;

      final data = body is Map ? body['data'] ?? body['match'] ?? body : body;

      if (data is! Map) {
        throw Exception('Format detail pertandingan tidak valid');
      }

      return AdminMatchModel.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal mengambil detail pertandingan'));
    }
  }

  Future<void> createMatch(AdminMatchModel match) async {
    try {
      await _dio.post('/matches', data: match.toCreateJson());
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal membuat pertandingan'));
    }
  }

  Future<void> updateMatch(AdminMatchModel match) async {
    try {
      await _dio.put('/matches/${match.id}', data: match.toCreateJson());
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal memperbarui pertandingan'));
    }
  }

  Future<void> updateStatus(String id, String status) async {
    try {
      await _dio.patch('/matches/$id/status', data: {'status': status});
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal memperbarui status'));
    }
  }

  Future<void> addGame(String matchId, AdminMatchGameModel game) async {
    try {
      await _dio.post('/matches/$matchId/games', data: game.toCreateJson());
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal menambahkan game'));
    }
  }

  Future<void> deleteGame(String matchId, String gameId) async {
    try {
      await _dio.delete('/matches/$matchId/games/$gameId');
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal menghapus game'));
    }
  }

  Future<void> deleteMatch(String id) async {
    try {
      await _dio.delete('/matches/$id');
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal menghapus pertandingan'));
    }
  }

  List<Map<String, dynamic>> _extractList(dynamic body, String key) {
    dynamic data = body;

    if (body is Map) {
      data = body['data'] ?? body[key] ?? body['items'];
    }

    if (data is Map) {
      data = data[key] ?? data['items'] ?? data['results'];
    }

    if (data is! List) return [];

    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  String _message(DioException e, String fallback) {
    final data = e.response?.data;

    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }

    return e.message ?? fallback;
  }
}
