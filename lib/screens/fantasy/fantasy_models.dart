class FantasySeasonOption {
  final String id;
  final String name;
  final int year;
  final String status;

  const FantasySeasonOption({
    required this.id,
    required this.name,
    required this.year,
    required this.status,
  });

  factory FantasySeasonOption.fromJson(Map<String, dynamic> json) {
    return FantasySeasonOption(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      year: int.tryParse(json['year']?.toString() ?? '') ?? 0,
      status: json['status']?.toString() ?? 'UPCOMING',
    );
  }
}

class FantasyWeekOption {
  final int week;
  final DateTime? firstMatchAt;
  final DateTime? deadline;

  const FantasyWeekOption({
    required this.week,
    this.firstMatchAt,
    this.deadline,
  });

  factory FantasyWeekOption.fromJson(Map<String, dynamic> json) {
    return FantasyWeekOption(
      week: int.tryParse(json['week']?.toString() ?? '') ?? 0,
      firstMatchAt: DateTime.tryParse(json['firstMatchAt']?.toString() ?? ''),
      deadline: DateTime.tryParse(json['deadline']?.toString() ?? ''),
    );
  }
}

class FantasyPlayer {
  final String id;
  final String nickname;
  final String role;
  final String teamId;
  final String teamName;
  final String teamShortName;
  final String? teamLogoUrl;
  final String? photoUrl;
  final double? price;

  const FantasyPlayer({
    required this.id,
    required this.nickname,
    required this.role,
    required this.teamId,
    required this.teamName,
    required this.teamShortName,
    this.teamLogoUrl,
    this.photoUrl,
    this.price,
  });

  factory FantasyPlayer.fromJson(Map<String, dynamic> json) {
    final team = json['team'] is Map
        ? Map<String, dynamic>.from(json['team'] as Map)
        : const <String, dynamic>{};
    final price = json['price'];

    return FantasyPlayer(
      id: json['id']?.toString() ?? '',
      nickname: json['nickname']?.toString() ?? '',
      role: json['role']?.toString() ?? 'FLEX',
      teamId: team['id']?.toString() ?? json['teamId']?.toString() ?? '',
      teamName: team['name']?.toString() ?? json['teamName']?.toString() ?? '',
      teamShortName:
          team['shortName']?.toString() ??
          json['teamShortName']?.toString() ??
          '',
      teamLogoUrl: team['logoUrl']?.toString(),
      photoUrl: json['photoUrl']?.toString(),
      price: price is num ? price.toDouble() : double.tryParse('$price'),
    );
  }
}

class FantasySavedPick {
  final String playerId;
  final String? slot;
  final bool isStarter;
  final double price;

  const FantasySavedPick({
    required this.playerId,
    required this.slot,
    required this.isStarter,
    required this.price,
  });

  factory FantasySavedPick.fromJson(Map<String, dynamic> json) {
    return FantasySavedPick(
      playerId: json['playerId']?.toString() ?? '',
      slot: json['slot']?.toString(),
      isStarter: json['isStarter'] == true,
      price: _doubleValue(json['price']),
    );
  }
}

class FantasyPlayerPoints {
  final String playerId;
  final double points;
  final int multiplier;
  final bool autoSubstitute;

  const FantasyPlayerPoints({
    required this.playerId,
    required this.points,
    required this.multiplier,
    required this.autoSubstitute,
  });

  factory FantasyPlayerPoints.fromJson(Map<String, dynamic> json) {
    return FantasyPlayerPoints(
      playerId: json['playerId']?.toString() ?? '',
      points: _doubleValue(json['points']),
      multiplier: int.tryParse(json['multiplier']?.toString() ?? '') ?? 1,
      autoSubstitute: json['autoSubstitute'] == true,
    );
  }
}

class FantasySquad {
  final List<FantasySavedPick> players;
  final String captainPlayerId;
  final String viceCaptainPlayerId;
  final String? chip;
  final int transferCount;
  final int freeTransfersUsed;
  final int freeTransfersCarry;
  final int transferPenalty;
  final double totalPoints;
  final bool pointsComplete;
  final List<FantasyPlayerPoints> playerPoints;

  const FantasySquad({
    required this.players,
    required this.captainPlayerId,
    required this.viceCaptainPlayerId,
    required this.chip,
    required this.transferCount,
    required this.freeTransfersUsed,
    required this.freeTransfersCarry,
    required this.transferPenalty,
    required this.totalPoints,
    required this.pointsComplete,
    required this.playerPoints,
  });

