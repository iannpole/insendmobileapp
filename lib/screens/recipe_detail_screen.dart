import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/constants.dart';
import '../models/recipe.dart';

class RecipeDetailScreen extends StatelessWidget {
  final Recipe recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.background,
            expandedHeight: 300,
            pinned: true,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, size: 16, color: AppColors.textPrimary),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.bookmark, size: 20, color: AppColors.primary),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Resep disimpan!'),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: recipe.resolvedImageUrl != null && recipe.resolvedImageUrl!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: recipe.resolvedImageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => Center(
                        child: Text(recipe.emoji ?? '🍽️', style: const TextStyle(fontSize: 80)),
                      ),
                      errorWidget: (_, _, _) => Center(
                        child: Text(recipe.emoji ?? '🍽️', style: const TextStyle(fontSize: 80)),
                      ),
                    )
                  : Center(
                      child: Text(recipe.emoji ?? '🍽️', style: const TextStyle(fontSize: 80)),
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.aiBubbleBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('✨ AI Generated', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.aiBubbleFg)),
                      ),
                      const SizedBox(width: 8),
                      if (recipe.category != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.doneBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(recipe.category!, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.doneFg)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    recipe.title,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 16),
                  
                  // Info Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildInfoColumn('Waktu', recipe.cookTimeDisplay),
                      _buildInfoColumn('Porsi', recipe.servingsDisplay),
                      _buildInfoColumn('Level', recipe.difficulty ?? 'Mudah'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Ingredients
                  const Text(
                    'Bahan-bahan',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: recipe.ingredients != null && recipe.ingredients!.isNotEmpty
                        ? Column(
                            children: recipe.ingredients!.map((ing) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8.0),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.circle, size: 8, color: AppColors.primary),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(ing, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary))),
                                    ],
                                  ),
                                )).toList(),
                          )
                        : const Text('Resep ini tidak memiliki daftar bahan spesifik.', style: TextStyle(color: AppColors.textSecondary)),
                  ),
                  const SizedBox(height: 24),
                  
                  // Instructions
                  const Text(
                    'Cara Membuat',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: recipe.steps.isNotEmpty
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: recipe.steps.asMap().entries.map((e) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12.0),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('${e.key + 1}.', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(e.value, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5))),
                                    ],
                                  ),
                                )).toList(),
                          )
                        : const Text('Instruksi memasak tidak tersedia.', style: TextStyle(color: AppColors.textSecondary)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
      ],
    );
  }
}
