class Order {
  final String id;
  final String orderNumber;
  final String status;
  final List<OrderItem> items;
  final double totalPrice;
  final String? createdAt;
  final List<TrackingStep> trackingSteps;
  final String? paymentMethod;
  final String? paymentStatus;
  final double? subtotal;
  final double? deliveryFee;
  final double? discountAmount;
  final String? promoCode;
  final String? notes;
  final Map<String, dynamic>? shippingAddress;

  Order({
    required this.id,
    required this.orderNumber,
    required this.status,
    this.items = const [],
    required this.totalPrice,
    this.createdAt,
    this.trackingSteps = const [],
    this.paymentMethod,
    this.paymentStatus,
    this.subtotal,
    this.deliveryFee,
    this.discountAmount,
    this.promoCode,
    this.notes,
    this.shippingAddress,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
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
      paymentMethod: json['payment_method'] ?? json['paymentMethod'],
      paymentStatus: json['payment_status'] ?? json['paymentStatus'],
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      deliveryFee: (json['delivery_fee'] ?? json['deliveryFee'] ?? 0).toDouble(),
      discountAmount: (json['discount_amount'] ?? json['discountAmount'] ?? 0).toDouble(),
      promoCode: json['promo_code'] ?? json['promoCode'],
      notes: json['notes'],
      shippingAddress: json['shipping_address'] is Map ? json['shipping_address'] : null,
    );
  }

  bool get isCancellable => status == 'pending' || status == 'awaiting_payment';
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
      quantity: json['quantity'] ?? json['qty'] ?? 1,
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
