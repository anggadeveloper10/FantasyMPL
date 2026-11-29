class WeeklyAwardCandidateModel {
  const WeeklyAwardCandidateModel({
    required this.playerId,
    required this.role,
    required this.nickname,
    required this.teamName,
    required this.teamShortName,
    this.photoUrl,
    this.teamLogoUrl,
    this.gamesPlayed = 0,
    this.kills = 0,
    this.deaths = 0,
    this.assists = 0,
    this.mvpCount = 0,
    this.votes,
    this.playerOfWeekVotes,
  });

  final String playerId;
  final String role;
  final String nickname;
  final String teamName;
  final String teamShortName;
  final String? photoUrl;
  final String? teamLogoUrl;
  final int gamesPlayed;
  final int kills;
  final int deaths;
  final int assists;
  final int mvpCount;
  final int? votes;
  final int? playerOfWeekVotes;

  factory WeeklyAwardCandidateModel.fromJson(Map<String, dynamic> json) {
    final player = _map(json['player']);
    final team = _map(json['team']);
    final stats = _map(json['stats']);
    return WeeklyAwardCandidateModel(
      playerId: json['playerId']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      nickname: player['nickname']?.toString() ?? '',
      teamName: team['name']?.toString() ?? '',
      teamShortName: team['shortName']?.toString() ?? '',
      photoUrl: player['photoUrl']?.toString(),
      teamLogoUrl: team['logoUrl']?.toString(),
      gamesPlayed: _int(stats['gamesPlayed']),
      kills: _int(stats['kills']),
      deaths: _int(stats['deaths']),
      assists: _int(stats['assists']),
      mvpCount: _int(stats['mvpCount']),
      votes: _nullableInt(json['votes']),
      playerOfWeekVotes: _nullableInt(json['playerOfWeekVotes']),
    );
  }
}

class WeeklyAwardPollModel {
  const WeeklyAwardPollModel({
    required this.id,
    required this.seasonName,
    required this.week,
    required this.closesAt,
    required this.isOpen,
    required this.totalVotes,
    required this.candidates,
    this.resultArticleSlug,
  });

  final String id;
  final String seasonName;
  final int week;
  final DateTime? closesAt;
  final bool isOpen;
  final int totalVotes;
  final String? resultArticleSlug;
  final List<WeeklyAwardCandidateModel> candidates;

  factory WeeklyAwardPollModel.fromJson(Map<String, dynamic> json) {
    final candidates = json['candidates'];
    return WeeklyAwardPollModel(
      id: json['id']?.toString() ?? '',
      seasonName: json['seasonName']?.toString() ?? '',
      week: _int(json['week']),
      closesAt: DateTime.tryParse(json['closesAt']?.toString() ?? ''),
      isOpen: json['isOpen'] == true,
      totalVotes: _int(json['totalVotes']),
      resultArticleSlug: json['resultArticleSlug']?.toString(),
      candidates: candidates is List
          ? candidates
                .whereType<Map>()
                .map(
                  (item) => WeeklyAwardCandidateModel.fromJson(
                    item.map(
                      (key, value) => MapEntry(key.toString(), value),
                    ),
                  ),
                )
                .toList(growable: false)
          : const [],
    );
  }
}

Map<String, dynamic> _map(dynamic value) {
  if (value is! Map) return const {};
  return value.map((key, item) => MapEntry(key.toString(), item));
}

int _int(dynamic value) => int.tryParse(value?.toString() ?? '') ?? 0;

int? _nullableInt(dynamic value) =>
    value == null ? null : int.tryParse(value.toString());