  factory FantasySquad.fromJson(Map<String, dynamic> json) {
    final rawPlayers = json['players'];
    final rawPoints = json['playerPoints'];

    return FantasySquad(
      players: rawPlayers is List
          ? rawPlayers
                .whereType<Map>()
                .map(
                  (item) => FantasySavedPick.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : const [],
      captainPlayerId: json['captainPlayerId']?.toString() ?? '',
      viceCaptainPlayerId: json['viceCaptainPlayerId']?.toString() ?? '',
      chip: json['chip']?.toString(),
      transferCount: int.tryParse(json['transferCount']?.toString() ?? '') ?? 0,
      freeTransfersUsed:
          int.tryParse(json['freeTransfersUsed']?.toString() ?? '') ?? 0,
      freeTransfersCarry:
          int.tryParse(json['freeTransfersCarry']?.toString() ?? '') ?? 0,
      transferPenalty:
          int.tryParse(json['transferPenalty']?.toString() ?? '') ?? 0,
      totalPoints: _doubleValue(json['totalPoints']),
      pointsComplete: json['pointsComplete'] == true,
      playerPoints: rawPoints is List
          ? rawPoints
                .whereType<Map>()
                .map(
                  (item) => FantasyPlayerPoints.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : const [],
    );
  }
}

class FantasySeasonData {
  final FantasySeasonOption season;
  final int week;
  final List<FantasyWeekOption> weeks;
  final DateTime? deadline;
  final bool isLocked;
  final String? lockReason;
  final double budget;
  final int maximumPlayersPerTeam;
  final List<FantasyPlayer> players;
  final int pricesConfigured;
  final FantasySquad? squad;
  final List<String> chipsUsed;

  const FantasySeasonData({
    required this.season,
    required this.week,
    required this.weeks,
    required this.deadline,
    required this.isLocked,
    required this.lockReason,
    required this.budget,
    required this.maximumPlayersPerTeam,
    required this.players,
    required this.pricesConfigured,
    required this.squad,
    required this.chipsUsed,
  });

  factory FantasySeasonData.fromJson(Map<String, dynamic> json) {
    final seasonJson = json['season'] is Map
        ? Map<String, dynamic>.from(json['season'] as Map)
        : <String, dynamic>{};
    final rawPlayers = json['players'];
    final rawWeeks = json['weeks'];
    final rawChips = json['chipsUsed'];
    final rawSquad = json['squad'];

    return FantasySeasonData(
      season: FantasySeasonOption.fromJson(seasonJson),
      week: int.tryParse(json['week']?.toString() ?? '') ?? 0,
      weeks: rawWeeks is List
          ? rawWeeks
                .whereType<Map>()
                .map(
                  (item) => FantasyWeekOption.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : const [],
      deadline: DateTime.tryParse(json['deadline']?.toString() ?? ''),
      isLocked: json['isLocked'] == true,
      lockReason: json['lockReason']?.toString(),
      budget: _doubleValue(json['budget']),
      maximumPlayersPerTeam:
          int.tryParse(json['maximumPlayersPerTeam']?.toString() ?? '') ?? 2,
      players: rawPlayers is List
          ? rawPlayers
                .whereType<Map>()
                .map(
                  (item) =>
                      FantasyPlayer.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
      pricesConfigured:
          int.tryParse(json['pricesConfigured']?.toString() ?? '') ?? 0,
      squad: rawSquad is Map
          ? FantasySquad.fromJson(Map<String, dynamic>.from(rawSquad))
          : null,
      chipsUsed: rawChips is List
          ? rawChips
                .whereType<Map>()
                .map((item) => item['chip']?.toString() ?? '')
                .where((chip) => chip.isNotEmpty)
                .toList()
          : const [],
    );
  }
}

class FantasyLeagueOption {
  final String id;
  final String seasonId;
  final String name;
  final String type;
  final int memberCount;
  final bool isMember;
  final String? teamName;
  final String? teamLogoUrl;
  final String? inviteCode;

  const FantasyLeagueOption({
    required this.id,
    required this.seasonId,
    required this.name,
    required this.type,
    required this.memberCount,
    required this.isMember,
    required this.teamName,
    required this.teamLogoUrl,
    required this.inviteCode,
  });

  factory FantasyLeagueOption.fromJson(Map<String, dynamic> json) =>
      FantasyLeagueOption(
        id: json['id']?.toString() ?? '',
        seasonId: json['seasonId']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        type: json['type']?.toString() ?? 'FRIENDS',
        memberCount: int.tryParse(json['memberCount']?.toString() ?? '') ?? 0,
        isMember: json['isMember'] == true,
        teamName: json['teamName']?.toString(),
        teamLogoUrl: json['teamLogoUrl']?.toString(),
        inviteCode: json['inviteCode']?.toString(),
      );
}

class FantasyLeagueMember {
  final int position;
  final String userName;
  final String teamName;
  final String? teamLogoUrl;
  final double totalPoints;
  final bool isCurrentUser;

  const FantasyLeagueMember({
    required this.position,
    required this.userName,
    required this.teamName,
    required this.teamLogoUrl,
    required this.totalPoints,
    required this.isCurrentUser,
  });

  factory FantasyLeagueMember.fromJson(Map<String, dynamic> json) =>
      FantasyLeagueMember(
        position: int.tryParse(json['position']?.toString() ?? '') ?? 0,
        userName: json['userName']?.toString() ?? '',
        teamName: json['teamName']?.toString() ?? '',
        teamLogoUrl: json['teamLogoUrl']?.toString(),
        totalPoints: _doubleValue(json['totalPoints']),
        isCurrentUser: json['isCurrentUser'] == true,
      );
}

class FantasyLeagueLeaderboard {
  final String id;
  final String seasonId;
  final String name;
  final String type;
  final String? inviteCode;
  final bool pointsComplete;
  final List<FantasyLeagueMember> members;

  const FantasyLeagueLeaderboard({
    required this.id,
    required this.seasonId,
    required this.name,
    required this.type,
    required this.inviteCode,
    required this.pointsComplete,
    required this.members,
  });

  factory FantasyLeagueLeaderboard.fromJson(Map<String, dynamic> json) {
    final league = json['league'] is Map
        ? Map<String, dynamic>.from(json['league'] as Map)
        : <String, dynamic>{};
    final members = json['members'];
    return FantasyLeagueLeaderboard(
      id: league['id']?.toString() ?? '',
      seasonId: league['seasonId']?.toString() ?? '',
      name: league['name']?.toString() ?? '',
      type: league['type']?.toString() ?? 'FRIENDS',
      inviteCode: league['inviteCode']?.toString(),
      pointsComplete: json['pointsComplete'] == true,
      members: members is List
          ? members
                .whereType<Map>()
                .map(
                  (item) => FantasyLeagueMember.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : const [],
    );
  }
}

double _doubleValue(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
