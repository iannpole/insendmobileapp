class Order {
  final String id;
  final String orderNumber;
  final String status;
  final List<OrderItem> items;
  final double totalPrice;
  final String? createdAt;
  final List<TrackingStep> trackingSteps;

  Order({
    required this.id,
    required this.orderNumber,
    required this.status,
    this.items = const [],
    required this.totalPrice,
    this.createdAt,
    this.trackingSteps = const [],
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['_id'] ?? json['id'] ?? '',
      orderNumber: json['order_number'] ?? json['orderNumber'] ?? '',
      status: json['status'] ?? 'pending',
      items: (json['items'] as List?)
              ?.map((e) => OrderItem.fromJson(e))
              .toList() ??
          [],
      totalPrice: (json['total_price'] ?? json['totalPrice'] ?? 0).toDouble(),
      createdAt: json['created_at'] ?? json['createdAt'],
      trackingSteps: (json['tracking_steps'] as List?)
              ?.map((e) => TrackingStep.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class OrderItem {
  final String productId;
  final String name;
  final int quantity;
  final double price;
  final String? emoji;

  OrderItem({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.price,
    this.emoji,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['product_id'] ?? json['productId'] ?? '',
      name: json['name'] ?? '',
      quantity: json['quantity'] ?? 1,
      price: (json['price'] ?? 0).toDouble(),
      emoji: json['emoji'],
    );
  }
}

class TrackingStep {
  final String label;
  final String? time;
  final String status; // 'done', 'active', 'pending'

  TrackingStep({
    required this.label,
    this.time,
    this.status = 'pending',
  });

  factory TrackingStep.fromJson(Map<String, dynamic> json) {
    return TrackingStep(
      label: json['label'] ?? '',
      time: json['time'],
      status: json['status'] ?? 'pending',
    );
  }
}
