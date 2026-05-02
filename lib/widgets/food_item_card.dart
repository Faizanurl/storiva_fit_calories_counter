// lib/widgets/food_item_card.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../models/food_item.dart';
import '../providers/app_provider.dart';

class FoodItemCard extends StatelessWidget {
  final FoodItem food;
  final VoidCallback onAdd;
  final bool isCompact;
  final bool showFavorite;

  const FoodItemCard({
    super.key,
    required this.food,
    required this.onAdd,
    this.isCompact = false,
    this.showFavorite = true,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final isFav = provider.isFavorite(food.id);
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(AppSizes.paddingM),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            border: Border.all(color: AppColors.surfaceVariant),
          ),
          child: Row(
            children: [
              // Calorie badge
              Container(
                width: isCompact ? 48 : 56,
                height: isCompact ? 48 : 56,
                decoration: BoxDecoration(
                  color: AppColors.neonGreen.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  border: Border.all(
                      color: AppColors.neonGreen.withValues(alpha: 0.3)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      food.calories.toInt().toString(),
                      style: const TextStyle(
                        color: AppColors.neonGreen,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      'kcal',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 9),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Food details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'per ${food.servingSize.toInt()}${food.servingUnit}',
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 11),
                    ),
                    if (!isCompact) ...[
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          _macroTag('P', food.protein, AppColors.proteinColor),
                          const SizedBox(width: 6),
                          _macroTag('C', food.carbs, AppColors.carbsColor),
                          const SizedBox(width: 6),
                          _macroTag('F', food.fat, AppColors.fatColor),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              // Action buttons
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showFavorite)
                    GestureDetector(
                      onTap: () => provider.toggleFavorite(food),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          isFav
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: isFav ? Colors.amber : AppColors.textMuted,
                          size: 20,
                        ),
                      ),
                    ),
                  GestureDetector(
                    onTap: onAdd,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.neonGreen,
                        borderRadius: BorderRadius.circular(AppSizes.radiusM),
                      ),
                      child: const Icon(Icons.add_rounded,
                          color: AppColors.background, size: 20),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _macroTag(String label, double value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$label: ${value.toStringAsFixed(1)}g',
        style:
            TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600),
      ),
    );
  }
}
