class MatchTeamModel {
  final String id;
  final String name;
  final String shortName;
  final String? logoUrl;

  const MatchTeamModel({
    required this.id,
    required this.name,
    required this.shortName,
    this.logoUrl,
  });

  factory MatchTeamModel.fromJson(dynamic value) {
    if (value is! Map) {
      return const MatchTeamModel(id: '', name: '', shortName: '');
    }
    final json = value.map((key, item) => MapEntry(key.toString(), item));
    return MatchTeamModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      shortName: json['shortName']?.toString() ?? '',
      logoUrl: json['logoUrl']?.toString(),
    );
  }
}

class MatchModel {
  final String id;
  final MatchTeamModel homeTeam;
  final MatchTeamModel awayTeam;
  final int homeScore;
  final int awayScore;
  final String status;
  final DateTime? scheduledAt;
  final int? week;
  final String? stage;
  final String? matchNumber;
  final int? bestOf;

  const MatchModel({
    required this.id,
    required this.homeTeam,
    required this.awayTeam,
    this.homeScore = 0,
    this.awayScore = 0,
    this.status = 'UPCOMING',
    this.scheduledAt,
    this.week,
    this.stage,
    this.matchNumber,
    this.bestOf,
  });

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    return MatchModel(
      id: json['id']?.toString() ?? '',
      homeTeam: MatchTeamModel.fromJson(json['homeTeam']),
      awayTeam: MatchTeamModel.fromJson(json['awayTeam']),
      homeScore: (json['homeScore'] as num?)?.toInt() ?? 0,
      awayScore: (json['awayScore'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? 'UPCOMING',
      scheduledAt: json['scheduledAt'] == null
          ? null
          : DateTime.tryParse(json['scheduledAt'].toString()),
      week: (json['week'] as num?)?.toInt(),
      stage: json['stage']?.toString(),
      matchNumber: json['matchNumber']?.toString(),
      bestOf: _parseBestOf(json['bestOf']),
    );
  }
}

int? _parseBestOf(dynamic value) {
  if (value is num) return value.toInt();
  final match = RegExp(r'\d+').firstMatch(value?.toString() ?? '');
  return match == null ? null : int.tryParse(match.group(0)!);
}
