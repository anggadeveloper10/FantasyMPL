class AdminTournamentModel {
  final String id;
  final String name;
  final String slug;
  final String type;
  final String? description;
  final List<AdminSeasonModel> seasons;

  const AdminTournamentModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.type,
    this.description,
    this.seasons = const [],
  });

  factory AdminTournamentModel.fromJson(Map<String, dynamic> json) {
    final rawSeasons = json['seasons'];

    return AdminTournamentModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      type: json['type']?.toString() ?? 'OTHER',
      description: json['description']?.toString(),
      seasons: rawSeasons is List
          ? rawSeasons
                .whereType<Map>()
                .map(
                  (item) => AdminSeasonModel.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'slug': slug,
    'type': type,
    'description': description,
  };
}

class AdminSeasonModel {
  final String id;
  final String tournamentId;
  final String name;
  final int year;
  final DateTime? startDate;
  final DateTime? endDate;
  final String status;

  const AdminSeasonModel({
    required this.id,
    required this.tournamentId,
    required this.name,
    required this.year,
    this.startDate,
    this.endDate,
    required this.status,
  });

  factory AdminSeasonModel.fromJson(Map<String, dynamic> json) {
    return AdminSeasonModel(
      id: json['id']?.toString() ?? '',
      tournamentId: json['tournamentId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      year: int.tryParse(json['year']?.toString() ?? '') ?? 0,
      startDate: DateTime.tryParse(json['startDate']?.toString() ?? ''),
      endDate: DateTime.tryParse(json['endDate']?.toString() ?? ''),
      status: json['status']?.toString() ?? 'UPCOMING',
    );
  }

  Map<String, dynamic> toJson() => {
    'tournamentId': tournamentId,
    'name': name,
    'year': year,
    'startDate': startDate?.toIso8601String(),
    'endDate': endDate?.toIso8601String(),
    'status': status,
  };
}
