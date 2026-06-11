import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants.dart';

class ReviewService {
  Future<List<Map<String, dynamic>>> getFeaturedReviews() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/reviews/featured'),
        headers: {
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['data'] != null) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}
