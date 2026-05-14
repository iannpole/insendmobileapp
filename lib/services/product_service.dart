import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/product.dart';

class ProductService {
  final Dio _dio = ApiClient().dio;

  Future<List<Product>> getProducts({String? category, String? search}) async {
    final params = <String, dynamic>{};
    if (category != null) params['category'] = category;
    if (search != null) params['search'] = search;

    final response = await _dio.get(
      ApiConstants.products,
      queryParameters: params,
    );
    final data = response.data['data'] ?? response.data;
    if (data is List) {
      return data.map((e) => Product.fromJson(e)).toList();
    }
    return [];
  }

  Future<Product> getProduct(String id) async {
    final response = await _dio.get('${ApiConstants.products}/$id');
    final data = response.data['data'] ?? response.data;
    return Product.fromJson(data);
  }
}
