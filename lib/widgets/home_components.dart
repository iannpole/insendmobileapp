import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/constants.dart';
import '../models/promotion.dart';
import '../models/recipe.dart';
import '../providers/home_provider.dart';
import '../screens/recipe_detail_screen.dart';
import '../screens/main_shell.dart';
import '../screens/market_screen.dart';

// --- Skeleton Loaders ---
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(height: 250, color: Colors.white, margin: const EdgeInsets.only(bottom: 16)),
          ),
          SliverToBoxAdapter(
            child: Container(height: 100, color: Colors.white, margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8)),
          ),
          SliverToBoxAdapter(
            child: Container(height: 30, width: 150, color: Colors.white, margin: const EdgeInsets.only(left: 16, top: 16, bottom: 16)),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.68,
              ),
              delegate: SliverChildBuilderDelegate(
                (_, i) => Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                ),
                childCount: 4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Home Hero Banner ---
class HomeHeroBanner extends StatelessWidget {
  final String currentLocation;
  final VoidCallback onChangeLocation;

  const HomeHeroBanner({
    super.key,
    required this.currentLocation,
    required this.onChangeLocation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        image: DecorationImage(
          image: const CachedNetworkImageProvider('https://images.unsplash.com/photo-1542838132-92c53300491e?auto=format&fit=crop&q=80&w=800'),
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
              GestureDetector(
                onTap: onChangeLocation,
                child: Row(
                  children: [
                    Container(
                      width: 7, height: 7,
                      decoration: BoxDecoration(color: AppColors.warning, borderRadius: BorderRadius.circular(4)),
                    ),
                    const SizedBox(width: 5),
                    Text('Kirim ke', style: TextStyle(fontSize: 11, color: AppColors.textOnPrimary.withValues(alpha: 0.6))),
                    const SizedBox(width: 4),
                    Text(currentLocation, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textOnPrimary)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text('Mau masak apa\nhari ini?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.textOnPrimary, height: 1.2)),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MarketScreen())),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, size: 18, color: AppColors.textOnPrimary.withValues(alpha: 0.5)),
                      const SizedBox(width: 8),
                      Text('Cari bahan, resep, produk…', style: TextStyle(fontSize: 13, color: AppColors.textOnPrimary.withValues(alpha: 0.5))),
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
}

// --- Home Categories ---
class HomeCategories extends StatelessWidget {
  const HomeCategories({super.key});

  IconData _getIconForSlug(String slug) {
    switch (slug.toLowerCase()) {
      case 'sayuran': return Icons.eco_rounded;
      case 'buah': return Icons.apple;
      case 'daging': return Icons.set_meal_rounded;
      case 'seafood': return Icons.waves_rounded;
      case 'bumbu': return Icons.local_fire_department_rounded;
      case 'susu-telur': return Icons.egg_rounded;
      case 'camilan': return Icons.cookie_rounded;
      case 'minuman': return Icons.local_drink_rounded;
      default: return Icons.category_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, provider, child) {
        if (provider.categories.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
          child: SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: provider.categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (_, i) {
                final category = provider.categories[i];
                return GestureDetector(
                  onTap: () {
                    // Could pass category slug to MarketScreen to filter
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const MainShell(initialIndex: 1)));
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
                        child: Icon(_getIconForSlug(category.slug), size: 24, color: AppColors.primary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        category.name,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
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
    );
  }
}

// --- Home Promotions ---
class HomePromotions extends StatelessWidget {
  final PageController pageCtrl;
  const HomePromotions({super.key, required this.pageCtrl});

  Color _parseColor(String? hexColor, Color fallback) {
    if (hexColor == null || hexColor.isEmpty) return fallback;
    hexColor = hexColor.toUpperCase().replaceAll('#', '');
    if (hexColor.length == 6) hexColor = 'FF$hexColor';
    return Color(int.tryParse(hexColor, radix: 16) ?? fallback.value);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, provider, child) {
        if (provider.promotions.isEmpty) return const SizedBox.shrink();
        
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: SizedBox(
            height: 155,
            child: PageView.builder(
              controller: pageCtrl,
              itemCount: provider.promotions.length,
              itemBuilder: (context, index) {
                final promo = provider.promotions[index];
                final startColor = _parseColor(promo.bgColorStart, const Color(0xFFFF8904));
                final endColor = _parseColor(promo.bgColorEnd, const Color(0xFFFFB156));

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(colors: [startColor, endColor], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    boxShadow: [BoxShadow(color: startColor.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4))],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      clipBehavior: Clip.antiAlias,
                      children: [
                        if (promo.imageUrl != null)
                          Positioned(
                            right: 0, top: 0, bottom: 0, width: 200,
                            child: ShaderMask(
                              shaderCallback: (rect) => const LinearGradient(
                                begin: Alignment.centerLeft, end: Alignment.centerRight,
                                colors: [Colors.transparent, Colors.black], stops: [0.0, 0.4],
                              ).createShader(rect),
                              blendMode: BlendMode.dstIn,
                              child: CachedNetworkImage(
                                imageUrl: promo.imageUrl!,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(color: endColor),
                                errorWidget: (context, url, error) => Container(color: endColor),
                              ),
                            ),
                          ),
                        Positioned(
                          left: 0, top: 0, bottom: 0, width: promo.imageUrl != null ? 210 : double.infinity,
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
                                Text(promo.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white, height: 1.2), maxLines: 2, overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 4),
                                Text(promo.description, style: const TextStyle(fontSize: 11, color: Colors.white, height: 1.3), maxLines: 3, overflow: TextOverflow.ellipsis),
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
      },
    );
  }
}

// --- Home Reviews ---
class HomeReviews extends StatelessWidget {
  const HomeReviews({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, provider, child) {
        if (provider.featuredReviews.isEmpty) return const SizedBox.shrink();
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('Ulasan Pelanggan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                ],
              ),
            ),
            SizedBox(
              height: 110,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: provider.featuredReviews.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) {
                  final review = provider.featuredReviews[i];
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
                              backgroundImage: review['user_avatar'] != null ? CachedNetworkImageProvider(review['user_avatar']) : null,
                              child: review['user_avatar'] == null ? Text(review['user_name'].toString()[0].toUpperCase(), style: const TextStyle(fontSize: 12, color: Colors.white)) : null,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(review['user_name'] ?? 'User', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                            Row(
                              children: List.generate(review['rating'] ?? 5, (index) => const Icon(Icons.star, color: Colors.amber, size: 12)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('"${review['comment'] ?? ''}"', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontStyle: FontStyle.italic), maxLines: 2, overflow: TextOverflow.ellipsis),
                        const Spacer(),
                        Text(review['product_name'] ?? '', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }
    );
  }
}

// --- Home Recipes ---
class HomeRecipes extends StatelessWidget {
  const HomeRecipes({super.key});
  
  String? _getRecipeImage(Recipe recipe) {
    return recipe.resolvedImageUrl;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, provider, child) {
        if (provider.recipes.isEmpty) {
          return const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("Tidak ada resep tersedia.")));
        }
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Resep untuk kamu', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MainShell(initialIndex: 2))), // Navigate to Recipes Tab
                    child: const Text('Lihat semua', style: TextStyle(fontSize: 12, color: AppColors.success)),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 220,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: provider.recipes.length > 6 ? 6 : provider.recipes.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (_, i) {
                  final recipe = provider.recipes[i];
                  return SizedBox(
                    width: 180,
                    child: GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: recipe))),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppColors.cardBorder, width: 0.5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 120,
                              width: double.infinity,
                              decoration: BoxDecoration(color: AppColors.background, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                                child: Builder(builder: (context) {
                                final imgUrl = _getRecipeImage(recipe);
                                if (imgUrl == null || imgUrl.isEmpty) {
                                  return Center(
                                    child: Text(recipe.emoji ?? '🍽', style: const TextStyle(fontSize: 36)),
                                  );
                                }
                                return CachedNetworkImage(
                                  imageUrl: imgUrl,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Shimmer.fromColors(baseColor: Colors.grey[300]!, highlightColor: Colors.grey[100]!, child: Container(color: Colors.white)),
                                  errorWidget: (context, url, error) => Center(child: Text(recipe.emoji ?? '🍽', style: const TextStyle(fontSize: 36))),
                                );
                              }),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(recipe.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(Icons.local_fire_department, size: 12, color: Colors.orange),
                                      const SizedBox(width: 4),
                                      Text('${recipe.calories ?? 300} kcal', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }
    );
  }
}
