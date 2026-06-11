class Category {
  final String id;
  final String name;
  final String slug;
  final String? description;
  final String? icon;

  Category({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.icon,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'],
      icon: json['icon'],
    );
  }
}
