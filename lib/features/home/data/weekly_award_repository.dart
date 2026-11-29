import 'package:dio/dio.dart';
import 'package:mpl_indonesia/core/constants/api_constants.dart';
import 'package:mpl_indonesia/core/network/dio_client.dart';

import '../models/weekly_award_poll_model.dart';

class WeeklyAwardRepository {
  WeeklyAwardRepository({Dio? dio}) : _dio = dio ?? DioClient.instance;

  final Dio _dio;

  Future<WeeklyAwardPollModel> getPoll(String pollId) async {
    final response = await _dio.get(
      '${ApiConstants.weeklyAwards}/polls/$pollId',
    );
    final body = _asMap(response.data);
    if (body['success'] != true || body['data'] is! Map) {
      throw FormatException(
        body['message']?.toString() ?? 'Gagal memuat voting.',
      );
    }
    return WeeklyAwardPollModel.fromJson(_asMap(body['data']));
  }

  Future<void> castVote({
    required String pollId,
    required String playerOfWeekPlayerId,
    required Map<String, String> teamOfWeek,
  }) async {
    final response = await _dio.post(
      '${ApiConstants.weeklyAwards}/polls/$pollId/vote',
      data: {
        'playerOfWeekPlayerId': playerOfWeekPlayerId,
        'teamOfWeek': teamOfWeek,
      },
    );
    final body = _asMap(response.data);
    if (body['success'] != true) {
      throw FormatException(
        body['message']?.toString() ?? 'Gagal menyimpan suara.',
      );
    }
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is! Map) {
      throw const FormatException('Respons voting dari server tidak valid.');
    }
    return value.map((key, item) => MapEntry(key.toString(), item));
  }
}
