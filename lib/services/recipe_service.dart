import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/recipe.dart';

class RecipeService {
  final Dio _dio = ApiClient().dio;

  Future<List<Recipe>> getRecipes({String? category, String? search, bool? aiGenerated}) async {
    final params = <String, dynamic>{};
    if (category != null) params['category'] = category;
    if (search != null) params['search'] = search;
    if (aiGenerated != null) params['ai_generated'] = aiGenerated;

    final response = await _dio.get(
      ApiConstants.recipes,
      queryParameters: params,
    );
    final data = response.data['data'] ?? response.data;
    if (data is List) {
      return data.map((e) => Recipe.fromJson(e)).toList();
    }
    return [];
  }

  Future<Recipe> getRecipe(String id) async {
    final response = await _dio.get('${ApiConstants.recipes}/$id');
    final data = response.data['data'] ?? response.data;
    return Recipe.fromJson(data);
  }
}
