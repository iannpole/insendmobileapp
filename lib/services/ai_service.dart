import 'dart:io';
import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/ai_message.dart';

class AiService {
  final Dio _dio = ApiClient().dio;

  Future<Map<String, dynamic>> chat(
    String message, {
    File? imageFile,
    String? conversationId,
  }) async {
    if (imageFile != null) {
      final formData = FormData.fromMap({
        'message': message,
        if (conversationId != null) 'conversation_id': conversationId,
        'image': await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.path.split(Platform.pathSeparator).last,
        ),
      });
      final response = await _dio.post(
        ApiConstants.aiChat,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return response.data;
    }

    final response = await _dio.post(
      ApiConstants.aiChat,
      data: {
        'message': message,
        if (conversationId != null) 'conversation_id': conversationId,
      },
    );
    return response.data;
  }

  Future<List<AiConversation>> getConversations() async {
    final response = await _dio.get(ApiConstants.aiConversations);
    final data = response.data['data'] ?? response.data;
    if (data is List) {
      return data.map((e) => AiConversation.fromJson(e)).toList();
    }
    return [];
  }

  Future<AiConversation> getConversation(String id) async {
    final response = await _dio.get('${ApiConstants.aiConversations}/$id');
    final data = response.data['data'] ?? response.data;
    return AiConversation.fromJson(data);
  }
}
