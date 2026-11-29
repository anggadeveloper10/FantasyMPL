import 'package:dio/dio.dart';

import '../../../core/network/dio_client.dart';
import '../models/admin_statistics_model.dart';

class AdminStatisticsRepository {
  final Dio _dio = DioClient.instance;

  Future<List<AdminPlayerStatistic>> getPlayerStatistics({
    required String seasonId,
  }) async {
    try {
      final response = await _dio.get(
        '/statistics/players',
        queryParameters: {'seasonId': seasonId},
      );

      final rows = _extractList(response.data);

      return rows.map(AdminPlayerStatistic.fromJson).toList();
    } on DioException catch (e) {
      throw _message(e, 'Gagal mengambil statistik pemain');
    }
  }

  Future<List<AdminTeamStatistic>> getTeamStatistics({
    required String seasonId,
  }) async {
    try {
      final response = await _dio.get(
        '/team-statistics',
        queryParameters: {'seasonId': seasonId},
      );

      final rows = _extractList(response.data);

      return rows.map(AdminTeamStatistic.fromJson).toList()..sort((a, b) {
        final points = b.points.compareTo(a.points);
        if (points != 0) return points;
        return b.gameDifference.compareTo(a.gameDifference);
      });
    } on DioException catch (e) {
      throw _message(e, 'Gagal mengambil statistik tim');
    }
  }

  Future<void> saveMatchPlayerStatistic({
    required String matchId,
    required String playerId,
    required int kills,
    required int deaths,
    required int assists,
    required bool isMvp,
  }) async {
    try {
      await _dio.post(
        '/statistics/matches/$matchId/players',
        data: {
          'playerId': playerId,
          'kills': kills,
          'deaths': deaths,
          'assists': assists,
          'isMvp': isMvp,
        },
      );
    } on DioException catch (e) {
      throw _message(e, 'Gagal menyimpan statistik pemain');
    }
  }

  List<Map<String, dynamic>> _extractList(dynamic response) {
    dynamic data = response;

    if (data is Map) {
      data = data['data'] ?? data['statistics'] ?? data['items'];
    }

    if (data is Map) {
      data = data['statistics'] ?? data['items'] ?? data['results'];
    }

    if (data is! List) return [];

    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Exception _message(DioException error, String fallback) {
    final body = error.response?.data;

    if (body is Map && body['message'] != null) {
      return Exception(body['message'].toString());
    }

    return Exception(error.message ?? fallback);
  }
}
