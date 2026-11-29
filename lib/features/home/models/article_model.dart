class ArticleModel {
  final String id;
  final String title;
  final String slug;
  final String excerpt;
  final String content;
  final String? coverImageUrl;
  final String category;
  final String authorName;
  final DateTime? publishedAt;
  final DateTime? createdAt;
  final bool isFeatured;
  final String? weeklyAwardPollId;
  final int? weeklyAwardWeek;
  final DateTime? weeklyAwardClosesAt;

  const ArticleModel({
    required this.id,
    required this.title,
    required this.slug,
    this.excerpt = '',
    this.content = '',
    this.coverImageUrl,
    this.category = 'GENERAL',
    this.authorName = 'MPL Indonesia',
    this.publishedAt,
    this.createdAt,
    this.isFeatured = false,
    this.weeklyAwardPollId,
    this.weeklyAwardWeek,
    this.weeklyAwardClosesAt,
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    final pollValue = json['weeklyAwardPoll'];
    final poll = pollValue is Map
        ? pollValue.map((key, value) => MapEntry(key.toString(), value))
        : const <String, dynamic>{};
    return ArticleModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      excerpt: json['excerpt']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      coverImageUrl: json['coverImageUrl']?.toString(),
      category: json['category']?.toString() ?? 'GENERAL',
      authorName: json['authorName']?.toString() ?? 'MPL Indonesia',
      publishedAt: _parseDate(json['publishedAt']),
      createdAt: _parseDate(json['createdAt']),
      isFeatured: json['isFeatured'] == true,
      weeklyAwardPollId: poll['id']?.toString(),
      weeklyAwardWeek: poll['week'] is int
          ? poll['week'] as int
          : int.tryParse(poll['week']?.toString() ?? ''),
      weeklyAwardClosesAt: _parseDate(poll['closesAt']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
