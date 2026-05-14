class Recipe {
  final String id;
  final String title;
  final String? description;
  final List<String> ingredients;
  final List<String> steps;
  final int? cookTime;
  final int? servings;
  final String? difficulty;
  final String? category;
  final String? imageUrl;
  final String? emoji;
  final bool isAiGenerated;

  Recipe({
    required this.id,
    required this.title,
    this.description,
    this.ingredients = const [],
    this.steps = const [],
    this.cookTime,
    this.servings,
    this.difficulty,
    this.category,
    this.imageUrl,
    this.emoji,
    this.isAiGenerated = false,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? json['name'] ?? '',
      description: json['description'],
      ingredients: List<String>.from(json['ingredients'] ?? []),
      steps: List<String>.from(json['steps'] ?? []),
      cookTime: json['cook_time'] ?? json['cookTime'],
      servings: json['servings'],
      difficulty: json['difficulty'],
      category: json['category'],
      imageUrl: json['image_url'] ?? json['image'],
      emoji: json['emoji'],
      isAiGenerated: json['is_ai_generated'] ?? json['isAiGenerated'] ?? false,
    );
  }

  String get cookTimeDisplay =>
      cookTime != null ? '$cookTime mnt' : '-';

  String get servingsDisplay =>
      servings != null ? '$servings org' : '-';
}
