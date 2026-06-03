import 'package:flutter/material.dart';

class AppColors {
  // Primary brand
  static const Color primary = Color(0xFF00473B);
  static const Color primaryLight = Color(0xFF0A5C4D);
  static const Color primaryDark = Color(0xFF00352C);

  // Accent
  static const Color accent = Color(0xFFD1D58E);
  static const Color accentDark = Color(0xFFB8BD6A);

  // Surfaces
  static const Color surface = Color(0xFFFAFAF8);
  static const Color background = Color(0xFFF5F4F1);
  static const Color cardBorder = Color(0xFFD3D1C7);

  // Text
  static const Color textPrimary = Color(0xFF2C2C2A);
  static const Color textSecondary = Color(0xFF888780);
  static const Color textOnPrimary = Color(0xFFF1EFE8);

  // Status
  static const Color success = Color(0xFF3B6D11);
  static const Color warning = Color(0xFFEF9F27);
  static const Color error = Color(0xFFE24B4A);
  static const Color info = Color(0xFF185FA5);

  // Status badge backgrounds
  static const Color pendingBg = Color(0xFFFAEEDA);
  static const Color pendingFg = Color(0xFF854F0B);
  static const Color processingBg = Color(0xFFE1F5EE);
  static const Color processingFg = Color(0xFF0F6E56);
  static const Color shippedBg = Color(0xFFE6F1FB);
  static const Color shippedFg = Color(0xFF185FA5);
  static const Color doneBg = Color(0xFFEAF3DE);
  static const Color doneFg = Color(0xFF3B6D11);

  // AI Chat
  static const Color aiGreen = Color(0xFF5DCAA5);
  static const Color aiBubbleBg = Color(0xFFE1F5EE);
  static const Color aiBubbleFg = Color(0xFF0F6E56);
  static const Color aiChipBorder = Color(0xFF9FE1CB);
}

class ApiConstants {
  // Android emulator → 10.0.2.2. Change for physical device.
  static const String baseUrl = 'http://192.168.137.22:8000/api';

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';
  static const String socialLogin = '/auth/social-login'; // POST: {provider, token, name, email}

  // Products
  static const String products = '/products';

  // Recipes
  static const String recipes = '/recipes';

  // Orders
  static const String orders = '/orders';

  // AI
  static const String aiChat = '/ai/chat';
  static const String aiGenerateRecipe = '/ai/generate-recipe';
  static const String aiConversations = '/ai/conversations';

  // Blog
  static const String blog = '/blog';
  static const String blogSidebar = '/blog/sidebar';

  // Profile
  static const String profile = '/profile';
}
