class StatisticEntry {
  final String id;
  final String name;
  final String? subtitle;
  final String? image;
  final String category;
  final double value;
  final String valueLabel;

  const StatisticEntry({
    required this.id,
    required this.name,
    required this.category,
    required this.value,
    required this.valueLabel,
    this.subtitle,
    this.image,
  });

  factory StatisticEntry.fromJson(Map<String, dynamic> json) {
    final rawValue =
        json['value'] ?? json['total'] ?? json['count'] ?? json['matches'] ?? 0;

    final parsedValue = rawValue is num
        ? rawValue.toDouble()
        : double.tryParse('$rawValue') ?? 0;

    return StatisticEntry(
      id: '${json['id'] ?? json['playerId'] ?? json['teamId'] ?? ''}',
      name: '${json['name'] ?? json['nickname'] ?? json['teamName'] ?? '-'}',
      subtitle:
          json['teamName']?.toString() ??
          json['role']?.toString() ??
          json['team']?.toString(),
      image:
          json['photo']?.toString() ??
          json['photoUrl']?.toString() ??
          json['logo']?.toString(),
      category: '${json['category'] ?? json['type'] ?? 'GENERAL'}',
      value: parsedValue,
      valueLabel:
          json['valueLabel']?.toString() ??
          json['formattedValue']?.toString() ??
          parsedValue.toStringAsFixed(
            parsedValue == parsedValue.roundToDouble() ? 0 : 2,
          ),
    );
  }
}

class StatisticsOverview {
  final int totalMatches;
  final int completedMatches;
  final int upcomingMatches;
  final int totalTeams;
  final int totalPlayers;
  final List<StatisticEntry> topPlayers;
  final List<StatisticEntry> topTeams;

  const StatisticsOverview({
    this.totalMatches = 0,
    this.completedMatches = 0,
    this.upcomingMatches = 0,
    this.totalTeams = 0,
    this.totalPlayers = 0,
    this.topPlayers = const [],
    this.topTeams = const [],
  });

  factory StatisticsOverview.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'])
        : json;

    List<StatisticEntry> parseEntries(dynamic value) {
      if (value is! List) return const [];

      return value
          .whereType<Map>()
          .map(
            (item) => StatisticEntry.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    }

    int readInt(dynamic value) {
      if (value is num) return value.toInt();
      return int.tryParse('$value') ?? 0;
    }

    return StatisticsOverview(
      totalMatches: readInt(data['totalMatches'] ?? data['matches']),
      completedMatches: readInt(data['completedMatches']),
      upcomingMatches: readInt(data['upcomingMatches']),
      totalTeams: readInt(data['totalTeams'] ?? data['teams']),
      totalPlayers: readInt(data['totalPlayers'] ?? data['players']),
      topPlayers: parseEntries(data['topPlayers']),
      topTeams: parseEntries(data['topTeams']),
    );
  }
}
