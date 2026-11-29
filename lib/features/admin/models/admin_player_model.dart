class AdminPlayerModel {
  final String id;
  final String nickname;
  final String? realName;
  final String slug;
  final String nationality;
  final String role;
  final String? birthDate;
  final String? photoUrl;
  final String? teamName;
  final String? teamLogoUrl;
  final String? bio;
  final bool isActive;

  const AdminPlayerModel({
    required this.id,
    required this.nickname,
    this.realName,
    required this.slug,
    required this.nationality,
    required this.role,
    this.birthDate,
    this.photoUrl,
    this.teamName,
    this.teamLogoUrl,
    this.bio,
    this.isActive = true,
  });

  factory AdminPlayerModel.fromJson(Map<String, dynamic> json) {
    final rosters = json['rosters'];
    final activeRoster = rosters is List
        ? rosters.whereType<Map>().firstOrNull
        : null;
    final team = activeRoster?['team'];
    return AdminPlayerModel(
      id: json['id']?.toString() ?? '',
      nickname: json['nickname']?.toString() ?? '',
      realName: json['realName']?.toString(),
      slug: json['slug']?.toString() ?? '',
      nationality: json['nationality']?.toString() ?? 'Indonesia',
      role: json['role']?.toString() ?? 'FLEX',
      birthDate: json['birthDate']?.toString(),
      photoUrl: json['photoUrl']?.toString(),
      teamName: team is Map ? team['name']?.toString() : null,
      teamLogoUrl: team is Map ? team['logoUrl']?.toString() : null,
      bio: json['bio']?.toString(),
      isActive: json['isActive'] != false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nickname': nickname,
      'realName': realName,
      'slug': slug,
      'nationality': nationality,
      'role': role,
      'birthDate': birthDate,
      'photoUrl': photoUrl,
      'bio': bio,
      'isActive': isActive,
    };
  }

  String get roleLabel {
    switch (role) {
      case 'GOLD_LANER':
        return 'Gold Laner';
      case 'EXP_LANER':
        return 'EXP Laner';
      case 'MID_LANER':
        return 'Mid Laner';
      case 'ROAMER':
        return 'Roamer';
      case 'JUNGLER':
        return 'Jungler';
      default:
        return 'Flex';
    }
  }
}
