import 'package:dio/dio.dart';
import 'package:mpl_indonesia/core/constants/api_constants.dart';
import 'package:mpl_indonesia/core/network/dio_client.dart';

import '../models/tournament_model.dart';

class TournamentRepository {
  TournamentRepository({Dio? dio}) : _dio = dio ?? DioClient.instance;

  final Dio _dio;

  Future<List<TournamentModel>> getTournaments() async {
    final response = await _dio.get(ApiConstants.tournaments);
    if (response.data is! Map) {
      throw const FormatException('Respons daftar turnamen tidak valid.');
    }

    final body = (response.data as Map).map(
      (key, value) => MapEntry(key.toString(), value),
    );
    if (body['success'] != true) {
      throw FormatException(
        body['message']?.toString() ?? 'Gagal memuat daftar turnamen.',
      );
    }

    final data = body['data'];
    if (data is! List) {
      throw const FormatException('Data turnamen dari server tidak valid.');
    }

    return data.map((item) {
      if (item is! Map) {
        throw const FormatException('Data turnamen dari server tidak valid.');
      }
      return TournamentModel.fromJson(
        item.map((key, value) => MapEntry(key.toString(), value)),
      );
    }).toList();
  }
}
