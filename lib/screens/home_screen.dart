import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/product.dart';
import '../models/recipe.dart';
import '../services/product_service.dart';
import '../services/recipe_service.dart';
import '../widgets/product_card.dart';
import '../widgets/recipe_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ProductService _productService = ProductService();
  final RecipeService _recipeService = RecipeService();

  List<Product> _products = [];
  List<Recipe> _recipes = [];
  bool _loading = true;
  int _selectedCat = 0;
  final _categories = ['Semua', 'Sayuran', 'Protein', 'Bumbu', 'Buah'];

  // Fallback demo data
  final List<Product> _demoProducts = [
    Product(id: '1', name: 'Wortel organik', price: 8500, unit: '500g / ikat', emoji: '🥕', discount: 20),
    Product(id: '2', name: 'Bawang merah', price: 12000, unit: '250g / bungkus', emoji: '🧅'),
    Product(id: '3', name: 'Ikan kakap merah', price: 35000, unit: '1 ekor ±500g', emoji: '🐟'),
    Product(id: '4', name: 'Telur kampung', price: 28000, unit: '10 butir / tray', emoji: '🥚'),
  ];

  final List<Recipe> _demoRecipes = [
    Recipe(id: '1', title: 'Rendang sapi klasik', cookTime: 90, difficulty: 'Sedang', emoji: '🍛'),
    Recipe(id: '2', title: 'Gado-gado segar', cookTime: 20, difficulty: 'Mudah', emoji: '🥗'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final products = await _productService.getProducts();
      final recipes = await _recipeService.getRecipes();
      if (mounted) {
        setState(() {
          _products = products.isNotEmpty ? products : _demoProducts;
          _recipes = recipes.isNotEmpty ? recipes : _demoRecipes;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _products = _demoProducts;
          _recipes = _demoRecipes;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Hero header
          SliverToBoxAdapter(child: _buildHero()),
          // Promo
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: _buildPromo(),
            ),
          ),
          // Popular products header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: _sectionHeader('Produk populer', 'Lihat semua'),
            ),
          ),
          // Products grid
          _loading
              ? const SliverToBoxAdapter(
                  child: Center(
                      child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )),
                )
              : SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.72,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => ProductCard(product: _products[i]),
                      childCount:
                          _products.length > 4 ? 4 : _products.length,
                    ),
                  ),
                ),
          // Recipes header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: _sectionHeader('Resep untuk kamu', 'Lihat semua'),
            ),
          ),
          // Recipes grid
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            sliver: SliverGrid(
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.9,
              ),
              delegate: SliverChildBuilderDelegate(
                (_, i) => RecipeCard(recipe: _recipes[i]),
                childCount: _recipes.length > 4 ? 4 : _recipes.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero() {
    return Container(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Location
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: AppColors.warning,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text('Kirim ke',
                      style: TextStyle(
                          fontSize: 11,
                          color:
                              AppColors.textOnPrimary.withValues(alpha: 0.6))),
                  const SizedBox(width: 4),
                  const Text('Jl. Sudirman, Jakarta ▾',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textOnPrimary)),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Mau masak apa\nhari ini?',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textOnPrimary,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 14),
              // Search bar
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search,
                        size: 18,
                        color:
                            AppColors.textOnPrimary.withValues(alpha: 0.5)),
                    const SizedBox(width: 8),
                    Text(
                      'Cari bahan, resep, produk…',
                      style: TextStyle(
                          fontSize: 13,
                          color:
                              AppColors.textOnPrimary.withValues(alpha: 0.5)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Category pills
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => GestureDetector(
                    onTap: () => setState(() => _selectedCat = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: _selectedCat == i
                            ? AppColors.accent
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _selectedCat == i
                              ? AppColors.accent
                              : AppColors.textOnPrimary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        _categories[i],
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _selectedCat == i
                              ? AppColors.primary
                              : AppColors.textOnPrimary.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPromo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00473B), Color(0xFF0A5C4D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Promo minggu ini',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Paket Masak\nHemat Rp 50rb',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textOnPrimary,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sayuran segar langsung petani',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.accent.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              const Text('🥦', style: TextStyle(fontSize: 40)),
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Belanja',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, String link) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary)),
        Text(link,
            style: const TextStyle(fontSize: 11, color: AppColors.success)),
      ],
    );
  }
}
