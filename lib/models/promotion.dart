class Promotion {
  final String id;
  final String code;
  final String name;
  final String description;
  final String type;
  final double value;
  final String displayValue;
  final String? imageUrl;
  final String? bgColorStart;
  final String? bgColorEnd;

  Promotion({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.type,
    required this.value,
    required this.displayValue,
    this.imageUrl,
    this.bgColorStart,
    this.bgColorEnd,
  });

  factory Promotion.fromJson(Map<String, dynamic> json) {
    return Promotion(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? '',
      value: (json['value'] ?? 0.0).toDouble(),
      displayValue: json['display_value'] ?? '',
      imageUrl: json['image_url'],
      bgColorStart: json['bg_color_start'],
      bgColorEnd: json['bg_color_end'],
    );
  }
}
