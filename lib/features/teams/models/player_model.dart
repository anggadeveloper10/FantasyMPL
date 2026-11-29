class PlayerModel {
  final String id;
  final String nickname;
  final String? realName;
  final String nationality;
  final String role;
  final String? photoUrl;
  final String? bio;
  final String? teamId;
  final String? teamName;
  final String? teamLogoUrl;
  final List<PlayerSeasonStat> seasonStats;

  const PlayerModel({
    required this.id,
    required this.nickname,
    required this.nationality,
    required this.role,
    this.realName,
    this.photoUrl,
    this.bio,
    this.teamId,
    this.teamName,
    this.teamLogoUrl,
    this.seasonStats = const [],
  });

  factory PlayerModel.fromJson(Map<String, dynamic> json) {
    final rosters = json['rosters'];
    Map<String, dynamic>? activeRoster;
    if (rosters is List) {
      for (final item in rosters.whereType<Map>()) {
        final roster = _asMap(item);
        if (roster['isActive'] != false) {
          activeRoster = roster;
          break;
        }
      }
    }

    final team = activeRoster?['team'];
    final teamJson = team is Map ? _asMap(team) : null;
    final stats = json['seasonStats'];

    return PlayerModel(
      id: _string(json['id']),
      nickname: _string(json['nickname'], fallback: 'Unknown player'),
      realName: _nullableString(json['realName']),
      nationality: _string(json['nationality'], fallback: 'Indonesia'),
      role: _string(json['role']),
      photoUrl: _nullableString(json['photoUrl']),
      bio: _nullableString(json['bio']),
      teamId: _nullableString(teamJson?['id']),
      teamName: _nullableString(teamJson?['name']),
      teamLogoUrl: _nullableString(teamJson?['logoUrl']),
      seasonStats: stats is List
          ? stats
                .whereType<Map>()
                .map((item) => PlayerSeasonStat.fromJson(_asMap(item)))
                .toList()
          : const [],
    );
  }

  static Map<String, dynamic> _asMap(Map value) =>
      value.map((key, item) => MapEntry(key.toString(), item));

  static String _string(dynamic value, {String fallback = ''}) =>
      value is String && value.trim().isNotEmpty ? value.trim() : fallback;

  static String? _nullableString(dynamic value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;
}

class PlayerSeasonStat {
  final String seasonName;
  final int? year;
  final int matchesPlayed;
  final int matchesWon;
  final int kills;
  final int deaths;
  final int assists;
  final int mvpCount;

  const PlayerSeasonStat({
    required this.seasonName,
    this.year,
    required this.matchesPlayed,
    required this.matchesWon,
    required this.kills,
    required this.deaths,
    required this.assists,
    required this.mvpCount,
  });

  factory PlayerSeasonStat.fromJson(Map<String, dynamic> json) {
    final season = json['season'];
    final seasonJson = season is Map
        ? season.map((key, value) => MapEntry(key.toString(), value))
        : const <String, dynamic>{};
    final year = seasonJson['year'];
    return PlayerSeasonStat(
      seasonName: seasonJson['name']?.toString() ?? 'Season',
      year: year is num ? year.toInt() : int.tryParse('$year'),
      matchesPlayed: _int(json['matchesPlayed']),
      matchesWon: _int(json['matchesWon']),
      kills: _int(json['kills']),
      deaths: _int(json['deaths']),
      assists: _int(json['assists']),
      mvpCount: _int(json['mvpCount']),
    );
  }

  static int _int(dynamic value) => value is num ? value.toInt() : 0;
}
