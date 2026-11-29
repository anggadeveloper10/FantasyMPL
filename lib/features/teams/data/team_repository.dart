import 'package:dio/dio.dart';
import 'package:mpl_indonesia/core/constants/api_constants.dart';
import 'package:mpl_indonesia/core/network/dio_client.dart';

import '../models/player_model.dart';
import '../models/team_model.dart';

class TeamRepository {
  TeamRepository({Dio? dio}) : _dio = dio ?? DioClient.instance;

  final Dio _dio;

  Future<List<TeamModel>> getTeams() async {
    final body = await _getBody(
      ApiConstants.teams,
      queryParameters: const {'limit': 50},
    );
    return _parseList(body, TeamModel.fromJson);
  }

  Future<TeamModel> getTeamById(String id) async {
    final body = await _getBody('${ApiConstants.teams}/$id');
    return TeamModel.fromJson(_parseObject(body['data']));
  }

  Future<List<PlayerModel>> getPlayers() async {
    final body = await _getBody(
      ApiConstants.players,
      queryParameters: const {'limit': 50},
    );
    return _parseList(body, PlayerModel.fromJson);
  }

  Future<PlayerModel> getPlayerById(String id) async {
    final body = await _getBody('${ApiConstants.players}/$id');
    return PlayerModel.fromJson(_parseObject(body['data']));
  }

  Future<Map<String, dynamic>> _getBody(
    String path, {
    Map<String, Object>? queryParameters,
  }) async {
    final response = await _dio.get(path, queryParameters: queryParameters);
    final body = _parseObject(response.data);
    if (body['success'] != true) {
      throw FormatException(
        body['message']?.toString() ?? 'Gagal mengambil data.',
      );
    }
    return body;
  }

  List<T> _parseList<T>(
    Map<String, dynamic> body,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final data = body['data'];
    if (data is! List) {
      throw const FormatException('Daftar data dari server tidak valid.');
    }
    return data
        .map((item) => fromJson(_parseObject(item)))
        .toList(growable: false);
  }

  Map<String, dynamic> _parseObject(dynamic value) {
    if (value is! Map) {
      throw const FormatException('Data dari server tidak valid.');
    }
    return value.map((key, item) => MapEntry(key.toString(), item));
  }
}
