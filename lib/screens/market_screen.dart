import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../services/location_service.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart'; 
import 'cart_screen.dart';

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
    {'name': 'Semua', 'emoji': '🛒'},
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
      final categoryFilter = _selectedFilter == 0 ? null : _filters[_selectedFilter]['name'] as String;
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

  void _showCartSheet() {
    // Read cart from the OUTER context (has Provider) before opening the sheet
    final cart = context.read<CartProvider>();
    final scaffoldCtx = context; // capture outer scaffold context

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      // useRootNavigator keeps the sheet in the Provider tree
      useRootNavigator: false,
      builder: (sheetCtx) {
        // Re-attach to the outer Provider tree by wrapping with ChangeNotifierProvider.value
        return ChangeNotifierProvider<CartProvider>.value(
          value: cart,
          child: Consumer<CartProvider>(
            builder: (_, cartData, __) {
              return Container(
                height: MediaQuery.of(scaffoldCtx).size.height * 0.7,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    Container(
                      width: 40, height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Keranjang Belanja',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Expanded(
                      child: cartData.items.isEmpty
                          ? const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('🛒', style: TextStyle(fontSize: 48)),
                                  SizedBox(height: 12),
                                  Text('Keranjang kosong',
                                      style: TextStyle(color: AppColors.textSecondary)),
                                ],
                              ),
                            )
                          : ListView.builder(
                              itemCount: cartData.items.length,
                              itemBuilder: (_, i) {
                                final item = cartData.items[i];
                                return ListTile(
                                  leading: Text(item.product.emoji ?? '🛒',
                                      style: const TextStyle(fontSize: 30)),
                                  title: Text(item.product.name),
                                  subtitle: Text(
                                      'Rp ${_fmt(item.product.price)} x ${item.quantity}'),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        color: Colors.red),
                                    onPressed: () =>
                                        cartData.removeProduct(item.product.id),
                                  ),
                                );
                              },
                            ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, -5),
                          ),
                        ],
                      ),
                      child: SafeArea(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('Total Pembayaran',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary)),
                                Text(
                                  'Rp ${_fmt(cartData.totalAmount)}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            ElevatedButton(
                              onPressed: cartData.items.isEmpty
                                  ? null
                                  : () {
                                      Navigator.pop(sheetCtx);
                                      cartData.clearCart();
                                      ScaffoldMessenger.of(scaffoldCtx).showSnackBar(
                                        SnackBar(
                                          content: const Text('Pesanan berhasil dibuat! 🎉'),
                                          backgroundColor: AppColors.success,
                                          behavior: SnackBarBehavior.floating,
                                          margin: const EdgeInsets.all(16),
                                          shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12)),
                                        ),
                                      );
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: AppColors.accent,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24, vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text('Order Now',
                                  style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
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
      floatingActionButton: Consumer<CartProvider>(
        builder: (context, cart, child) {
          if (cart.itemCount == 0) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()));
            },
            backgroundColor: AppColors.primary,
            icon: const Icon(Icons.shopping_cart, color: AppColors.accent),
            label: Text('${cart.itemCount} Item • Rp ${_fmt(cart.totalAmount)}', style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold)),
          );
        },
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
                          child: Text(_filters[i]['emoji'], style: const TextStyle(fontSize: 24)),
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
