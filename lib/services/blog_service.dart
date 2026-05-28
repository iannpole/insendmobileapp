import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../models/blog_post.dart';

class BlogService {
  final Dio _dio = ApiClient().dio;

  Future<List<BlogPost>> getPosts({String? category}) async {
    final params = <String, dynamic>{};
    if (category != null && category.isNotEmpty) params['category'] = category;

    final response = await _dio.get('/blog', queryParameters: params);
    final wrapper = response.data['data'] ?? response.data;
    // Handle Laravel pagination: data.data
    final data = wrapper is Map ? (wrapper['data'] ?? wrapper) : wrapper;
    if (data is List) {
      return data.map((e) => BlogPost.fromJson(e)).toList();
    }
    return [];
  }

  Future<BlogPost> getPost(String idOrSlug) async {
    final response = await _dio.get('/blog/$idOrSlug');
    final data = response.data['data'] ?? response.data;
    return BlogPost.fromJson(data);
  }

  Future<Map<String, dynamic>> getSidebar() async {
    final response = await _dio.get('/blog/sidebar');
    return response.data['data'] ?? {};
  }
}
