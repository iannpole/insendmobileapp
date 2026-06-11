import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../services/location_service.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final ProductService _service = ProductService();
  final LocationService _locationService = LocationService();
  List<Product> _products = [];
  bool _loading = true;
  int _selectedFilter = 0;
  String _currentLocation = 'Memuat lokasi...';
  
  final TextEditingController _searchCtrl = TextEditingController();

  final List<Map<String, dynamic>> _filters = [
    {'name': 'Semua', 'icon': Icons.dashboard_rounded, 'slug': null},
    {'name': 'Sayuran', 'icon': Icons.eco_rounded, 'slug': 'sayuran-segar'},
    {'name': 'Buah', 'icon': Icons.apple, 'slug': 'buah-segar'},
    {'name': 'Daging', 'icon': Icons.set_meal_rounded, 'slug': 'daging-dan-seafood'},
    {'name': 'Seafood', 'icon': Icons.waves_rounded, 'slug': 'daging-dan-seafood'},
    {'name': 'Bumbu', 'icon': Icons.local_fire_department_rounded, 'slug': 'bumbu-dan-rempah'},
    {'name': 'Susu & Telur', 'icon': Icons.egg_rounded, 'slug': 'protein'},
    {'name': 'Sembako', 'icon': Icons.shopping_basket_rounded, 'slug': 'sembako'},
  ];

  @override
  void initState() {
    super.initState();
    _loadLocation();
    _load();
  }
  
  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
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
      final categoryFilter = _filters[_selectedFilter]['slug'] as String?;
      final searchFilter = _searchCtrl.text.trim().isNotEmpty ? _searchCtrl.text.trim() : null;
      
      final products = await _service.getProducts(category: categoryFilter, search: searchFilter);
      if (mounted) {
        setState(() {
          _products = products;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() { _products = []; _loading = false; });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverHeader(),
          SliverToBoxAdapter(child: _buildCategories()),
          _buildProductGrid(),
        ],
      ),
    );
  }

  Widget _buildSliverHeader() {
    return SliverAppBar(
      backgroundColor: AppColors.primary,
      expandedHeight: 140,
      pinned: true,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          children: [
            Positioned(
              right: -20,
              top: 20,
              child: Opacity(
                opacity: 0.1,
                child: const Icon(Icons.eco, size: 150, color: Colors.white),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Dikirim Besok',
                              style: TextStyle(fontSize: 10, color: AppColors.textOnPrimary.withOpacity(0.8), fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Text(
                                  _currentLocation,
                                  style: const TextStyle(fontSize: 13, color: AppColors.textOnPrimary, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Text(
                          'inSend',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.accent,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Row(
              children: [
                Icon(Icons.search, size: 20, color: AppColors.textPrimary.withOpacity(0.5)),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    onSubmitted: (_) {
                      setState(() => _loading = true);
                      _load();
                    },
                    decoration: InputDecoration(
                      hintText: 'Cari produk yang kamu mau..',
                      hintStyle: TextStyle(fontSize: 13, color: AppColors.textPrimary.withOpacity(0.5)),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.only(bottom: 12),
                    ),
                    style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() => _loading = true);
                    _load();
                  },
                  child: const Icon(Icons.mic_none, size: 20, color: AppColors.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return Container(
      color: AppColors.accent.withOpacity(0.2),
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 80,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, index) => const SizedBox(width: 16),
              itemBuilder: (_, i) {
                final isSelected = _selectedFilter == i;
                return GestureDetector(
                  onTap: () {
                    setState(() { _selectedFilter = i; _loading = true; });
                    _load();
                  },
                  child: Column(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2)),
                          ],
                          border: isSelected ? Border.all(color: AppColors.accent, width: 2) : null,
                        ),
                        child: Center(
                          child: Icon(
                            _filters[i]['icon'] as IconData,
                            size: 24,
                            color: isSelected ? Colors.white : AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _filters[i]['name'],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? AppColors.primary : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductGrid() {
    if (_loading) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    if (_products.isEmpty) {
      return const SliverFillRemaining(
        child: Center(child: Text("Tidak ada produk ditemukan.")),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.72,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => _gridProductCard(_products[index], index),
          childCount: _products.length,
        ),
      ),
    );
  }

  Widget _gridProductCard(Product product, int index) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)),
        );
      },
      child: ProductCard(
        product: product,
        animationIndex: index,
        onAdd: () {
          context.read<CartProvider>().addProduct(product);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('${product.name} ditambahkan ke keranjang'),
            duration: const Duration(seconds: 1),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ));
        },
      ),
    );
  }

  String _fmt(double v) {
    final s = v.toStringAsFixed(0);
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}
