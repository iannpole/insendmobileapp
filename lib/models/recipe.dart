class Recipe {
  final String id;
  final String? slug;
  final String title;
  final String? description;
  final List<String> ingredients;
  final List<String> steps;
  final int? cookTime;
  final int? prepTime;
  final int? totalTime;
  final int? servings;
  final String? difficulty;
  final String? category;
  final String? imageUrl;
  final List<String> images;
  final String? emoji;
  final bool isAiGenerated;
  final String? calories;

  Recipe({
    required this.id,
    this.slug,
    required this.title,
    this.description,
    this.ingredients = const [],
    this.steps = const [],
    this.cookTime,
    this.prepTime,
    this.totalTime,
    this.servings,
    this.difficulty,
    this.category,
    this.imageUrl,
    this.images = const [],
    this.emoji,
    this.isAiGenerated = false,
    this.calories,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    // Parse images array from API
    final rawImages = json['images'];
    List<String> imagesList = [];
    if (rawImages is List) {
      imagesList = rawImages.map((e) => e.toString()).toList();
    }

    // First image URL — backend sends 'thumbnail' for list, full 'images' for detail
    String? firstImage;
    if (imagesList.isNotEmpty) {
      firstImage = imagesList[0];
    } else {
      // 'thumbnail' is sent by RecipeResource in list view (bandwidth optimization)
      firstImage = json['thumbnail'] ?? json['image_url'] ?? json['image'];
    }
    // Also populate imagesList from thumbnail if images was empty (list view)
    if (imagesList.isEmpty && firstImage != null) {
      imagesList = [firstImage];
    }

    // Parse ingredients - can be list of strings or list of objects
    List<String> ingredientsList = [];
    final rawIngredients = json['ingredients'];
    if (rawIngredients is List) {
      ingredientsList = rawIngredients.map((e) {
        if (e is String) return e;
        if (e is Map) return e['name']?.toString() ?? e.toString();
        return e.toString();
      }).toList();
    }

    // Parse steps
    List<String> stepsList = [];
    final rawSteps = json['steps'] ?? json['instructions'];
    if (rawSteps is List) {
      stepsList = rawSteps.map((e) {
        if (e is String) return e;
        if (e is Map) return (e['instruction'] ?? e['description'])?.toString() ?? e.toString();
        return e.toString();
      }).toList();
    }

    return Recipe(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      slug: json['slug'],
      title: json['title'] ?? json['name'] ?? '',
      description: json['description'],
      ingredients: ingredientsList,
      steps: stepsList,
      cookTime: json['cook_time'] ?? json['cookTime'],
      prepTime: json['prep_time'] ?? json['prepTime'],
      totalTime: json['total_time'] ?? json['totalTime'],
      servings: json['servings'],
      difficulty: json['difficulty'],
      category: json['category'],
      imageUrl: firstImage,
      images: imagesList,
      emoji: json['emoji'],
      isAiGenerated: json['is_ai_generated'] ?? json['isAiGenerated'] ?? false,
      calories: json['calories']?.toString(),
    );
  }

  String get cookTimeDisplay {
    if (totalTime != null) return '$totalTime mnt';
    if (cookTime != null) return '$cookTime mnt';
    if (prepTime != null) return '$prepTime mnt';
    return '-';
  }

  String get servingsDisplay =>
      servings != null ? '$servings porsi' : '-';

  /// Resolve the best image URL, with fallback logic for storage paths
  String? get resolvedImageUrl {
    if (imageUrl != null && imageUrl!.isNotEmpty) return imageUrl;
    if (images.isNotEmpty) return images[0];
    return null;
  }
}
