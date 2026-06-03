import 'recipe.dart';
import 'product.dart';

class AiMessage {
  final String role; // 'user' or 'assistant'
  final String content;
  final List<Recipe> recipeCards;
  final List<Product> productCards;
  final String? imageUrl;
  final DateTime timestamp;

  AiMessage({
    required this.role,
    required this.content,
    this.recipeCards = const [],
    this.productCards = const [],
    this.imageUrl,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  bool get isUser => role == 'user';
  bool get isAi => role == 'assistant';

  factory AiMessage.fromJson(Map<String, dynamic> json) {
    return AiMessage(
      role: json['role'] ?? 'assistant',
      content: json['content'] ?? '',
      recipeCards: (json['recipe_cards'] ?? json['recipes'] as List?)
              ?.map((e) => Recipe.fromJson(e))
              .toList() ??
          [],
      productCards: (json['products'] as List?)
              ?.map((e) => Product.fromJson(e))
              .toList() ??
          [],
      imageUrl: json['image_url'],
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp']) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class AiConversation {
  final String id;
  final String? title;
  final List<AiMessage> messages;
  final String? createdAt;

  AiConversation({
    required this.id,
    this.title,
    this.messages = const [],
    this.createdAt,
  });

  factory AiConversation.fromJson(Map<String, dynamic> json) {
    return AiConversation(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'],
      messages: (json['messages'] as List?)
              ?.map((e) => AiMessage.fromJson(e))
              .toList() ??
          [],
      createdAt: json['created_at'] ?? json['createdAt'],
    );
  }
}
