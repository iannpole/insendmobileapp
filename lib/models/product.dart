class Product {
  final String id;
  final String? slug;
  final String name;
  final String? description;
  final double price;          // effective/sale price
  final double? basePrice;     // original price before discount
  final double? originalPrice; // alias for backwards compat
  final String? unit;
  final int stock;
  final String? category;
  final String? categorySlug;
  final String? imageUrl;
  final List<String> images;
  final String? emoji;
  final double? discount;
  final double? discountPercentage;
  final bool isDiscounted;
  final String? origin;
  final double? averageRating;
  final int? reviewCount;
  final List<String> tags;

  Product({
    required this.id,
    this.slug,
    required this.name,
    this.description,
    required this.price,
    this.basePrice,
    this.originalPrice,
    this.unit,
    this.stock = 0,
    this.category,
    this.categorySlug,
    this.imageUrl,
    this.images = const [],
    this.emoji,
    this.discount,
    this.discountPercentage,
    this.isDiscounted = false,
    this.origin,
    this.averageRating,
    this.reviewCount,
    this.tags = const [],
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    // Parse images array from API
    final rawImages = json['images'];
    List<String> imagesList = [];
    if (rawImages is List) {
      imagesList = rawImages.map((e) => e.toString()).toList();
    }

    // Determine effective price: sale_price > effective_price > base_price > price
    final salePrice = _toDouble(json['sale_price']);
    final basePrice = _toDouble(json['base_price']);
    final effectivePrice = _toDouble(json['effective_price']);
    final fallbackPrice = _toDouble(json['price']);

    final price = salePrice ?? effectivePrice ?? basePrice ?? fallbackPrice ?? 0;

    // First image URL
    String? firstImage;
    if (imagesList.isNotEmpty) {
      firstImage = imagesList[0];
    } else {
      firstImage = json['image_url'] ?? json['image'];
    }

    return Product(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      slug: json['slug'],
      name: json['name'] ?? '',
      description: json['description'],
      price: price,
      basePrice: basePrice,
      originalPrice: basePrice ?? json['original_price']?.toDouble(),
      unit: json['unit'],
      stock: json['stock_quantity'] ?? json['stock'] ?? 0,
      category: json['category_slug'] ?? json['category'],
      categorySlug: json['category_slug'],
      imageUrl: firstImage,
      images: imagesList,
      emoji: json['emoji'],
      discount: json['discount']?.toDouble(),
      discountPercentage: json['discount_percentage']?.toDouble(),
      isDiscounted: json['is_discounted'] == true ||
          (basePrice != null && salePrice != null && basePrice > salePrice),
      origin: json['origin'],
      averageRating: _toDouble(json['average_rating']),
      reviewCount: json['review_count'],
      tags: (json['tags'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  bool get hasDiscount =>
      isDiscounted || (discountPercentage != null && discountPercentage! > 0);

  int get calculatedDiscountPercent {
    if (discountPercentage != null && discountPercentage! > 0) {
      return discountPercentage!.round();
    }
    if (basePrice != null && basePrice! > price && basePrice! > 0) {
      return ((basePrice! - price) / basePrice! * 100).round();
    }
    return 0;
  }

  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }
}
