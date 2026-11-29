class AdminMatchModel {
  final String id;
  final String seasonId;
  final String homeTeamId;
  final String awayTeamId;
  final String? winnerTeamId;
  final int? matchNumber;
  final String? stage;
  final int? week;
  final int bestOf;
  final int homeScore;
  final int awayScore;
  final String status;
  final DateTime? scheduledAt;
  final List<AdminMatchGameModel> games;

  const AdminMatchModel({
    required this.id,
    required this.seasonId,
    required this.homeTeamId,
    required this.awayTeamId,
    this.winnerTeamId,
    this.matchNumber,
    this.stage,
    this.week,
    required this.bestOf,
    required this.homeScore,
    required this.awayScore,
    required this.status,
    this.scheduledAt,
    this.games = const [],
  });

  factory AdminMatchModel.fromJson(Map<String, dynamic> json) {
    final rawGames = json['games'];

    return AdminMatchModel(
      id: json['id']?.toString() ?? '',
      seasonId: json['seasonId']?.toString() ?? '',
      homeTeamId: json['homeTeamId']?.toString() ?? '',
      awayTeamId: json['awayTeamId']?.toString() ?? '',
      winnerTeamId: json['winnerTeamId']?.toString(),
      matchNumber: _toInt(json['matchNumber']),
      stage: json['stage']?.toString(),
      week: _toInt(json['week']),
      bestOf: _toInt(json['bestOf']) ?? 3,
      homeScore: _toInt(json['homeScore']) ?? 0,
      awayScore: _toInt(json['awayScore']) ?? 0,
      status: json['status']?.toString() ?? 'UPCOMING',
      scheduledAt: DateTime.tryParse(json['scheduledAt']?.toString() ?? ''),
      games: rawGames is List
          ? rawGames
                .whereType<Map>()
                .map(
                  (item) => AdminMatchGameModel.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : const [],
    );
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  Map<String, dynamic> toCreateJson() => {
    'seasonId': seasonId,
    'homeTeamId': homeTeamId,
    'awayTeamId': awayTeamId,
    if (matchNumber != null) 'matchNumber': matchNumber,
    if (stage != null && stage!.isNotEmpty) 'stage': stage,
    if (week != null) 'week': week,
    'bestOf': bestOf,
    if (scheduledAt != null) 'scheduledAt': scheduledAt!.toIso8601String(),
  };
}

class AdminMatchGameModel {
  final String id;
  final String matchId;
  final int gameNumber;
  final String? winnerTeamId;
  final int? duration;
  final DateTime? startedAt;
  final DateTime? endedAt;

  const AdminMatchGameModel({
    required this.id,
    required this.matchId,
    required this.gameNumber,
    this.winnerTeamId,
    this.duration,
    this.startedAt,
    this.endedAt,
  });

  factory AdminMatchGameModel.fromJson(Map<String, dynamic> json) {
    return AdminMatchGameModel(
      id: json['id']?.toString() ?? '',
      matchId: json['matchId']?.toString() ?? '',
      gameNumber: int.tryParse(json['gameNumber']?.toString() ?? '') ?? 1,
      winnerTeamId: json['winnerTeamId']?.toString(),
      duration: int.tryParse(json['duration']?.toString() ?? ''),
      startedAt: DateTime.tryParse(json['startedAt']?.toString() ?? ''),
      endedAt: DateTime.tryParse(json['endedAt']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toCreateJson() => {
    'gameNumber': gameNumber,
    if (winnerTeamId != null) 'winnerTeamId': winnerTeamId,
    if (duration != null) 'duration': duration,
    if (startedAt != null) 'startedAt': startedAt!.toIso8601String(),
    if (endedAt != null) 'endedAt': endedAt!.toIso8601String(),
  };
}
