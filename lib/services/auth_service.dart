import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../core/storage_service.dart';
import '../models/user.dart';

class AuthService {
  final Dio _dio = ApiClient().dio;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _dio.post(
      ApiConstants.login,
      data: {'email': email, 'password': password},
    );
    final token = response.data['token'] ?? response.data['access_token'];
    if (token != null) await StorageService.saveToken(token);
    return response.data;
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? phone,
    String? address,
  }) async {
    final response = await _dio.post(
      ApiConstants.register,
      data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        if (phone != null) 'phone': phone,
        if (address != null) 'address': address,
      },
    );
    final token = response.data['token'] ?? response.data['access_token'];
    if (token != null) await StorageService.saveToken(token);
    return response.data;
  }

  /// Social login — sends the provider's ID token to our backend.
  /// The backend verifies it and returns our own JWT.
  Future<Map<String, dynamic>> socialLogin({
    required String provider,   // 'google' | 'apple'
    required String idToken,    // token from Google/Apple SDK
    String? name,
    String? email,
  }) async {
    final response = await _dio.post(
      ApiConstants.socialLogin,
      data: {
        'provider': provider,
        'token': idToken,
        if (name != null) 'name': name,
        if (email != null) 'email': email,
      },
    );
    final token = response.data['token'] ?? response.data['access_token'];
    if (token != null) await StorageService.saveToken(token);
    return response.data;
  }

  Future<User> me() async {
    final response = await _dio.get(ApiConstants.me);
    final userData =
        response.data['data'] ?? response.data['user'] ?? response.data;
    return User.fromJson(userData);
  }

  Future<void> logout() async {
    try {
      await _dio.post(ApiConstants.logout);
    } catch (_) {}
    await StorageService.deleteToken();
  }
}
