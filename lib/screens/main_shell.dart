import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../providers/cart_provider.dart';
import 'home_screen.dart';
import 'market_screen.dart';
import 'recipe_screen.dart';
import 'profile_screen.dart';
import 'cart_screen.dart';
import 'ai_chat_screen.dart';
import 'order_screen.dart';
class MainShell extends StatefulWidget {
  final int initialIndex;
  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;

  final _screens = const [
    HomeScreen(),
    MarketScreen(),
    RecipeScreen(),
    OrderScreen(),
    ProfileScreen(),
  ];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading 
          ? _buildLoadingScreen()
          : IndexedStack(
              index: _currentIndex,
              children: _screens,
            ),
      floatingActionButton: _isLoading ? null : Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Cart FAB
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              if (cart.itemCount == 0) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: FloatingActionButton.extended(
                  heroTag: 'cartFab',
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()));
                  },
                  backgroundColor: AppColors.primary,
                  icon: const Icon(Icons.shopping_cart, color: AppColors.accent),
                  label: Text('${cart.itemCount} Item • Rp ${_fmt(cart.totalAmount)}', style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold)),
                ),
              );
            },
          ),
          // AI Chat FAB
          FloatingActionButton(
            heroTag: 'aiFab',
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AiChatScreen()));
            },
            backgroundColor: AppColors.accent,
            child: const Icon(Icons.auto_awesome, color: Colors.white),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.primary,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(0, Icons.home_outlined, Icons.home, 'Beranda'),
                _navItem(1, Icons.shopping_bag_outlined, Icons.shopping_bag, 'Shop'),
                _cartNavItem(),
                _navItem(3, Icons.receipt_long_outlined, Icons.receipt_long, 'Pemesanan'),
                _navItem(4, Icons.menu, Icons.menu, 'Menu'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        image: DecorationImage(
          image: const AssetImage('assets/images/loading.jpeg'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(AppColors.primary.withValues(alpha: 0.7), BlendMode.darken),
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.eco, size: 48, color: AppColors.accent),
            ),
            const SizedBox(height: 30),
            const CircularProgressIndicator(color: AppColors.accent),
            const SizedBox(height: 30),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                '"Setiap Pesanan membantu petani lokal tumbuh sejahtera"',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  fontStyle: FontStyle.italic,
                  letterSpacing: 0.5,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, IconData activeIcon, String label) {
    final isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              size: 22,
              color: index == 4 ? Colors.white : (isActive ? AppColors.accent : AppColors.textOnPrimary.withValues(alpha: 0.4)),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? AppColors.accent : AppColors.textOnPrimary.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Special center nav item for Resep that also shows cart badge
  Widget _cartNavItem() {
    final isActive = _currentIndex == 2;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = 2),
      onLongPress: () {
        // Long press opens cart
        Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()));
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  isActive ? Icons.menu_book : Icons.menu_book_outlined,
                  size: 22,
                  color: isActive ? AppColors.accent : AppColors.textOnPrimary.withValues(alpha: 0.4),
                ),
                // Cart badge
                Consumer<CartProvider>(
                  builder: (_, cart, _) {
                    if (cart.itemCount == 0) return const SizedBox.shrink();
                    return Positioned(
                      top: -6,
                      right: -10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF8904),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${cart.itemCount}',
                          style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              'Resep',
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? AppColors.accent : AppColors.textOnPrimary.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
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
