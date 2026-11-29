class TournamentModel {
  final String id;
  final String name;
  final String slug;
  final String type;
  final String? description;
  final String? logoUrl;
  final String country;
  final List<TournamentSeason> seasons;
  final int? seasonCount;

  const TournamentModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.type,
    this.description,
    this.logoUrl,
    required this.country,
    this.seasons = const [],
    this.seasonCount,
  });

  factory TournamentModel.fromJson(Map<String, dynamic> json) {
    final seasonsJson = json['seasons'];
    final countJson = json['_count'];
    return TournamentModel(
      id: _stringValue(json['id']),
      name: _stringValue(json['name']),
      slug: _stringValue(json['slug']),
      type: _stringValue(json['type'], fallback: 'OTHER'),
      description: _nullableString(json['description']),
      logoUrl: _nullableString(json['logoUrl']),
      country: _stringValue(json['country'], fallback: 'Indonesia'),
      seasons: seasonsJson is List
          ? seasonsJson
                .whereType<Map>()
                .map(
                  (season) => TournamentSeason.fromJson(
                    season.map((key, value) => MapEntry(key.toString(), value)),
                  ),
                )
                .toList()
          : const [],
      seasonCount: countJson is Map && countJson['seasons'] is num
          ? (countJson['seasons'] as num).toInt()
          : null,
    );
  }

  static String _stringValue(dynamic value, {String fallback = ''}) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    return fallback;
  }

  static String? _nullableString(dynamic value) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    return null;
  }
}

class TournamentSeason {
  final String name;
  final int? year;
  final String? status;

  const TournamentSeason({required this.name, this.year, this.status});

  factory TournamentSeason.fromJson(Map<String, dynamic> json) {
    final yearValue = json['year'];
    return TournamentSeason(
      name: json['name']?.toString() ?? 'Season',
      year: yearValue is num
          ? yearValue.toInt()
          : int.tryParse(yearValue?.toString() ?? ''),
      status: json['status']?.toString(),
    );
  }
}
