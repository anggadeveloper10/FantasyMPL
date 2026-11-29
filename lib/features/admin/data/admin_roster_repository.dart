import 'package:dio/dio.dart';

import '../../../core/network/dio_client.dart';
import '../models/admin_roster_model.dart';

class AdminRosterRepository {
  final Dio _dio = DioClient.instance;

  Future<List<AdminRosterModel>> getPlayerRoster(String playerId) async {
    try {
      final response = await _dio.get('/players/$playerId/roster');

      final body = response.data;
      dynamic data = body;

      if (body is Map) {
        data = body['data'] ?? body['roster'] ?? [];
      }

      if (data is! List) return [];

      return data
          .whereType<Map>()
          .map(
            (item) =>
                AdminRosterModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal mengambil riwayat roster'));
    }
  }

  Future<void> assignPlayer({
    required String playerId,
    required String teamId,
    required String seasonId,
    String? jerseyName,
    DateTime? joinedAt,
  }) async {
    try {
      await _dio.post(
        '/players/$playerId/roster',
        data: {
          'teamId': teamId,
          'seasonId': seasonId,
          'jerseyName': jerseyName,
          if (joinedAt != null) 'joinedAt': joinedAt.toIso8601String(),
        },
      );
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal memasukkan pemain ke roster'));
    }
  }

  String _message(DioException e, String fallback) {
    final data = e.response?.data;

    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }

    return e.message ?? fallback;
  }
}
