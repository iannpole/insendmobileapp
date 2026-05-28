import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/ai_message.dart';

/// Web-safe AiService — no dart:io dependency.
/// Image upload (File) is only supported on native mobile (iOS/Android).
/// On web, only text chat is supported.
class AiService {
  final Dio _dio = ApiClient().dio;

  Future<Map<String, dynamic>> chat(
    String message, {
    // Using dynamic to avoid dart:io File dependency on web
    dynamic imageFile,
    String? conversationId,
  }) async {
    final body = <String, dynamic>{'message': message};
    if (conversationId != null) body['conversation_id'] = conversationId;

    // Image upload: only on native (imageFile is a dart:io File on mobile)
    // On web this path is never reached because ImagePicker isn't used on web
    if (imageFile != null) {
      try {
        // This block only runs on mobile — safe to use dart:io indirectly via Dio
        final formData = FormData();
        formData.fields.add(MapEntry('message', message));
        if (conversationId != null) {
          formData.fields.add(MapEntry('conversation_id', conversationId));
        }
        // imageFile.path works for mobile File objects
        formData.files.add(MapEntry(
          'image',
          await MultipartFile.fromFile(
            imageFile.path as String,
            filename: (imageFile.path as String).split('/').last,
          ),
        ));
        final response = await _dio.post(
          ApiConstants.aiChat,
          data: formData,
          options: Options(contentType: 'multipart/form-data'),
        );
        return response.data is Map<String, dynamic>
            ? response.data
            : {'reply': response.data.toString()};
      } catch (_) {
        // Fall through to text-only request if file upload fails
      }
    }

    final response = await _dio.post(
      ApiConstants.aiChat,
      data: body,
    );

    return response.data is Map<String, dynamic>
        ? response.data
        : {'reply': response.data.toString()};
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
