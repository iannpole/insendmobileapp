class BlogPost {
  final String id;
  final String? slug;
  final String title;
  final String? excerpt;
  final String? content;
  final String? image;
  final String? category;
  final List<String> tags;
  final String? publishedAt;
  final String? createdAt;

  BlogPost({
    required this.id,
    this.slug,
    required this.title,
    this.excerpt,
    this.content,
    this.image,
    this.category,
    this.tags = const [],
    this.publishedAt,
    this.createdAt,
  });

  factory BlogPost.fromJson(Map<String, dynamic> json) {
    return BlogPost(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      slug: json['slug'],
      title: json['title'] ?? '',
      excerpt: json['excerpt'],
      content: json['content'],
      image: json['image'],
      category: json['category'],
      tags: (json['tags'] as List?)?.map((e) => e.toString()).toList() ?? [],
      publishedAt: json['published_at'],
      createdAt: json['created_at'],
    );
  }

  String get displayDate {
    final dateStr = publishedAt ?? createdAt;
    if (dateStr == null) return '';
    try {
      final d = DateTime.parse(dateStr);
      const months = [
        'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
      ];
      return '${d.day} ${months[d.month - 1]} ${d.year}';
    } catch (_) {
      return dateStr;
    }
  }
}
