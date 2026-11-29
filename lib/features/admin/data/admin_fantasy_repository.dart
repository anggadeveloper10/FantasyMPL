import 'package:dio/dio.dart';

import '../../../core/network/dio_client.dart';

class AdminFantasyPlayerPrice {
  final String playerId;
  final String nickname;
  final String role;
  final String teamId;
  final String teamName;
  final double? price;

  const AdminFantasyPlayerPrice({
    required this.playerId,
    required this.nickname,
    required this.role,
    required this.teamId,
    required this.teamName,
    required this.price,
  });

  factory AdminFantasyPlayerPrice.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price'];
    return AdminFantasyPlayerPrice(
      playerId: json['playerId']?.toString() ?? '',
      nickname: json['nickname']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      teamId: json['teamId']?.toString() ?? '',
      teamName: json['teamName']?.toString() ?? '',
      price: rawPrice is num
          ? rawPrice.toDouble()
          : double.tryParse('$rawPrice'),
    );
  }
}

class AdminFantasyPrices {
  final String seasonName;
  final bool fantasyOpenForTesting;
  final List<AdminFantasyPlayerPrice> players;

  const AdminFantasyPrices({
    required this.seasonName,
    required this.fantasyOpenForTesting,
    required this.players,
  });
}

class AdminFantasyGamePlayerStat {
  final String playerId;
  final String nickname;
  final String role;
  final String teamId;
  final String teamName;
  final int kills;
  final int deaths;
  final int assists;
  final bool played;
  final bool isMvp;

  const AdminFantasyGamePlayerStat({
    required this.playerId,
    required this.nickname,
    required this.role,
    required this.teamId,
    required this.teamName,
    required this.kills,
    required this.deaths,
    required this.assists,
    required this.played,
    required this.isMvp,
  });

  factory AdminFantasyGamePlayerStat.fromJson(Map<String, dynamic> json) {
    return AdminFantasyGamePlayerStat(
      playerId: json['playerId']?.toString() ?? '',
      nickname: json['nickname']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      teamId: json['teamId']?.toString() ?? '',
      teamName: json['teamName']?.toString() ?? '',
      kills: int.tryParse(json['kills']?.toString() ?? '') ?? 0,
      deaths: int.tryParse(json['deaths']?.toString() ?? '') ?? 0,
      assists: int.tryParse(json['assists']?.toString() ?? '') ?? 0,
      played: json['played'] == true,
      isMvp: json['isMvp'] == true,
    );
  }
}

class AdminFantasyGameData {
  final String id;
  final int gameNumber;
  final String? winnerTeamId;
  final bool statsComplete;
  final List<AdminFantasyGamePlayerStat> players;

  const AdminFantasyGameData({
    required this.id,
    required this.gameNumber,
    required this.winnerTeamId,
    required this.statsComplete,
    required this.players,
  });
}

class AdminFantasyRepository {
  final Dio _dio = DioClient.instance;

  Future<AdminFantasyPrices> getPrices(String seasonId) async {
    try {
      final response = await _dio.get(
        '/fantasy/admin/seasons/$seasonId/prices',
      );
      final data = _data(response.data);
      if (data is! Map) {
        throw Exception('Format harga Fantasy tidak valid');
      }

      final season = data['season'] is Map
          ? Map<String, dynamic>.from(data['season'] as Map)
          : <String, dynamic>{};
      final players = data['players'];
      return AdminFantasyPrices(
        seasonName: season['name']?.toString() ?? '',
        fantasyOpenForTesting: season['fantasyOpenForTesting'] == true,
        players: players is List
            ? players
                  .whereType<Map>()
                  .map(
                    (item) => AdminFantasyPlayerPrice.fromJson(
                      Map<String, dynamic>.from(item),
                    ),
                  )
                  .toList()
            : const [],
      );
    } on DioException catch (error) {
      throw Exception(_message(error, 'Gagal mengambil harga Fantasy'));
    }
  }

  Future<void> savePrices(
    String seasonId,
    List<Map<String, dynamic>> prices,
  ) async {
    try {
      await _dio.put(
        '/fantasy/admin/seasons/$seasonId/prices',
        data: {'prices': prices},
      );
    } on DioException catch (error) {
      throw Exception(_message(error, 'Gagal menyimpan harga Fantasy'));
    }
  }

  Future<void> setTestingAccess(String seasonId, bool open) async {
    try {
      await _dio.put(
        '/fantasy/admin/seasons/$seasonId/testing',
        data: {'open': open},
      );
    } on DioException catch (error) {
      throw Exception(_message(error, 'Gagal mengubah akses testing Fantasy'));
    }
  }

  Future<AdminFantasyGameData> getGameStats(String gameId) async {
    try {
      final response = await _dio.get('/fantasy/admin/games/$gameId/stats');
      final data = _data(response.data);
      if (data is! Map || data['game'] is! Map) {
        throw Exception('Format statistik per-game Fantasy tidak valid');
      }

      final game = Map<String, dynamic>.from(data['game'] as Map);
      final players = data['players'];
      return AdminFantasyGameData(
        id: game['id']?.toString() ?? gameId,
        gameNumber: int.tryParse(game['gameNumber']?.toString() ?? '') ?? 1,
        winnerTeamId: game['winnerTeamId']?.toString(),
        statsComplete: game['fantasyStatsComplete'] == true,
        players: players is List
            ? players
                  .whereType<Map>()
                  .map(
                    (item) => AdminFantasyGamePlayerStat.fromJson(
                      Map<String, dynamic>.from(item),
                    ),
                  )
                  .toList()
            : const [],
      );
    } on DioException catch (error) {
      throw Exception(_message(error, 'Gagal mengambil statistik per-game'));
    }
  }

  Future<void> saveGameStats({
    required String gameId,
    required List<Map<String, dynamic>> stats,
    required bool complete,
  }) async {
    try {
      await _dio.put(
        '/fantasy/admin/games/$gameId/stats',
        data: {'stats': stats, 'complete': complete},
      );
    } on DioException catch (error) {
      throw Exception(_message(error, 'Gagal menyimpan statistik per-game'));
    }
  }

  dynamic _data(dynamic response) => response is Map ? response['data'] : null;

  String _message(DioException error, String fallback) {
    final body = error.response?.data;
    if (body is Map && body['message'] != null) {
      return body['message'].toString();
    }
    return error.message ?? fallback;
  }
}
