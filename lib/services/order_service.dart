import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/order.dart';

class OrderService {
  final Dio _dio = ApiClient().dio;

  Future<List<Order>> getOrders({String? status}) async {
    final params = <String, dynamic>{};
    if (status != null) params['status'] = status;

    final response = await _dio.get(
      ApiConstants.orders,
      queryParameters: params,
    );
    final data = response.data['data'] ?? response.data;
    if (data is List) {
      return data.map((e) => Order.fromJson(e)).toList();
    }
    return [];
  }

  Future<Order> getOrder(String id) async {
    final response = await _dio.get('${ApiConstants.orders}/$id');
    final data = response.data['data'] ?? response.data;
    return Order.fromJson(data);
  }

  /// Full checkout matching CartSidebar.vue placeOrder()
  Future<Order> createOrder({
    required List<Map<String, dynamic>> items,
    required Map<String, String> shippingAddress,
    required String paymentMethod,
    double deliveryFee = 0,
    double discountAmount = 0,
    String? promoCode,
    String? notes,
  }) async {
    final response = await _dio.post(
      ApiConstants.orders,
      data: {
        'items': items,
        'shipping_address': shippingAddress,
        'payment_method': paymentMethod,
        'delivery_fee': deliveryFee,
        'discount_amount': discountAmount,
        if (promoCode != null) 'promo_code': promoCode,
        if (notes != null) 'notes': notes,
      },
    );
    final data = response.data['data'] ?? response.data;
    return Order.fromJson(data);
  }

  Future<void> cancelOrder(String id) async {
    await _dio.delete('${ApiConstants.orders}/$id');
  }
}
