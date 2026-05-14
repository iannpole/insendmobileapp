class Product {
  final String id;
  final String name;
  final String? description;
  final double price;
  final double? originalPrice;
  final String? unit;
  final int stock;
  final String? category;
  final String? imageUrl;
  final String? emoji;
  final double? discount;
  final String? origin;

  Product({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    this.originalPrice,
    this.unit,
    this.stock = 0,
    this.category,
    this.imageUrl,
    this.emoji,
    this.discount,
    this.origin,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      price: (json['price'] ?? 0).toDouble(),
      originalPrice: json['original_price']?.toDouble(),
      unit: json['unit'],
      stock: json['stock'] ?? 0,
      category: json['category'],
      imageUrl: json['image_url'] ?? json['image'],
      emoji: json['emoji'],
      discount: json['discount']?.toDouble(),
      origin: json['origin'],
    );
  }

  bool get hasDiscount => discount != null && discount! > 0;
}
