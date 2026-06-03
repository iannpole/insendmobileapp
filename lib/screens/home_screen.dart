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
import '../models/promotion.dart';
import '../services/promotion_service.dart';
import 'dart:async';
import 'product_detail_screen.dart';
import 'recipe_detail_screen.dart';
import 'market_screen.dart';
import 'main_shell.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ProductService _productService = ProductService();
  final RecipeService _recipeService = RecipeService();
  final LocationService _locationService = LocationService();
  final PromotionService _promotionService = PromotionService();

  List<Product> _products = [];
  List<Recipe> _recipes = [];
  List<Promotion> _promotions = [];
  bool _loading = true;
  String _currentLocation = 'Memuat lokasi...';

  final PageController _promoPageCtrl = PageController();
  Timer? _promoTimer;

  // Categories matching the web version
  final _categories = [
    {'name': 'Sayuran', 'icon': Icons.eco_rounded},
    {'name': 'Buah', 'icon': Icons.apple},
    {'name': 'Daging', 'icon': Icons.set_meal_rounded},
    {'name': 'Seafood', 'icon': Icons.waves_rounded},
    {'name': 'Bumbu', 'icon': Icons.local_fire_department_rounded},
    {'name': 'Susu & Telur', 'icon': Icons.egg_rounded},
    {'name': 'Camilan', 'icon': Icons.cookie_rounded},
  ];

  List<Map<String, dynamic>> get _dynamicCategories {
    if (_products.isEmpty) return _categories;
    final Set<String> foundCats = {};
    for (var p in _products) {
      final cat = p.categorySlug ?? p.category;
      if (cat != null && cat.isNotEmpty) {
        foundCats.add(cat);
      }
    }
    if (foundCats.isEmpty) return _categories;
    
    final Map<String, IconData> catIcons = {
      for (var c in _categories) (c['name'] as String).toLowerCase(): c['icon'] as IconData
    };
    
    return foundCats.map((cat) {
      final name = cat[0].toUpperCase() + cat.substring(1).replaceAll('-', ' ');
      final icon = catIcons[name.toLowerCase()] ?? Icons.inventory_2_rounded;
      return {'name': name, 'icon': icon};
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadLocation();
    _load();
    _startPromoTimer();
  }

  void _startPromoTimer() {
    _promoTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_promoPageCtrl.hasClients && _promotions.isNotEmpty) {
        int next = _promoPageCtrl.page!.round() + 1;
        if (next >= _promotions.length) next = 0;
        _promoPageCtrl.animateToPage(
          next,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _promoTimer?.cancel();
    _promoPageCtrl.dispose();
    super.dispose();
  }

  Color _parseColor(String? hexColor, Color fallback) {
    if (hexColor == null || hexColor.isEmpty) return fallback;
    hexColor = hexColor.toUpperCase().replaceAll('#', '');
    if (hexColor.length == 6) {
      hexColor = 'FF$hexColor';
    }
    return Color(int.tryParse(hexColor, radix: 16) ?? fallback.value);
  }

  Future<void> _loadLocation() async {
    final loc = await _locationService.getCurrentLocationString();
    if (mounted) {
      setState(() {
        _currentLocation = '$loc ▾';
      });
    }
  }

  Future<void> _changeLocation() async {
    final TextEditingController locCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Lokasi Pengiriman'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: locCtrl,
              decoration: const InputDecoration(
                hintText: 'Masukkan lokasi pengiriman...',
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () async {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Meminta akses lokasi...')));
                await _loadLocation();
              },
              icon: const Icon(Icons.my_location),
              label: const Text('Gunakan Lokasi Saat Ini'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (locCtrl.text.isNotEmpty) {
                setState(() => _currentLocation = '${locCtrl.text} ▾');
              }
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        _productService.getProducts(),
        _recipeService.getRecipes(),
        _promotionService.getPromotions(),
      ]);
      if (mounted) {
        setState(() {
          _products = results[0] as List<Product>;
          _recipes = results[1] as List<Recipe>;
          _promotions = results[2] as List<Promotion>;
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

          // Promotions
          SliverToBoxAdapter(child: _buildPromotions()),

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
                          (_, i) {
                            final product = _products[i];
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
                                animationIndex: i,
                                onAdd: () {
                                  context
                                      .read<CartProvider>()
                                      .addProduct(product);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                          '${product.name} ditambahkan ke keranjang'),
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
                            );
                          },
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

          // Reviews
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
              child: _sectionHeader('Ulasan Pelanggan', 'Lihat semua'),
            ),
          ),
          SliverToBoxAdapter(child: _buildReviews()),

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
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => SizedBox(
                    width: 180,
                    child: RecipeCard(
                      recipe: _recipes[i],
                      animationIndex: i,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: _recipes[i])),
                        );
                      },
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
      decoration: BoxDecoration(
        color: AppColors.primary,
        image: DecorationImage(
          image: const NetworkImage('https://images.unsplash.com/photo-1542838132-92c53300491e?auto=format&fit=crop&q=80&w=800'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(AppColors.primary.withValues(alpha: 0.85), BlendMode.srcOver),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Location
              GestureDetector(
                onTap: _changeLocation,
                child: Row(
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
              GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const MarketScreen()));
                },
                child: Container(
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
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategories() {
    final activeCategories = _categories;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
      child: SizedBox(
        height: 100,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: activeCategories.length,
          separatorBuilder: (_, _) => const SizedBox(width: 14),
          itemBuilder: (_, i) {
            return GestureDetector(
              onTap: () {
                // Navigate to market with category filter
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const MainShell(initialIndex: 1)),
                );
              },
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Icon(
                      activeCategories[i]['icon'] as IconData,
                      size: 24,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    activeCategories[i]['name'] as String,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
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

  Widget _buildPromotions() {
    if (_loading || _promotions.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: SizedBox(
        height: 155, // Increased height to fit full text
        child: PageView.builder(
          controller: _promoPageCtrl,
          itemCount: _promotions.length,
          itemBuilder: (context, index) {
            final promo = _promotions[index];
            final startColor = _parseColor(promo.bgColorStart, const Color(0xFFFF8904));
            final endColor = _parseColor(promo.bgColorEnd, const Color(0xFFFFB156));

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [startColor, endColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: startColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  clipBehavior: Clip.antiAlias,
                  children: [
                    if (promo.imageUrl != null)
                      Positioned(
                        right: 0,
                        top: 0,
                        bottom: 0,
                        width: 200, // Widened image area
                        child: ShaderMask(
                          shaderCallback: (rect) {
                            return const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [Colors.transparent, Colors.black],
                              stops: [0.0, 0.4], // Smooth blend start
                            ).createShader(rect);
                          },
                          blendMode: BlendMode.dstIn, // Only show image where shader is opaque
                          child: Image.network(
                            promo.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(color: endColor),
                          ),
                        ),
                      ),
                    if (promo.imageUrl == null)
                      Positioned(
                        right: -20,
                        bottom: -20,
                        child: Icon(Icons.shopping_basket, size: 100, color: Colors.white.withValues(alpha: 0.2)),
                      ),
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: promo.imageUrl != null ? 210 : double.infinity,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                              child: Text(promo.code, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: startColor)),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              promo.name,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white, height: 1.2),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              promo.description,
                              style: const TextStyle(fontSize: 11, color: Colors.white, height: 1.3),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildReviews() {
    final List<Map<String, dynamic>> reviews = [
      {'name': 'Budi S.', 'text': 'Sayurannya sangat segar dan pengiriman cepat!', 'rating': 5},
      {'name': 'Ani M.', 'text': 'Sangat membantu untuk mencari resep masakan.', 'rating': 5},
      {'name': 'Dedi K.', 'text': 'Harga murah dan kualitas mantap.', 'rating': 4},
    ];
    
    return SizedBox(
      height: 110,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: reviews.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final review = reviews[i];
          return Container(
            width: 240,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder, width: 0.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: AppColors.primary,
                      child: Text(review['name']![0].toString(), style: const TextStyle(fontSize: 12, color: Colors.white)),
                    ),
                    const SizedBox(width: 8),
                    Text(review['name']!.toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                    const Spacer(),
                    Row(
                      children: List.generate(review['rating'] as int, (index) => const Icon(Icons.star, color: Colors.amber, size: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '"${review['text']}"',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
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
