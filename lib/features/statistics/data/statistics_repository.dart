import 'package:dio/dio.dart';

import '../../../core/network/dio_client.dart';
import '../models/statistic_model.dart';

class StatisticsRepository {
  final Dio _dio = DioClient.instance;

  Future<StatisticsOverview> getOverview() async {
    final response = await _dio.get('/statistics');

    if (response.data is! Map) {
      throw Exception('Invalid statistics response');
    }

    return StatisticsOverview.fromJson(
      Map<String, dynamic>.from(response.data),
    );
  }

  Future<List<StatisticEntry>> getPlayerStatistics() async {
    final response = await _dio.get('/statistics/players');

    return _parseEntries(response.data);
  }

  Future<List<StatisticEntry>> getTeamStatistics() async {
    final response = await _dio.get('/statistics/teams');

    return _parseEntries(response.data);
  }

  List<StatisticEntry> _parseEntries(dynamic body) {
    dynamic data = body;

    if (body is Map) {
      data = body['data'] ?? body['players'] ?? body['teams'] ?? [];
    }

    if (data is Map) {
      data = data['items'] ?? data['results'] ?? [];
    }

    if (data is! List) return const [];

    return data
        .whereType<Map>()
        .map((item) => StatisticEntry.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}
