import 'package:dio/dio.dart';

import '../../../core/network/dio_client.dart';
import '../models/admin_team_model.dart';

class AdminTeamRepository {
  final Dio _dio = DioClient.instance;

  Future<List<AdminTeamModel>> getTeams() async {
    try {
      final response = await _dio.get('/teams');
      final body = response.data;

      dynamic rawData = body;

      if (body is Map) {
        rawData = body['data'] ?? body['teams'] ?? body['items'];
      }

      if (rawData is Map) {
        rawData = rawData['teams'] ?? rawData['items'] ?? [];
      }

      if (rawData is! List) return [];

      return rawData
          .whereType<Map>()
          .map(
            (item) => AdminTeamModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } on DioException catch (e) {
      throw Exception(
        e.response?.data is Map
            ? e.response?.data['message']?.toString() ??
                  'Gagal mengambil data tim'
            : e.message ?? 'Gagal mengambil data tim',
      );
    }
  }

  Future<void> createTeam(AdminTeamModel team) async {
    await _dio.post('/teams', data: team.toJson());
  }

  Future<void> updateTeam(AdminTeamModel team) async {
    await _dio.put('/teams/${team.id}', data: team.toJson());
  }

  Future<void> deleteTeam(String id) async {
    await _dio.delete('/teams/$id');
  }
}
