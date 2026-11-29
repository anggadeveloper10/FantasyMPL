class PlayerModel {
  final String id;
  final String nickname;
  final String? realName;
  final String role;
  final String? photoUrl;
  final String? teamName;
  final String? teamLogoUrl;

  const PlayerModel({
    required this.id,
    required this.nickname,
    required this.role,
    this.realName,
    this.photoUrl,
    this.teamName,
    this.teamLogoUrl,
  });

  factory PlayerModel.fromJson(Map<String, dynamic> json) {
    final rosters = json['rosters'];
    final activeRoster = rosters is List
        ? rosters.whereType<Map>().firstOrNull
        : null;
    final team = activeRoster?['team'];

    return PlayerModel(
      id: json['id']?.toString() ?? '',
      nickname: json['nickname']?.toString() ?? '',
      realName: json['realName']?.toString(),
      role: json['role']?.toString() ?? '',
      photoUrl: json['photoUrl']?.toString(),
      teamName: team is Map ? team['name']?.toString() : null,
      teamLogoUrl: team is Map ? team['logoUrl']?.toString() : null,
    );
  }
}
