class AdminDashboardModel {
  final int totalTeams;
  final int totalPlayers;
  final int totalMatches;
  final int liveMatches;
  final int totalTournaments;
  final int totalArticles;
  final int totalUsers;

  const AdminDashboardModel({
    this.totalTeams = 0,
    this.totalPlayers = 0,
    this.totalMatches = 0,
    this.liveMatches = 0,
    this.totalTournaments = 0,
    this.totalArticles = 0,
    this.totalUsers = 0,
  });

  factory AdminDashboardModel.fromJson(Map<String, dynamic> json) {
    final source = _findStatistics(json);

    return AdminDashboardModel(
      totalTeams: _readInt(source, 'totalTeams'),
      totalPlayers: _readInt(source, 'totalPlayers'),
      totalMatches: _readInt(source, 'totalMatches'),
      liveMatches: _readInt(source, 'liveMatches'),
      totalTournaments: _readInt(source, 'totalTournaments'),
      totalArticles: _readInt(source, 'totalArticles'),
      totalUsers: _readInt(source, 'totalUsers'),
    );
  }

  static Map<String, dynamic> _findStatistics(Map<String, dynamic> json) {
    for (final key in ['statistics', 'stats', 'overview', 'summary']) {
      final value = json[key];

      if (value is Map) {
        return Map<String, dynamic>.from(value);
      }
    }

    return json;
  }

  static int _readInt(Map<String, dynamic> json, String key) {
    final value = json[key];

    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;

    return 0;
  }
}
