class AdminTeamModel {
  final String id;
  final String name;
  final String shortName;
  final String? logo;

  const AdminTeamModel({
    required this.id,
    required this.name,
    required this.shortName,
    this.logo,
  });

  factory AdminTeamModel.fromJson(Map<String, dynamic> json) {
    return AdminTeamModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      shortName: json['shortName']?.toString() ?? '',
      logo: json['logo']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'shortName': shortName, 'logo': logo};
  }
}
