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

  Future<Order> createOrder(List<Map<String, dynamic>> items) async {
    final response = await _dio.post(
      ApiConstants.orders,
      data: {'items': items},
    );
    final data = response.data['data'] ?? response.data;
    return Order.fromJson(data);
  }
}
