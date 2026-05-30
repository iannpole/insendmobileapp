import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/constants.dart';
import '../models/recipe.dart';
import '../services/recipe_service.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

class RecipeScreen extends StatefulWidget {
  const RecipeScreen({super.key});

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  final RecipeService _service = RecipeService();
  List<Recipe> _recipes = [];
  bool _loading = true;
  int _selectedTab = 0;
  final _tabs = ['AI Generated', 'Tersimpan'];

  final List<Recipe> _demoRecipes = [
    Recipe(id: '0', title: 'Soto ayam kuah bening ala Insend AI', cookTime: 45, servings: 4, difficulty: 'Mudah', category: 'Makan siang', emoji: '🍲', isAiGenerated: true),
    Recipe(id: '1', title: 'Opor ayam santan', cookTime: 60, difficulty: 'Sedang', emoji: '🥘'),
    Recipe(id: '2', title: 'Mie goreng spesial', cookTime: 15, difficulty: 'Mudah', emoji: '🍜'),
    Recipe(id: '3', title: 'Ikan bakar bumbu kecap', cookTime: 30, difficulty: 'Mudah', emoji: '🐠'),
    Recipe(id: '4', title: 'Telur dadar crispy', cookTime: 10, difficulty: 'Mudah', emoji: '🍳'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final recipes = await _service.getRecipes(
        aiGenerated: _selectedTab == 0 ? true : null, // AI Generated
      );
      if (mounted) {
        setState(() {
          _recipes = recipes.isNotEmpty ? recipes : _demoRecipes;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() { _recipes = _demoRecipes; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final featured = _recipes.isNotEmpty ? _recipes[0] : null;
    final popular = _recipes.length > 1 ? _recipes.sublist(1) : <Recipe>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Featured
                        if (featured != null) _buildFeatured(featured),
                        const SizedBox(height: 14),
                        const Text('Resep populer',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        const SizedBox(height: 10),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.75,
                          ),
                          itemCount: popular.length > 6 ? 6 : popular.length,
                          itemBuilder: (_, i) => RecipeCard(
                            recipe: popular[i],
                            animationIndex: i,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: popular[i])),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        image: DecorationImage(
          image: const NetworkImage('https://images.unsplash.com/photo-1574484284002-952d92456975?auto=format&fit=crop&q=80&w=800'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(AppColors.primary.withValues(alpha: 0.85), BlendMode.srcOver),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Resep',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.textOnPrimary)),
              const SizedBox(height: 12),
              SizedBox(
                height: 38,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _tabs.length,
                  itemBuilder: (_, i) => GestureDetector(
                    onTap: () {
                      setState(() { _selectedTab = i; _loading = true; });
                      _load();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: _selectedTab == i ? AppColors.accent : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          _tabs[i],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _selectedTab == i
                                ? AppColors.accent
                                : AppColors.textOnPrimary.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatured(Recipe recipe) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: recipe)),
        );
      },
      child: _buildFeaturedContent(recipe),
    );
  }

  Widget _buildFeaturedContent(Recipe recipe) {
    final hasImage = recipe.resolvedImageUrl != null &&
        recipe.resolvedImageUrl!.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 160,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.pendingBg,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: hasImage
                  ? CachedNetworkImage(
                      imageUrl: recipe.resolvedImageUrl!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      placeholder: (_, _) => Center(
                        child: Text(recipe.emoji ?? '🍽', style: const TextStyle(fontSize: 50)),
                      ),
                      errorWidget: (_, _, _) => Center(
                        child: Text(recipe.emoji ?? '🍽', style: const TextStyle(fontSize: 50)),
                      ),
                    )
                  : Center(child: Text(recipe.emoji ?? '🍽', style: const TextStyle(fontSize: 50))),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (recipe.category != null)
                      _tag(recipe.category!, AppColors.doneBg, AppColors.doneFg),
                    if (recipe.isAiGenerated) ...[
                      const SizedBox(width: 6),
                      _tag('✨ AI', AppColors.aiBubbleBg, AppColors.aiBubbleFg),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(recipe.title,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _stat('⏱', recipe.cookTimeDisplay),
                    const SizedBox(width: 12),
                    _stat('👥', recipe.servingsDisplay),
                    const SizedBox(width: 12),
                    _stat('🔥', recipe.difficulty ?? 'Mudah'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: fg)),
    );
  }

  Widget _stat(String icon, String value) {
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 12)),
        const SizedBox(width: 3),
        Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
      ],
    );
  }
}
