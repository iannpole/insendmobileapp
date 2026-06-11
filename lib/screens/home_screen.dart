import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../providers/cart_provider.dart';
import '../providers/home_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/home_components.dart';
import '../services/location_service.dart';
import 'product_detail_screen.dart';
import 'main_shell.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LocationService _locationService = LocationService();
  String _currentLocation = 'Memuat lokasi...';

  final PageController _promoPageCtrl = PageController();
  Timer? _promoTimer;

  @override
  void initState() {
    super.initState();
    _loadLocation();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeProvider>().fetchData();
      _startPromoTimer();
    });
  }

  void _startPromoTimer() {
    _promoTimer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (_promoPageCtrl.hasClients) {
        final provider = context.read<HomeProvider>();
        if (provider.promotions.isEmpty) return;
        
        int nextPage = _promoPageCtrl.page!.round() + 1;
        if (nextPage >= provider.promotions.length) {
          nextPage = 0;
          _promoPageCtrl.jumpToPage(0); // Jump instantly to first for continuous loop feel
        } else {
          _promoPageCtrl.animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _promoTimer?.cancel();
    _promoPageCtrl.dispose();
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

  Future<void> _changeLocation() async {
    final TextEditingController locCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Lokasi Pengiriman'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: locCtrl, decoration: const InputDecoration(hintText: 'Masukkan lokasi pengiriman...')),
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
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (locCtrl.text.isNotEmpty) setState(() => _currentLocation = '${locCtrl.text} ▾');
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<HomeProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const HomeSkeleton();
          }

          if (provider.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.wifi_off_rounded, size: 64, color: AppColors.textSecondary),
                  const SizedBox(height: 16),
                  Text(provider.errorMessage, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.fetchData(),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: HomeHeroBanner(currentLocation: _currentLocation, onChangeLocation: _changeLocation)),
              SliverToBoxAdapter(child: HomePromotions(pageCtrl: _promoPageCtrl)),
              const SliverToBoxAdapter(child: HomeCategories()),
              
              // Popular products header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Produk populer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MainShell(initialIndex: 1))),
                        child: const Text('Lihat semua', style: TextStyle(fontSize: 12, color: AppColors.success)),
                      ),
                    ],
                  ),
                ),
              ),

              // Products grid
              if (provider.products.isEmpty)
                const SliverToBoxAdapter(child: Center(child: Padding(padding: EdgeInsets.all(20), child: Text("Tidak ada produk tersedia."))))
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.68,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (_, i) {
                        final product = provider.products[i];
                        return GestureDetector(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product))),
                          child: ProductCard(
                            product: product,
                            animationIndex: i,
                            onAdd: () {
                              context.read<CartProvider>().addProduct(product);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('${product.name} ditambahkan'), duration: const Duration(seconds: 1), backgroundColor: AppColors.primary, behavior: SnackBarBehavior.floating, margin: const EdgeInsets.all(16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                              );
                            },
                          ),
                        );
                      },
                      childCount: provider.products.length > 8 ? 8 : provider.products.length,
                    ),
                  ),
                ),

              // Deal of the Week header
              if (provider.discountedProducts.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: const Color(0xFFFF8904), borderRadius: BorderRadius.circular(20)),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('🔥', style: TextStyle(fontSize: 14)),
                              SizedBox(width: 4),
                              Text('Deal of the Week', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Deal of the Week grid
              if (provider.discountedProducts.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.68,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (_, i) {
                        final product = provider.discountedProducts[i];
                        return GestureDetector(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product))),
                          child: ProductCard(
                            product: product,
                            animationIndex: i + 8,
                            onAdd: () {
                              context.read<CartProvider>().addProduct(product);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('${product.name} ditambahkan'), duration: const Duration(seconds: 1), backgroundColor: AppColors.primary, behavior: SnackBarBehavior.floating, margin: const EdgeInsets.all(16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                              );
                            },
                          ),
                        );
                      },
                      childCount: provider.discountedProducts.length > 4 ? 4 : provider.discountedProducts.length,
                    ),
                  ),
                ),

              const SliverToBoxAdapter(child: HomeReviews()),
              const SliverToBoxAdapter(child: HomeRecipes()),
              const SliverToBoxAdapter(child: SizedBox(height: 30)),
            ],
          );
        },
      ),
    );
  }
}
