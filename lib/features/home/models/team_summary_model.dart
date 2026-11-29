class TeamSummaryModel {
  final String id;
  final String name;
  final String shortName;
  final String slug;
  final String? logoUrl;
  final String? bannerUrl;
  final bool isActive;

  const TeamSummaryModel({
    required this.id,
    required this.name,
    required this.shortName,
    required this.slug,
    this.logoUrl,
    this.bannerUrl,
    this.isActive = true,
  });

  factory TeamSummaryModel.fromJson(Map<String, dynamic> json) {
    return TeamSummaryModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      shortName: json['shortName']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      logoUrl: json['logoUrl']?.toString(),
      bannerUrl: json['bannerUrl']?.toString(),
      isActive: json['isActive'] != false,
    );
  }
}
