import 'package:dio/dio.dart';

import '../../core/network/dio_client.dart';
import 'fantasy_models.dart';

class FantasyRepository {
  final Dio _dio = DioClient.instance;

  Future<List<FantasySeasonOption>> getSeasons() async {
    try {
      final response = await _dio.get('/fantasy/seasons');
      final data = response.data is Map ? response.data['data'] : null;
      if (data is! List) {
        throw Exception('Format daftar season Fantasy tidak valid');
      }

      return data
          .whereType<Map>()
          .map(
            (item) =>
                FantasySeasonOption.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } on DioException catch (error) {
      throw Exception(_message(error, 'Gagal mengambil season Fantasy'));
    }
  }

  Future<FantasySeasonData> getSeason({
    required String seasonId,
    int? week,
  }) async {
    try {
      final response = await _dio.get(
        '/fantasy/seasons/$seasonId',
        queryParameters: week == null ? null : {'week': week},
      );
      final body = response.data;
      final data = body is Map ? body['data'] : null;
      if (data is! Map) {
        throw Exception('Format data Fantasy tidak valid');
      }

      return FantasySeasonData.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (error) {
      throw Exception(_message(error, 'Gagal mengambil skuad Fantasy'));
    }
  }

  Future<void> saveSquad({
    required String seasonId,
    required int week,
    required List<Map<String, dynamic>> players,
    required String captainPlayerId,
    required String viceCaptainPlayerId,
    String? chip,
  }) async {
    try {
      await _dio.put(
        '/fantasy/seasons/$seasonId/weeks/$week',
        data: {
          'players': players,
          'captainPlayerId': captainPlayerId,
          'viceCaptainPlayerId': viceCaptainPlayerId,
          'chip': chip,
        },
      );
    } on DioException catch (error) {
      throw Exception(_message(error, 'Gagal menyimpan skuad Fantasy'));
    }
  }

  Future<List<FantasyLeagueOption>> getLeagues(String seasonId) async {
    try {
      final response = await _dio.get('/fantasy/seasons/$seasonId/leagues');
      final data = response.data is Map ? response.data['data'] : null;
      if (data is! List) {
        throw Exception('Format daftar liga Fantasy tidak valid');
      }
      return data
          .whereType<Map>()
          .map(
            (item) =>
                FantasyLeagueOption.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } on DioException catch (error) {
      throw Exception(_message(error, 'Gagal mengambil daftar liga Fantasy'));
    }
  }

  Future<FantasyLeagueOption> createFriendsLeague({
    required String seasonId,
    required String name,
  }) async {
    try {
      final response = await _dio.post(
        '/fantasy/seasons/$seasonId/leagues',
        data: {'name': name},
      );
      final data = response.data is Map ? response.data['data'] : null;
      if (data is! Map) {
        throw Exception('Format liga Fantasy tidak valid');
      }
      return FantasyLeagueOption.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (error) {
      throw Exception(_message(error, 'Gagal membuat liga Fantasy'));
    }
  }

  Future<String> joinLeague({String? leagueId, String? inviteCode}) async {
    try {
      final dataToSend = <String, dynamic>{};
      if (leagueId != null) dataToSend['leagueId'] = leagueId;
      if (inviteCode != null) dataToSend['inviteCode'] = inviteCode;
      final response = await _dio.post(
        '/fantasy/leagues/join',
        data: dataToSend,
      );
      final data = response.data is Map ? response.data['data'] : null;
      final seasonId = data is Map ? data['seasonId']?.toString() : null;
      if (seasonId == null || seasonId.isEmpty) {
        throw Exception('Server tidak mengembalikan season liga');
      }
      return seasonId;
    } on DioException catch (error) {
      throw Exception(_message(error, 'Gagal bergabung dengan liga Fantasy'));
    }
  }

  Future<FantasyLeagueLeaderboard> getLeagueLeaderboard(String leagueId) async {
    try {
      final response = await _dio.get('/fantasy/leagues/$leagueId/leaderboard');
      final data = response.data is Map ? response.data['data'] : null;
      if (data is! Map) {
        throw Exception('Format klasemen liga Fantasy tidak valid');
      }
      return FantasyLeagueLeaderboard.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (error) {
      throw Exception(_message(error, 'Gagal mengambil klasemen liga'));
    }
  }

  Future<void> updateLeagueTeam({
    required String leagueId,
    required String teamName,
    required String? teamLogoUrl,
  }) async {
    try {
      await _dio.patch(
        '/fantasy/leagues/$leagueId/team',
        data: {'teamName': teamName, 'teamLogoUrl': teamLogoUrl},
      );
    } on DioException catch (error) {
      throw Exception(_message(error, 'Gagal memperbarui tim Fantasy'));
    }
  }

  Future<String> uploadLeagueLogo(String filePath) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
      });
      final response = await _dio.post('/fantasy/leagues/logo', data: formData);
      final data = response.data is Map ? response.data['data'] : null;
      final url = data is Map ? data['url']?.toString() : null;
      if (url == null || url.isEmpty) {
        throw Exception('Server tidak mengembalikan URL logo');
      }
      return url;
    } on DioException catch (error) {
      throw Exception(_message(error, 'Gagal mengunggah logo tim'));
    }
  }

  String absoluteImageUrl(String url) {
    final parsed = Uri.parse(url);
    if (parsed.hasScheme) return url;
    final base = Uri.parse(_dio.options.baseUrl);
    return base.replace(path: parsed.path).toString();
  }

  String _message(DioException error, String fallback) {
    final body = error.response?.data;
    if (body is Map && body['message'] != null) {
      return body['message'].toString();
    }
    return error.message ?? fallback;
  }
}
