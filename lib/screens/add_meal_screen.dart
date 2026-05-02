// lib/screens/add_meal_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../constants/app_constants.dart';
import '../models/food_item.dart';
import '../providers/app_provider.dart';
import '../providers/food_search_provider.dart';
import '../services/food_api_service.dart';
import '../services/static_foods_data.dart';
import '../widgets/food_item_card.dart';
import 'package:shimmer/shimmer.dart';

class AddMealScreen extends StatefulWidget {
  final String mealType;
  final FoodItem? preselectedFood;

  const AddMealScreen({
    super.key,
    this.mealType = 'Snacks',
    this.preselectedFood,
  });

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  final _searchController = TextEditingController();
  final _quantityController = TextEditingController(text: '100');
  late String _selectedMealType;
  FoodItem? _selectedFood;
  late FoodSearchProvider _searchProvider;

  final _mealTypes = [
    ('Breakfast', '🌅'),
    ('Lunch', '☀️'),
    ('Dinner', '🌙'),
    ('Snacks', '🍿'),
  ];

  @override
  void initState() {
    super.initState();
    _selectedMealType = widget.mealType;
    _selectedFood = widget.preselectedFood;
    _searchProvider = FoodSearchProvider(FoodApiService());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _quantityController.dispose();
    _searchProvider.dispose();
    super.dispose();
  }

  double get _calories {
    if (_selectedFood == null) return 0;
    final qty = double.tryParse(_quantityController.text) ?? 100;
    return _selectedFood!.calories * qty / 100;
  }

  Future<void> _addMeal() async {
    if (_selectedFood == null) return;

    final qty = double.tryParse(_quantityController.text) ?? 100;
    final entry = MealEntry(
      id: const Uuid().v4(),
      foodItem: _selectedFood!,
      quantity: qty,
      mealType: _selectedMealType.toLowerCase(),
      addedAt: DateTime.now(),
    );

    await context.read<AppProvider>().addMealEntry(entry);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added ${_selectedFood!.name} to $_selectedMealType'),
          backgroundColor: AppColors.neonGreen,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _searchProvider,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Add Food'),
          backgroundColor: AppColors.background,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMealTypeSelector(),
                    const SizedBox(height: 20),
                    if (_selectedFood != null) ...[
                      _buildSelectedFoodCard(),
                      const SizedBox(height: 20),
                    ],
                    _buildSearchSection(),
                  ],
                ),
              ),
            ),
            if (_selectedFood != null) _buildAddButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildMealTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Add to',
            style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _mealTypes.map((m) {
              final isSelected = _selectedMealType == m.$1;
              return GestureDetector(
                onTap: () => setState(() => _selectedMealType = m.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.neonGreen.withValues(alpha: 0.2)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radiusXXL),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.neonGreen
                          : AppColors.surfaceVariant,
                    ),
                  ),
                  child: Text(
                    '${m.$2} ${m.$1}',
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.neonGreen
                          : AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedFoodCard() {
    final food = _selectedFood!;
    final qty = double.tryParse(_quantityController.text) ?? 100;
    final cal = food.calories * qty / 100;
    final prot = food.protein * qty / 100;
    final carbs = food.carbs * qty / 100;
    final fat = food.fat * qty / 100;

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: AppColors.neonGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        border: Border.all(color: AppColors.neonGreen.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  food.name,
                  style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _selectedFood = null),
                child: const Icon(Icons.close_rounded,
                    color: AppColors.textMuted, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('Serving (g): ',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              SizedBox(
                width: 80,
                child: TextField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppColors.neonGreen,
                      fontSize: 16,
                      fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    filled: true,
                    fillColor: AppColors.surfaceVariant,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radiusS),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _macroStat('Cal', cal, AppColors.calorieColor),
              _macroStat('Prot', prot, AppColors.proteinColor),
              _macroStat('Carbs', carbs, AppColors.carbsColor),
              _macroStat('Fat', fat, AppColors.fatColor),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).scale(begin: const Offset(0.95, 0.95));
  }

  Widget _macroStat(String label, double value, Color color) {
    return Column(
      children: [
        Text(
          value.toStringAsFixed(0),
          style: TextStyle(
              color: color, fontSize: 18, fontWeight: FontWeight.w800),
        ),
        Text(label,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
      ],
    );
  }

  Widget _buildSearchSection() {
    return Consumer<FoodSearchProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Search Food',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            TextField(
              controller: _searchController,
              style:
                  const TextStyle(color: AppColors.textPrimary, fontSize: 16),
              decoration: InputDecoration(
                hintText: 'Type to search...',
                prefixIcon: const Icon(Icons.search_rounded,
                    color: AppColors.textMuted),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded,
                            color: AppColors.textMuted),
                        onPressed: () {
                          _searchController.clear();
                          provider.clear();
                        },
                      )
                    : null,
              ),
              onChanged: (q) => provider.searchFood(q),
            ),
            const SizedBox(height: 16),
            if (provider.isLoading) _buildShimmerList(),
            if (provider.state == SearchState.success)
              _buildResultsList(provider.results),
            if (provider.state == SearchState.idle) _buildPopularFoods(),
          ],
        );
      },
    );
  }

  Widget _buildShimmerList() {
    return Column(
      children: List.generate(
        4,
        (_) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Shimmer.fromColors(
            baseColor: AppColors.surface,
            highlightColor: AppColors.surfaceVariant,
            child: Container(
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusM),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultsList(List<FoodItem> foods) {
    return Column(
      children: foods
          .take(10)
          .map((f) => FoodItemCard(
                food: f,
                onAdd: () => setState(() => _selectedFood = f),
                isCompact: true,
              ))
          .toList(),
    );
  }

  Widget _buildPopularFoods() {
    final gymFoods = StaticFoodsData.getByCategory('gym diet').take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Popular Gym Foods',
            style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        ...gymFoods.map((f) => FoodItemCard(
              food: f,
              onAdd: () => setState(() => _selectedFood = f),
              isCompact: true,
            )),
      ],
    );
  }

  Widget _buildAddButton() {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.surfaceVariant)),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${_calories.toInt()} kcal',
                style: const TextStyle(
                    color: AppColors.neonGreen,
                    fontSize: 20,
                    fontWeight: FontWeight.w800),
              ),
              Text(
                'to $_selectedMealType',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _addMeal,
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Add to Meal'),
            ),
          ),
        ],
      ),
    );
  }
}
