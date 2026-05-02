// lib/screens/categories_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_constants.dart';
import '../models/food_item.dart';
import '../services/static_foods_data.dart';
import '../widgets/food_item_card.dart';
import 'add_meal_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  String? _selectedCategory;

  final List<_Category> _categories = const [
    _Category('Fruits',     '🍎', Color(0xFFE74C3C), 'fruits',      'assets/images/fruits.png'),
    _Category('Vegetables', '🥦', Color(0xFF27AE60), 'vegetables',  'assets/images/vegetables.png'),
    _Category('Desi Foods', '🍛', Color(0xFFE67E22), 'desi foods',  'assets/images/desi.png'),
    _Category('Fast Food',  '🍔', Color(0xFFE74C3C), 'fast food',   'assets/images/fastfood.png'),
    _Category('Sweets',     '🍩', Color(0xFF9B59B6), 'sweets',      'assets/images/sweets.png'),
    _Category('Gym Diet',   '💪', Color(0xFF00FF88), 'gym diet',    'assets/images/gym.png'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _selectedCategory == null
          ? _buildCategoryGrid()
          : _buildFoodList(),
    );
  }

  // ══════════════════════════════════════════════
  // CATEGORY GRID — like screenshot
  // ══════════════════════════════════════════════
  Widget _buildCategoryGrid() {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Food Categories 🗂️',
                      style: GoogleFonts.spaceGrotesk(
                        color: AppColors.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const Text(
                      'Browse foods by category',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radiusM),
                    border: Border.all(color: AppColors.surfaceVariant),
                  ),
                  child: const Icon(Icons.calendar_today_rounded,
                      color: AppColors.neonGreen, size: 18),
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.95,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _categories.length,
              itemBuilder: (context, i) => _buildCategoryCard(_categories[i], i),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(_Category cat, int index) {
    final count = StaticFoodsData.getByCategory(cat.key).length;

    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = cat.key),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusL),
          border: Border.all(color: cat.color.withOpacity(0.2)),
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            // ── Big emoji background ──
            Positioned(
              bottom: -10,
              right: -10,
              child: Text(
                cat.emoji,
                style: const TextStyle(fontSize: 80, height: 1),
              ),
            ),
            // ── Gradient overlay ──
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.surface,
                      cat.color.withOpacity(0.05),
                    ],
                  ),
                ),
              ),
            ),
            // ── Content ──
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Small icon badge
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: cat.color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: cat.color.withOpacity(0.3)),
                    ),
                    child: Center(
                      child: Text(cat.emoji, style: const TextStyle(fontSize: 18)),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    cat.name,
                    style: TextStyle(
                      color: cat.color,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$count items',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: index * 80), duration: 400.ms)
        .scale(begin: const Offset(0.9, 0.9));
  }

  // ══════════════════════════════════════════════
  // FOOD LIST inside category
  // ══════════════════════════════════════════════
  Widget _buildFoodList() {
    final cat = _categories.firstWhere((c) => c.key == _selectedCategory);
    final foods = StaticFoodsData.getByCategory(_selectedCategory!);

    return SafeArea(
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _selectedCategory = null),
                  child: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSizes.radiusM),
                      border: Border.all(color: AppColors.surfaceVariant),
                    ),
                    child: const Icon(Icons.arrow_back_rounded,
                        color: AppColors.textPrimary, size: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${cat.emoji} ${cat.name}',
                  style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: cat.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${foods.length} items',
                    style: TextStyle(color: cat.color, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: foods.length,
              itemBuilder: (context, i) => FoodItemCard(
                food: foods[i],
                onAdd: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => AddMealScreen(preselectedFood: foods[i])),
                ),
              ).animate().fadeIn(delay: Duration(milliseconds: i * 40), duration: 300.ms),
            ),
          ),
        ],
      ),
    );
  }
}

class _Category {
  final String name;
  final String emoji;
  final Color color;
  final String key;
  final String imagePath;
  const _Category(this.name, this.emoji, this.color, this.key, this.imagePath);
}