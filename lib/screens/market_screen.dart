import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/product.dart';
import '../services/product_service.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final ProductService _service = ProductService();
  List<Product> _products = [];
  bool _loading = true;
  int _selectedFilter = 0;
  final _filters = ['Semua', 'Sayuran', 'Protein', 'Bumbu', 'Minuman'];

  final List<Product> _demoProducts = [
    Product(id: '1', name: 'Bayam segar organik', price: 7500, originalPrice: 10000, unit: '250g / ikat', emoji: '🥬', origin: 'Petani Garut', stock: 40),
    Product(id: '2', name: 'Ayam potong segar', price: 45000, unit: '1 ekor ±1kg', emoji: '🍗', origin: 'Peternakan Bogor'),
    Product(id: '3', name: 'Cabai merah keriting', price: 6000, unit: '100g', emoji: '🌶', origin: 'Petani Banyuwangi'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final products = await _service.getProducts(
        category: _selectedFilter == 0 ? null : _filters[_selectedFilter],
      );
      if (mounted) {
        setState(() {
          _products = products.isNotEmpty ? products : _demoProducts;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() { _products = _demoProducts; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Belanja Bahan',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textOnPrimary)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search, size: 18, color: AppColors.textOnPrimary.withValues(alpha: 0.5)),
                    const SizedBox(width: 8),
                    Text('Cari produk…', style: TextStyle(fontSize: 13, color: AppColors.textOnPrimary.withValues(alpha: 0.5))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Filter pills
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (_, i) => GestureDetector(
                onTap: () {
                  setState(() { _selectedFilter = i; _loading = true; });
                  _load();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _selectedFilter == i ? AppColors.primary : AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _selectedFilter == i ? AppColors.primary : AppColors.cardBorder,
                    ),
                  ),
                  child: Text(
                    _filters[i],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: _selectedFilter == i ? AppColors.textOnPrimary : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Count + sort
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${_products.length} produk tersedia',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
              Text('Sort: Terpopuler ▾',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 12),
          // Product list
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(30),
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          else
            ..._products.map((p) => _bigProductCard(p)),
        ],
      ),
    );
  }

  Widget _bigProductCard(Product product) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 0.5),
      ),
      child: Column(
        children: [
          Container(
            height: 110,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.doneBg,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Stack(
              children: [
                Center(child: Text(product.emoji ?? '🛒', style: const TextStyle(fontSize: 48))),
                if (product.stock > 0 && product.stock <= 50)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('Stok terbatas',
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w500, color: AppColors.doneBg)),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Text(
                  '${product.origin ?? "Petani lokal"} · ${product.unit ?? ""} · Stok ${product.stock}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text('Rp ${_fmt(product.price)}',
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                        if (product.originalPrice != null) ...[
                          const SizedBox(width: 6),
                          Text('Rp ${_fmt(product.originalPrice!)}',
                              style: const TextStyle(fontSize: 10, color: AppColors.textSecondary, decoration: TextDecoration.lineThrough)),
                        ],
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text('+ Keranjang',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textOnPrimary)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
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
