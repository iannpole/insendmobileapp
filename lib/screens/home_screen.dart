import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../models/product.dart';
import '../models/recipe.dart';
import '../services/product_service.dart';
import '../services/recipe_service.dart';
import '../services/location_service.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/recipe_card.dart';
import 'product_detail_screen.dart';
import 'market_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ProductService _productService = ProductService();
  final RecipeService _recipeService = RecipeService();
  final LocationService _locationService = LocationService();

  List<Product> _products = [];
  List<Recipe> _recipes = [];
  bool _loading = true;
  String _currentLocation = 'Memuat lokasi...';

  // Categories matching the web version
  final _categories = [
    {'name': 'Sayuran', 'emoji': '🥬'},
    {'name': 'Buah', 'emoji': '🍎'},
    {'name': 'Daging', 'emoji': '🥩'},
    {'name': 'Seafood', 'emoji': '🐟'},
    {'name': 'Bumbu', 'emoji': '🌶️'},
    {'name': 'Susu & Telur', 'emoji': '🥛'},
    {'name': 'Camilan', 'emoji': '🍪'},
  ];

  @override
  void initState() {
    super.initState();
    _loadLocation();
    _load();
  }

  Future<void> _loadLocation() async {
    final loc = await _locationService.getCurrentLocationString();
    if (mounted) {
      setState(() {
        _currentLocation = '$loc ▾';
      });
    }
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        _productService.getProducts(),
        _recipeService.getRecipes(),
      ]);
      if (mounted) {
        setState(() {
          _products = results[0] as List<Product>;
          _recipes = results[1] as List<Recipe>;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _products = [];
          _recipes = [];
          _loading = false;
        });
      }
    }
  }

  List<Product> get _discountedProducts =>
      _products.where((p) => p.hasDiscount).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Hero header
          SliverToBoxAdapter(child: _buildHero()),

          // Categories
          SliverToBoxAdapter(child: _buildCategories()),

          // Popular products header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: _sectionHeader('Produk populer', 'Lihat semua', onTap: () {
                // Navigate to market tab
              }),
            ),
          ),

          // Products grid
          _loading
              ? const SliverToBoxAdapter(
                  child: Center(
                      child: Padding(
                    padding: EdgeInsets.all(20),
                    child:
                        CircularProgressIndicator(color: AppColors.primary),
                  )),
                )
              : _products.isEmpty
                  ? const SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text("Tidak ada produk tersedia."),
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.68,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (_, i) => ProductCard(
                            product: _products[i],
                            animationIndex: i,
                            onAdd: () {
                              context
                                  .read<CartProvider>()
                                  .addProduct(_products[i]);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      '${_products[i].name} ditambahkan ke keranjang'),
                                  duration: const Duration(seconds: 1),
                                  backgroundColor: AppColors.primary,
                                  behavior: SnackBarBehavior.floating,
                                  margin: const EdgeInsets.all(16),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(12)),
                                ),
                              );
                            },
                          ),
                          childCount:
                              _products.length > 8 ? 8 : _products.length,
                        ),
                      ),
                    ),

          // Deal of the Week header
          if (!_loading && _discountedProducts.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF8904),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('🔥',
                              style: TextStyle(fontSize: 14)),
                          SizedBox(width: 4),
                          Text(
                            'Deal of the Week',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Deal of the Week grid
          if (!_loading && _discountedProducts.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.68,
                ),
                delegate: SliverChildBuilderDelegate(
                  (_, i) {
                    final product = _discountedProducts[i];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  ProductDetailScreen(product: product)),
                        );
                      },
                      child: ProductCard(
                        product: product,
                        animationIndex: i + 8,
                        onAdd: () {
                          context.read<CartProvider>().addProduct(product);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  '${product.name} ditambahkan ke keranjang'),
                              duration: const Duration(seconds: 1),
                              backgroundColor: AppColors.primary,
                              behavior: SnackBarBehavior.floating,
                              margin: const EdgeInsets.all(16),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        },
                      ),
                    );
                  },
                  childCount: _discountedProducts.length > 4
                      ? 4
                      : _discountedProducts.length,
                ),
              ),
            ),

          // Recipes header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
              child: _sectionHeader('Resep untuk kamu', 'Lihat semua'),
            ),
          ),

          // Recipes horizontal scroll
          if (!_loading && _recipes.isEmpty)
            const SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text("Tidak ada resep tersedia."),
                ),
              ),
            )
          else if (!_loading)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 220,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount:
                      _recipes.length > 6 ? 6 : _recipes.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => SizedBox(
                    width: 180,
                    child: RecipeCard(
                      recipe: _recipes[i],
                      animationIndex: i,
                    ),
                  ),
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 30)),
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
                  Text(_currentLocation,
                      style: const TextStyle(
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
      child: SizedBox(
        height: 100,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: _categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (_, i) {
            return GestureDetector(
              onTap: () {
                // Navigate to market with category filter
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const MarketScreen()),
                );
              },
              child: Column(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F3EF),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        _categories[i]['emoji']!,
                        style: const TextStyle(fontSize: 28),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _categories[i]['name']!,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, String link, {VoidCallback? onTap}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
        GestureDetector(
          onTap: onTap,
          child: Text(link,
              style:
                  const TextStyle(fontSize: 12, color: AppColors.success)),
        ),
      ],
    );
  }
}
