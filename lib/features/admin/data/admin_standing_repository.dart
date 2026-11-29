import 'package:dio/dio.dart';

import '../../../core/network/dio_client.dart';
import '../../home/models/standing_model.dart';

class AdminStandingRepository {
  final Dio _dio = DioClient.instance;

  Future<List<StandingModel>> getStandings(String seasonId) async {
    try {
      final response = await _dio.get(
        '/standings',
        queryParameters: {'seasonId': seasonId},
      );
      return _parseStandings(response.data);
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal mengambil klasemen'));
    }
  }

  Future<List<StandingModel>> recalculateStandings(String seasonId) async {
    try {
      final response = await _dio.post('/standings/$seasonId/recalculate');
      return _parseStandings(response.data);
    } on DioException catch (e) {
      throw Exception(_message(e, 'Gagal menghitung ulang klasemen'));
    }
  }

  List<StandingModel> _parseStandings(dynamic body) {
    dynamic data = body;

    if (body is Map) {
      if (body['success'] == false) {
        throw FormatException(
          body['message']?.toString() ?? 'Gagal memuat klasemen',
        );
      }
      data = body['data'] ?? body['standings'] ?? body['items'];
    }

    if (data is Map) {
      data = data['standings'] ?? data['items'] ?? data['results'];
    }

    if (data is! List) {
      throw const FormatException('Format data klasemen tidak valid');
    }

    return data
        .whereType<Map>()
        .map((item) => StandingModel.fromJson(Map<String, dynamic>.from(item)))
        .toList()
      ..sort((a, b) => a.position.compareTo(b.position));
  }

  String _message(DioException error, String fallback) {
    final body = error.response?.data;
    if (body is Map && body['message'] != null) {
      return body['message'].toString();
    }
    return error.message ?? fallback;
  }
}
