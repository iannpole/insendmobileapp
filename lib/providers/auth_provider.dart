import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../core/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

  User? _user;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _error;

  User? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get error => _error;

  Future<void> tryAutoLogin() async {
    _isLoading = true;
    notifyListeners();
    try {
      final token = await StorageService.getToken();
      if (token != null && token.isNotEmpty) {
        _user = await _authService.me();
      }
    } catch (_) {
      await StorageService.deleteToken();
      _user = null;
    }
    _isLoading = false;
    _isInitialized = true;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _authService.login(email, password);
      _user = await _authService.me();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = _parseError(e);
      notifyListeners();
      return false;
    }
  }

  /// Sign in with Google — gets idToken → sends to backend → stores JWT
  Future<bool> loginWithGoogle() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      // Sign out first to always show account picker
      await _googleSignIn.signOut();
      final account = await _googleSignIn.signIn();
      if (account == null) {
        // User cancelled
        _isLoading = false;
        notifyListeners();
        return false;
      }
      final auth = await account.authentication;
      final idToken = auth.idToken;
      if (idToken == null) throw Exception('Google ID token is null');

      await _authService.socialLogin(
        provider: 'google',
        idToken: idToken,
        name: account.displayName,
        email: account.email,
      );
      _user = await _authService.me();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = _parseError(e);
      notifyListeners();
      return false;
    }
  }

  /// Sign in with Apple — gets identityToken → sends to backend → stores JWT
  Future<bool> loginWithApple() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      final idToken = credential.identityToken;
      if (idToken == null) throw Exception('Apple identity token is null');

      final name = [
        credential.givenName,
        credential.familyName,
      ].where((e) => e != null).join(' ');

      await _authService.socialLogin(
        provider: 'apple',
        idToken: idToken,
        name: name.isNotEmpty ? name : null,
        email: credential.email,
      );
      _user = await _authService.me();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      // Apple cancelled = SignInWithAppleAuthorizationException with code cancelled
      if (e.toString().contains('AuthorizationErrorCode.canceled')) {
        _error = null; // Don't show error on cancel
      } else {
        _error = _parseError(e);
      }
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? phone,
    String? address,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _authService.register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
        phone: phone,
        address: address,
      );
      // _user is NOT set here. OTP flow will call loadUser() when done.
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = _parseError(e);
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  /// Reload user data from the server (e.g. after profile update)
  Future<void> loadUser() async {
    try {
      _user = await _authService.me();
      notifyListeners();
    } catch (_) {}
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  String _parseError(dynamic e) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map && data.containsKey('message')) return data['message'];
      switch (e.response?.statusCode) {
        case 401:
          return 'Email atau password salah.';
        case 422:
          return 'Data tidak valid. Periksa kembali input Anda.';
        case 409:
          return 'Email sudah digunakan. Silakan login.';
        default:
          return 'Terjadi kesalahan jaringan. Coba lagi.';
      }
    }
    return 'Terjadi kesalahan. Coba lagi.';
  }
}
