import 'package:dio/dio.dart';

import '../../../core/network/dio_client.dart';
import '../models/admin_player_model.dart';

class AdminPlayerRepository {
  final Dio _dio = DioClient.instance;

  Future<List<AdminPlayerModel>> getPlayers({
    String? search,
    String? role,
  }) async {
    try {
      final response = await _dio.get(
        '/players',
        queryParameters: {
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
          if (role != null && role.isNotEmpty) 'role': role,
        },
      );

      final body = response.data;
      dynamic rawData = body;

      if (body is Map) {
        rawData = body['data'] ?? body['players'] ?? body['items'];
      }

      if (rawData is Map) {
        rawData = rawData['players'] ?? rawData['items'] ?? [];
      }

      if (rawData is! List) return [];

      return rawData
          .whereType<Map>()
          .map(
            (item) =>
                AdminPlayerModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } on DioException catch (e) {
      throw Exception(_errorMessage(e, 'Gagal mengambil data pemain'));
    }
  }

  Future<AdminPlayerModel> getPlayer(String id) async {
    try {
      final response = await _dio.get('/players/$id');
      final body = Map<String, dynamic>.from(response.data as Map);
      final data = body['data'];

      return AdminPlayerModel.fromJson(
        data is Map ? Map<String, dynamic>.from(data) : body,
      );
    } on DioException catch (e) {
      throw Exception(_errorMessage(e, 'Gagal mengambil detail pemain'));
    }
  }

  Future<void> createPlayer(AdminPlayerModel player) async {
    try {
      await _dio.post('/players', data: player.toJson());
    } on DioException catch (e) {
      throw Exception(_errorMessage(e, 'Gagal menambahkan pemain'));
    }
  }

  Future<void> updatePlayer(AdminPlayerModel player) async {
    try {
      await _dio.put('/players/${player.id}', data: player.toJson());
    } on DioException catch (e) {
      throw Exception(_errorMessage(e, 'Gagal memperbarui pemain'));
    }
  }

  Future<void> deletePlayer(String id) async {
    try {
      await _dio.delete('/players/$id');
    } on DioException catch (e) {
      throw Exception(_errorMessage(e, 'Gagal menghapus pemain'));
    }
  }

  String _errorMessage(DioException e, String fallback) {
    final data = e.response?.data;

    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }

    return e.message ?? fallback;
  }
}
