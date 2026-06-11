import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/recipe.dart';
import '../models/promotion.dart';
import '../models/category.dart';
import '../services/product_service.dart';
import '../services/recipe_service.dart';
import '../services/promotion_service.dart';
import '../services/category_service.dart';
import '../services/review_service.dart';

class HomeProvider extends ChangeNotifier {
  final ProductService _productService = ProductService();
  final RecipeService _recipeService = RecipeService();
  final PromotionService _promotionService = PromotionService();
  final CategoryService _categoryService = CategoryService();
  final ReviewService _reviewService = ReviewService();

  List<Product> _products = [];
  List<Recipe> _recipes = [];
  List<Promotion> _promotions = [];
  List<Category> _categories = [];
  List<Map<String, dynamic>> _featuredReviews = [];
  
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';

  List<Product> get products => _products;
  List<Recipe> get recipes => _recipes;
  List<Promotion> get promotions => _promotions;
  List<Category> get categories => _categories;
  List<Map<String, dynamic>> get featuredReviews => _featuredReviews;
  
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  String get errorMessage => _errorMessage;

  List<Product> get discountedProducts =>
      _products.where((p) => p.hasDiscount).toList();

  Future<void> fetchData() async {
    _isLoading = true;
    _hasError = false;
    _errorMessage = '';
    notifyListeners();

    try {
      final results = await Future.wait([
        _productService.getProducts(),
        _recipeService.getRecipes(),
        _promotionService.getPromotions(),
        _reviewService.getFeaturedReviews(),
        _categoryService.getCategories(),
      ]);

      _products = results[0] as List<Product>;
      _recipes = results[1] as List<Recipe>;
      _promotions = results[2] as List<Promotion>;
      _featuredReviews = results[3] as List<Map<String, dynamic>>;
      _categories = results[4] as List<Category>;
      
    } catch (e) {
      _hasError = true;
      _errorMessage = 'Gagal memuat data. Periksa koneksi internet Anda.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
