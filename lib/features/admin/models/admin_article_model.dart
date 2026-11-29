class AdminArticleModel {
  final String id;
  final String title;
  final String slug;
  final String? excerpt;
  final String content;
  final String? coverImageUrl;
  final String category;
  final String status;
  final bool isFeatured;
  final String authorName;
  final DateTime? publishedAt;
  final DateTime? createdAt;

  const AdminArticleModel({
    required this.id,
    required this.title,
    required this.slug,
    this.excerpt,
    required this.content,
    this.coverImageUrl,
    required this.category,
    required this.status,
    required this.isFeatured,
    required this.authorName,
    this.publishedAt,
    this.createdAt,
  });

  factory AdminArticleModel.fromJson(Map<String, dynamic> json) {
    return AdminArticleModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      excerpt: json['excerpt']?.toString(),
      content: json['content']?.toString() ?? '',
      coverImageUrl: json['coverImageUrl']?.toString(),
      category: json['category']?.toString() ?? 'GENERAL',
      status: json['status']?.toString() ?? 'DRAFT',
      isFeatured: json['isFeatured'] == true,
      authorName: json['authorName']?.toString() ?? 'MPL Indonesia',
      publishedAt: DateTime.tryParse(json['publishedAt']?.toString() ?? ''),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'slug': slug,
    'excerpt': excerpt,
    'content': content,
    'coverImageUrl': coverImageUrl,
    'category': category,
    'isFeatured': isFeatured,
    'authorName': authorName,
  };
}
