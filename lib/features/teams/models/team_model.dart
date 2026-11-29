import 'player_model.dart';

class TeamModel {
  final String id;
  final String name;
  final String shortName;
  final String slug;
  final String? description;
  final String? logoUrl;
  final String? bannerUrl;
  final String country;
  final int? foundedYear;
  final int rosterCount;
  final List<PlayerModel> players;

  const TeamModel({
    required this.id,
    required this.name,
    required this.shortName,
    required this.slug,
    this.description,
    this.logoUrl,
    this.bannerUrl,
    this.country = 'Indonesia',
    this.foundedYear,
    this.rosterCount = 0,
    this.players = const [],
  });

  factory TeamModel.fromJson(Map<String, dynamic> json) {
    final count = json['_count'];
    final rosters = json['rosters'];
    return TeamModel(
      id: _string(json['id']),
      name: _string(json['name'], fallback: 'Unknown team'),
      shortName: _string(json['shortName']),
      slug: _string(json['slug']),
      description: _nullableString(json['description']),
      logoUrl: _nullableString(json['logoUrl']),
      bannerUrl: _nullableString(json['bannerUrl']),
      country: _string(json['country'], fallback: 'Indonesia'),
      foundedYear: _intOrNull(json['foundedYear']),
      rosterCount: count is Map
          ? _intOrNull(
                  count.map(
                    (key, value) => MapEntry(key.toString(), value),
                  )['rosters'],
                ) ??
                0
          : 0,
      players: rosters is List
          ? rosters
                .whereType<Map>()
                .where((roster) => roster['isActive'] != false)
                .map((roster) {
                  final rosterJson = roster.map(
                    (key, value) => MapEntry(key.toString(), value),
                  );
                  final player = rosterJson['player'];
                  if (player is! Map) return null;
                  return PlayerModel.fromJson(
                    player.map((key, value) => MapEntry(key.toString(), value)),
                  );
                })
                .whereType<PlayerModel>()
                .toList()
          : const [],
    );
  }

  static String _string(dynamic value, {String fallback = ''}) =>
      value is String && value.trim().isNotEmpty ? value.trim() : fallback;

  static String? _nullableString(dynamic value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  static int? _intOrNull(dynamic value) =>
      value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');
}
