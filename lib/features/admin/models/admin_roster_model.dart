class AdminRosterModel {
  final String id;
  final String teamId;
  final String playerId;
  final String seasonId;
  final String? jerseyName;
  final DateTime? joinedAt;
  final DateTime? leftAt;
  final bool isActive;
  final String teamName;
  final String? teamLogo;
  final String seasonName;
  final String? tournamentName;

  const AdminRosterModel({
    required this.id,
    required this.teamId,
    required this.playerId,
    required this.seasonId,
    this.jerseyName,
    this.joinedAt,
    this.leftAt,
    required this.isActive,
    required this.teamName,
    this.teamLogo,
    required this.seasonName,
    this.tournamentName,
  });

  factory AdminRosterModel.fromJson(Map<String, dynamic> json) {
    final team = _asMap(json['team']);
    final season = _asMap(json['season']);
    final tournament = _asMap(season['tournament']);

    return AdminRosterModel(
      id: json['id']?.toString() ?? '',
      teamId: json['teamId']?.toString() ?? '',
      playerId: json['playerId']?.toString() ?? '',
      seasonId: json['seasonId']?.toString() ?? '',
      jerseyName: json['jerseyName']?.toString(),
      joinedAt: DateTime.tryParse(json['joinedAt']?.toString() ?? ''),
      leftAt: DateTime.tryParse(json['leftAt']?.toString() ?? ''),
      isActive: json['isActive'] != false,
      teamName: team['name']?.toString() ?? 'Unknown Team',
      teamLogo: team['logo']?.toString(),
      seasonName: season['name']?.toString() ?? 'Unknown Season',
      tournamentName: tournament['name']?.toString(),
    );
  }

  static Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return {};
  }
}
