// lib/widgets/meal_section_card.dart
import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../models/food_item.dart';

class MealSectionCard extends StatefulWidget {
  final String mealType;
  final String emoji;
  final Color color;
  final List<MealEntry> entries;
  final double totalCalories;
  final VoidCallback onAdd;
  final Function(String) onRemove;

  const MealSectionCard({
    super.key,
    required this.mealType,
    required this.emoji,
    required this.color,
    required this.entries,
    required this.totalCalories,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  State<MealSectionCard> createState() => _MealSectionCardState();
}

class _MealSectionCardState extends State<MealSectionCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Column(
        children: [
          // Header row
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(AppSizes.radiusM),
                    ),
                    child: Center(
                      child: Text(widget.emoji,
                          style: const TextStyle(fontSize: 18)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.mealType,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          widget.entries.isEmpty
                              ? 'No foods added'
                              : '${widget.entries.length} item${widget.entries.length > 1 ? 's' : ''}',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  if (widget.totalCalories > 0)
                    Text(
                      '${widget.totalCalories.toInt()} kcal',
                      style: TextStyle(
                        color: widget.color,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: widget.onAdd,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: widget.color.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(AppSizes.radiusS),
                      ),
                      child: Icon(Icons.add_rounded,
                          color: widget.color, size: 18),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          // Expanded entries
          if (_expanded && widget.entries.isNotEmpty) ...[
            const Divider(height: 1, color: AppColors.surfaceVariant),
            ...widget.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingM, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.foodItem.name,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${entry.quantity.toInt()}g • ${entry.adjustedCalories.toInt()} kcal',
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        _miniMacro(
                            'P', entry.adjustedProtein, AppColors.proteinColor),
                        const SizedBox(width: 4),
                        _miniMacro(
                            'C', entry.adjustedCarbs, AppColors.carbsColor),
                        const SizedBox(width: 4),
                        _miniMacro('F', entry.adjustedFat, AppColors.fatColor),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => widget.onRemove(entry.id),
                          child: const Icon(Icons.delete_outline_rounded,
                              color: AppColors.textMuted, size: 18),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 4),
          ],
        ],
      ),
    );
  }

  Widget _miniMacro(String label, double value, Color color) {
    return Text(
      '$label${value.toStringAsFixed(0)}g',
      style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600),
    );
  }
}
