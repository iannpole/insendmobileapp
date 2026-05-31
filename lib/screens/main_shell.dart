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
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: _isLoading ? null : Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Cart FAB (still floating above the bottom bar)
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              if (cart.itemCount == 0) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: 20, right: 16),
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
          // AI Chat FAB (Docked in center)
          SizedBox(
            height: 60,
            width: 60,
            child: FloatingActionButton(
              heroTag: 'aiFab',
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AiChatScreen()));
              },
              backgroundColor: const Color(0xFFC5E063), // Light green like reference
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              child: const Icon(Icons.qr_code_scanner, color: AppColors.primary, size: 28), // Matches reference icon loosely, or auto_awesome
            ),
          ),
        ],
      ),
      bottomNavigationBar: _isLoading ? null : BottomAppBar(
        color: Colors.white,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        elevation: 10,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(0, Icons.home_outlined, Icons.home, 'Beranda'),
              _navItem(1, Icons.shopping_bag_outlined, Icons.shopping_bag, 'Shop', isCart: true),
              const SizedBox(width: 48), // Center space for FAB
              _navItem(3, Icons.receipt_long_outlined, Icons.receipt_long, 'Pesanan'),
              _navItem(4, Icons.person_outline, Icons.person, 'Profil'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return Container(
      color: Colors.white, // Full white background
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Image.asset(
                'assets/images/loading_screen.png',
                width: double.infinity,
                fit: BoxFit.cover, // Crop to fit the background
                alignment: Alignment.center,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.delivery_dining, size: 100, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(color: AppColors.accent),
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.fromLTRB(40, 0, 40, 40),
              child: Text(
                '"Setiap Pesanan membantu petani lokal tumbuh sejahtera"',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.primary,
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

  Widget _navItem(int index, IconData icon, IconData activeIcon, String label, {bool isCart = false}) {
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
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  isActive ? activeIcon : icon,
                  size: 24,
                  color: isActive ? AppColors.primary : Colors.grey.withValues(alpha: 0.6),
                ),
                if (isCart)
                  Consumer<CartProvider>(
                    builder: (_, cart, _) {
                      if (cart.itemCount == 0) return const SizedBox.shrink();
                      return Positioned(
                        top: -4,
                        right: -8,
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
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? AppColors.primary : Colors.grey.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // _cartNavItem removed as badge is now on Shop item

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
