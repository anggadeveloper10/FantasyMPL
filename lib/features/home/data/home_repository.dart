import 'package:dio/dio.dart';
import 'package:mpl_indonesia/core/constants/api_constants.dart';
import 'package:mpl_indonesia/core/network/dio_client.dart';

import '../models/article_model.dart';
import '../models/match_model.dart';
import '../models/player_model.dart';
import '../models/standing_model.dart';
import '../models/team_summary_model.dart';

class HomeRepository {
  HomeRepository({Dio? dio}) : _dio = dio ?? DioClient.instance;

  final Dio _dio;

  Map<String, dynamic> _body(dynamic value) {
    if (value is! Map) {
      throw const FormatException('Respons server tidak valid');
    }
    return value.map((key, item) => MapEntry(key.toString(), item));
  }

  List<Map<String, dynamic>> _dataList(dynamic value) {
    if (value is! List) return const [];
    return value.whereType<Map>().map((item) {
      return item.map((key, value) => MapEntry(key.toString(), value));
    }).toList();
  }

  Future<List<ArticleModel>> getFeaturedArticles({int limit = 5}) async {
    final response = await _dio.get(
      ApiConstants.articles,
      queryParameters: {'featured': 'true', 'limit': limit},
    );
    final body = _body(response.data);
    if (body['success'] != true) return [];
    return _dataList(body['data']).map(ArticleModel.fromJson).toList();
  }

  Future<List<ArticleModel>> getArticles({int limit = 10}) async {
    final response = await _dio.get(
      ApiConstants.articles,
      queryParameters: {'limit': limit},
    );
    final body = _body(response.data);
    if (body['success'] != true) return [];
    return _dataList(body['data']).map(ArticleModel.fromJson).toList();
  }

  Future<ArticleModel> getArticleBySlug(String slug) async {
    final response = await _dio.get('${ApiConstants.articles}/$slug');
    final body = _body(response.data);
    if (body['success'] != true || body['data'] is! Map) {
      throw FormatException(
        body['message']?.toString() ?? 'Gagal memuat detail artikel.',
      );
    }

    return ArticleModel.fromJson(_body(body['data']));
  }

  Future<List<MatchModel>> getFeaturedMatches({int limit = 5}) async {
    final response = await _dio.get(
      ApiConstants.matches,
      queryParameters: {'limit': limit},
    );
    final body = _body(response.data);
    if (body['success'] != true) return [];
    return _dataList(body['data']).map(MatchModel.fromJson).toList();
  }

  Future<List<MatchModel>> getMatches({int limit = 100}) async {
    final response = await _dio.get(
      ApiConstants.matches,
      queryParameters: {'limit': limit},
    );
    final body = _body(response.data);
    if (body['success'] != true) return [];
    return _dataList(body['data']).map(MatchModel.fromJson).toList();
  }

  Future<List<TeamSummaryModel>> getFeaturedTeams({int limit = 5}) async {
    final response = await _dio.get(
      ApiConstants.teams,
      queryParameters: {'limit': limit},
    );
    final body = _body(response.data);
    if (body['success'] != true) return [];
    return _dataList(body['data']).map(TeamSummaryModel.fromJson).toList();
  }

  Future<List<TeamSummaryModel>> getTeams({int limit = 50}) async {
    final response = await _dio.get(
      ApiConstants.teams,
      queryParameters: {'limit': limit},
    );
    final body = _body(response.data);
    if (body['success'] != true) return [];
    return _dataList(body['data']).map(TeamSummaryModel.fromJson).toList();
  }

  Future<List<PlayerModel>> getPlayers({int limit = 50}) async {
    final response = await _dio.get(
      ApiConstants.players,
      queryParameters: {'limit': limit},
    );
    final body = _body(response.data);
    if (body['success'] != true) return [];
    return _dataList(body['data']).map(PlayerModel.fromJson).toList();
  }

  Future<List<StandingModel>> getStandings() async {
    final seasonsResponse = await _dio.get(
      ApiConstants.seasons,
      queryParameters: {'status': 'ONGOING'},
    );
    final seasonsBody = _body(seasonsResponse.data);
    if (seasonsBody['success'] != true) return [];

    final seasons = _dataList(seasonsBody['data']);
    if (seasons.isEmpty) {
      final allSeasonsResponse = await _dio.get(ApiConstants.seasons);
      final allSeasonsBody = _body(allSeasonsResponse.data);
      if (allSeasonsBody['success'] == true) {
        seasons.addAll(_dataList(allSeasonsBody['data']));
      }
    }
    if (seasons.isEmpty) return [];

    final currentSeason = seasons.firstWhere(
      (season) => season['isCurrent'] == true,
      orElse: () => seasons.first,
    );
    final seasonId = currentSeason['id']?.toString();
    if (seasonId == null || seasonId.isEmpty) return [];

    final standingsResponse = await _dio.get(
      ApiConstants.standings,
      queryParameters: {'seasonId': seasonId},
    );
    final standingsBody = _body(standingsResponse.data);
    if (standingsBody['success'] != true) return [];
    return _dataList(
      standingsBody['data'],
    ).map(StandingModel.fromJson).toList();
  }
}
