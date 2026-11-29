class AdminPlayerStatistic {
  final String playerId;
  final String playerName;
  final String? teamName;
  final String? photoUrl;
  final String? role;
  final int matchesPlayed;
  final int matchesWon;
  final int kills;
  final int deaths;
  final int assists;
  final int mvpCount;
  final int gamesPlayed;
  final double kda;
  final double winRate;

  const AdminPlayerStatistic({
    required this.playerId,
    required this.playerName,
    this.teamName,
    this.photoUrl,
    this.role,
    required this.matchesPlayed,
    required this.matchesWon,
    required this.kills,
    required this.deaths,
    required this.assists,
    required this.mvpCount,
    required this.gamesPlayed,
    required this.kda,
    required this.winRate,
  });

  factory AdminPlayerStatistic.fromJson(Map<String, dynamic> json) {
    final player = _map(json['player']);
    final roster = _map(json['roster']);
    final team = _map(json['team'] ?? roster?['team']);

    final kills = _int(json['kills']);
    final deaths = _int(json['deaths']);
    final assists = _int(json['assists']);

    final matchesPlayed = _int(json['matchesPlayed']);
    final matchesWon = _int(json['matchesWon']);

    return AdminPlayerStatistic(
      playerId: (json['playerId'] ?? player?['id'] ?? '').toString(),
      playerName:
          (player?['nickname'] ??
                  player?['name'] ??
                  json['playerName'] ??
                  'Unknown Player')
              .toString(),
      teamName: (team?['name'] ?? json['teamName'])?.toString(),
      photoUrl: (player?['photoUrl'] ?? player?['photo'])?.toString(),
      role: (player?['role'] ?? json['role'])?.toString(),
      matchesPlayed: matchesPlayed,
      matchesWon: matchesWon,
      kills: kills,
      deaths: deaths,
      assists: assists,
      mvpCount: _int(json['mvpCount']),
      gamesPlayed: _int(json['gamesPlayed']),
      kda: _double(
        json['kda'],
        fallback: deaths == 0
            ? kills + assists.toDouble()
            : (kills + assists) / deaths,
      ),
      winRate: _double(
        json['winRate'],
        fallback: matchesPlayed == 0 ? 0 : matchesWon / matchesPlayed * 100,
      ),
    );
  }

  static Map<String, dynamic>? _map(dynamic value) {
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static int _int(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _double(dynamic value, {double fallback = 0}) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? fallback;
  }
}

class AdminTeamStatistic {
  final String teamId;
  final String teamName;
  final String? shortName;
  final String? logoUrl;
  final int played;
  final int won;
  final int lost;
  final double winRate;
  final int gameWins;
  final int gameLosses;
  final int gameDifference;
  final int points;

  const AdminTeamStatistic({
    required this.teamId,
    required this.teamName,
    this.shortName,
    this.logoUrl,
    required this.played,
    required this.won,
    required this.lost,
    required this.winRate,
    required this.gameWins,
    required this.gameLosses,
    required this.gameDifference,
    required this.points,
  });

  factory AdminTeamStatistic.fromJson(Map<String, dynamic> json) {
    final team = json['team'] is Map
        ? Map<String, dynamic>.from(json['team'])
        : <String, dynamic>{};

    final played = _int(json['played']);
    final won = _int(json['won']);

    return AdminTeamStatistic(
      teamId: (json['teamId'] ?? team['id'] ?? '').toString(),
      teamName: (team['name'] ?? json['teamName'] ?? 'Unknown Team').toString(),
      shortName: (team['shortName'] ?? team['tag'])?.toString(),
      logoUrl: (team['logoUrl'] ?? team['logo'])?.toString(),
      played: played,
      won: won,
      lost: _int(json['lost']),
      winRate: _double(
        json['winRate'],
        fallback: played == 0 ? 0 : won / played * 100,
      ),
      gameWins: _int(json['gameWins']),
      gameLosses: _int(json['gameLosses']),
      gameDifference: _int(json['gameDifference']),
      points: _int(json['points']),
    );
  }

  static int _int(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _double(dynamic value, {double fallback = 0}) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? fallback;
  }
}
