// lib/screens/food_search_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../constants/app_constants.dart';
import '../providers/food_search_provider.dart';
import '../models/food_item.dart';
import '../widgets/food_item_card.dart';
import 'add_meal_screen.dart';

class FoodSearchScreen extends StatefulWidget {
  const FoodSearchScreen({super.key});

  @override
  State<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends State<FoodSearchScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FoodSearchProvider(
        context.read(),
      ),
      child: _FoodSearchBody(searchController: _searchController),
    );
  }
}

class _FoodSearchBody extends StatelessWidget {
  final TextEditingController searchController;
  const _FoodSearchBody({required this.searchController});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FoodSearchProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(context, provider),
            Expanded(child: _buildContent(context, provider)),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, FoodSearchProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Search Foods 🔍',
            style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5),
          ),
          const SizedBox(height: 4),
          const Text(
            'Powered by USDA FoodData Central',
            style: TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: searchController,
            autofocus: false,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
            decoration: InputDecoration(
              hintText: 'Search chicken, rice, whey...',
              prefixIcon:
                  const Icon(Icons.search_rounded, color: AppColors.textMuted),
              suffixIcon: searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded,
                          color: AppColors.textMuted),
                      onPressed: () {
                        searchController.clear();
                        provider.clear();
                      },
                    )
                  : null,
            ),
            onChanged: (q) => provider.searchFood(q),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, FoodSearchProvider provider) {
    switch (provider.state) {
      case SearchState.idle:
        return _buildIdleState();
      case SearchState.loading:
        return _buildLoadingState();
      case SearchState.success:
        return _buildResults(context, provider.results);
      case SearchState.empty:
        return _buildEmptyState();
      case SearchState.error:
        return _buildErrorState(provider.errorMessage, provider.results);
    }
  }

  Widget _buildIdleState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🥗', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          const Text(
            'Search any food',
            style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Text(
            'Chicken breast, oatmeal, banana...',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                '🍗 Chicken',
                '🍚 Rice',
                '🥚 Eggs',
                '🍌 Banana',
                '🥦 Broccoli',
                '🐟 Salmon'
              ].map((s) => _QuickChip(label: s)).toList(),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      itemCount: 6,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Shimmer.fromColors(
          baseColor: AppColors.surface,
          highlightColor: AppColors.surfaceVariant,
          child: Container(
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context, List<FoodItem> results) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text(
            '${results.length} results found',
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingM, vertical: 8),
            itemCount: results.length,
            itemBuilder: (context, i) {
              return FoodItemCard(
                food: results[i],
                onAdd: () => _showAddOptions(context, results[i]),
              ).animate().fadeIn(
                  delay: Duration(milliseconds: i * 40), duration: 300.ms);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('🤔', style: TextStyle(fontSize: 56)),
          SizedBox(height: 16),
          Text('No results found',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600)),
          SizedBox(height: 8),
          Text(
            'Try a different search term\nor check your spelling',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildErrorState(String message, List<FoodItem> fallback) {
    return Column(
      children: [
        if (message.isNotEmpty)
          Container(
            margin: const EdgeInsets.all(AppSizes.paddingM),
            padding: const EdgeInsets.all(AppSizes.paddingM),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
              border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
            ),
            child: Text(
              message,
              style: const TextStyle(color: Colors.redAccent, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ),
        if (fallback.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Showing local results:',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              itemCount: fallback.length,
              itemBuilder: (context, i) => FoodItemCard(
                food: fallback[i],
                onAdd: () => _showAddOptions(context, fallback[i]),
              ),
            ),
          ),
        ],
        if (fallback.isEmpty)
          const Expanded(
            child: Center(
              child: Text('No local results either.',
                  style: TextStyle(color: AppColors.textSecondary)),
            ),
          ),
      ],
    );
  }

  void _showAddOptions(BuildContext context, FoodItem food) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddMealScreen(preselectedFood: food),
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  final String label;
  const _QuickChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Text(label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
    );
  }
}
