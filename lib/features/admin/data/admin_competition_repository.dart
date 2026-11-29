import 'package:dio/dio.dart';

import '../../../core/network/dio_client.dart';
import '../models/admin_competition_model.dart';

class AdminCompetitionRepository {
  final Dio _dio = DioClient.instance;

  Future<List<AdminTournamentModel>> getTournaments() async {
    try {
      final response = await _dio.get('/tournaments');
      final body = response.data;

      dynamic data = body;

      if (body is Map) {
        data = body['data'] ?? body['tournaments'] ?? body['items'];
      }

      if (data is Map) {
        data = data['tournaments'] ?? data['items'] ?? [];
      }

      if (data is! List) return [];

      return data
          .whereType<Map>()
          .map(
            (item) =>
                AdminTournamentModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal mengambil turnamen'));
    }
  }

  Future<List<AdminSeasonModel>> getSeasons(String tournamentId) async {
    try {
      final response = await _dio.get(
        '/seasons',
        queryParameters: {'tournamentId': tournamentId},
      );

      final body = response.data;
      dynamic data = body;

      if (body is Map) {
        data = body['data'] ?? body['seasons'] ?? body['items'];
      }

      if (data is Map) {
        data = data['seasons'] ?? data['items'] ?? [];
      }

      if (data is! List) return [];

      return data
          .whereType<Map>()
          .map(
            (item) =>
                AdminSeasonModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal mengambil season'));
    }
  }

  Future<void> createTournament(AdminTournamentModel tournament) async {
    try {
      await _dio.post('/tournaments', data: tournament.toJson());
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal membuat turnamen'));
    }
  }

  Future<void> updateTournament(AdminTournamentModel tournament) async {
    try {
      await _dio.put(
        '/tournaments/${tournament.id}',
        data: tournament.toJson(),
      );
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal memperbarui turnamen'));
    }
  }

  Future<void> createSeason(AdminSeasonModel season) async {
    try {
      await _dio.post('/seasons', data: season.toJson());
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal membuat season'));
    }
  }

  Future<void> updateSeason(AdminSeasonModel season) async {
    try {
      await _dio.put('/seasons/${season.id}', data: season.toJson());
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal memperbarui season'));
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
