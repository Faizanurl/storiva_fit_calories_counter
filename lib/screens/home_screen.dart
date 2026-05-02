// lib/screens/home_screen.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../providers/app_provider.dart';
import '../widgets/macro_chip.dart';
import '../widgets/meal_section_card.dart';
import '../widgets/water_tracker_widget.dart';
import 'add_meal_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final profile = provider.userProfile;
        return Scaffold(
          backgroundColor: AppColors.background,
          body: CustomScrollView(
            slivers: [
              _buildAppBar(context, profile?.name ?? 'Athlete', provider),
              SliverPadding(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildCalorieCard(provider),
                    const SizedBox(height: 16),
                    _buildMacroRow(provider),
                    const SizedBox(height: 16),
                    _buildWeeklyChart(provider),
                    const SizedBox(height: 16),
                    WaterTrackerWidget(provider: provider),
                    const SizedBox(height: 16),
                    _buildMealsSection(context, provider),
                    const SizedBox(height: 100),
                  ]),
                ),
              ),
            ],
          ),
          floatingActionButton: _buildFab(context),
        );
      },
    );
  }

  Widget _buildAppBar(BuildContext context, String name, AppProvider provider) {
    return SliverAppBar(
      expandedHeight: 80,
      floating: true,
      backgroundColor: AppColors.background,
      flexibleSpace: FlexibleSpaceBar(
        background: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingM, vertical: 8),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Good ${_greeting()}! 👋',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                    Text(
                      name,
                      style: GoogleFonts.spaceGrotesk(
                        color: AppColors.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                if (provider.streak > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.orange.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      children: [
                        const Text('🔥', style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 4),
                        Text(
                          '${provider.streak} day streak',
                          style: const TextStyle(
                              color: Colors.orange,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCalorieCard(AppProvider provider) {
    final consumed = provider.todayCalories;
    final goal = provider.calorieGoal;
    final remaining = provider.remainingCalories;
    final burned = provider.totalCaloriesBurned;
    final progress = provider.calorieProgress;

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.neonGreen.withValues(alpha: 0.15),
            AppColors.neonBlue.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusXL),
        border: Border.all(
            color: AppColors.neonGreen.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircularPercentIndicator(
                radius: 60,
                lineWidth: 10,
                percent: progress,
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      consumed.toInt().toString(),
                      style: GoogleFonts.spaceGrotesk(
                        color: AppColors.neonGreen,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text('kcal',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 11)),
                  ],
                ),
                progressColor: AppColors.neonGreen,
                backgroundColor: AppColors.surfaceVariant,
                circularStrokeCap: CircularStrokeCap.round,
                animation: true,
                animationDuration: 800,
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Daily Goal',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                    Text(
                      '${goal.toInt()} kcal',
                      style: GoogleFonts.spaceGrotesk(
                          color: AppColors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    _statRow('🍽️', 'Consumed', '${consumed.toInt()} kcal',
                        AppColors.calorieColor),
                    const SizedBox(height: 6),
                    _statRow('🎯', 'Remaining', '${remaining.toInt()} kcal',
                        AppColors.neonGreen),
                    const SizedBox(height: 6),
                    if (burned > 0)
                      _statRow('🔥', 'Burned', '${burned.toInt()} kcal',
                          AppColors.neonOrange),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1);
  }

  Widget _statRow(String emoji, String label, String value, Color color) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 13)),
        const SizedBox(width: 6),
        Text(label,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        const Spacer(),
        Text(value,
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildMacroRow(AppProvider provider) {
    return Row(
      children: [
        Expanded(
            child: MacroChip(
                label: 'Protein',
                value: provider.todayProtein,
                unit: 'g',
                color: AppColors.proteinColor,
                emoji: '🥩')),
        const SizedBox(width: 8),
        Expanded(
            child: MacroChip(
                label: 'Carbs',
                value: provider.todayCarbs,
                unit: 'g',
                color: AppColors.carbsColor,
                emoji: '🍚')),
        const SizedBox(width: 8),
        Expanded(
            child: MacroChip(
                label: 'Fats',
                value: provider.todayFat,
                unit: 'g',
                color: AppColors.fatColor,
                emoji: '🥑')),
      ],
    ).animate().fadeIn(delay: 200.ms, duration: 400.ms);
  }

  Widget _buildWeeklyChart(AppProvider provider) {
    final weekly = provider.weeklyCalories;
    final values = weekly.values.toList();
    final keys = weekly.keys.toList();
    final goal = provider.calorieGoal;

    final bars = values.asMap().entries.map((e) {
      final isToday = e.key == values.length - 1;
      return BarChartGroupData(
        x: e.key,
        barRods: [
          BarChartRodData(
            toY: e.value.clamp(0, goal * 1.2),
            color: isToday
                ? AppColors.neonGreen
                : AppColors.neonGreen.withValues(alpha: 0.35),
            width: 24,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
        ],
      );
    }).toList();

    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Weekly Calories',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 15)),
          const SizedBox(height: 4),
          Text(
              '${DateTime.now().subtract(const Duration(days: 6)).day} - ${DateTime.now().day} this month',
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: goal * 1.2,
                barGroups: bars,
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  horizontalInterval: goal / 2,
                  getDrawingHorizontalLine: (v) => const FlLine(
                    color: AppColors.surfaceVariant,
                    strokeWidth: 1,
                    dashArray: [4, 4],
                  ),
                  drawVerticalLine: false,
                ),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= keys.length) {
                          return const SizedBox.shrink();
                        }
                        final date =
                            DateTime.now().subtract(Duration(days: 6 - idx));
                        return Text(
                          days[date.weekday - 1],
                          style: const TextStyle(
                              color: AppColors.textMuted, fontSize: 10),
                        );
                      },
                    ),
                  ),
                ),
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: goal,
                      color: AppColors.neonGreen.withValues(alpha: 0.4),
                      strokeWidth: 1.5,
                      dashArray: [6, 4],
                      label: HorizontalLineLabel(
                        show: true,
                        labelResolver: (_) => 'Goal',
                        style: const TextStyle(
                            color: AppColors.neonGreen, fontSize: 10),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms, duration: 400.ms);
  }

  Widget _buildMealsSection(BuildContext context, AppProvider provider) {
    const mealTypes = [
      ('Breakfast', '🌅', AppColors.neonOrange),
      ('Lunch', '☀️', AppColors.carbsColor),
      ('Dinner', '🌙', AppColors.neonPurple),
      ('Snacks', '🍿', AppColors.neonGreen),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Today\'s Meals',
            style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 17)),
        const SizedBox(height: 12),
        ...mealTypes.map((m) {
          final entries = provider.getMealsByType(m.$1.toLowerCase());
          final totalCal =
              entries.fold<double>(0, (s, e) => s + e.adjustedCalories);
          return MealSectionCard(
            mealType: m.$1,
            emoji: m.$2,
            color: m.$3,
            entries: entries,
            totalCalories: totalCal,
            onAdd: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddMealScreen(mealType: m.$1),
              ),
            ),
            onRemove: (id) => provider.removeMealEntry(id),
          );
        }),
      ],
    ).animate().fadeIn(delay: 400.ms, duration: 400.ms);
  }

  Widget _buildFab(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AddMealScreen()),
      ),
      backgroundColor: AppColors.neonGreen,
      foregroundColor: AppColors.background,
      icon: const Icon(Icons.add_rounded),
      label:
          const Text('Add Food', style: TextStyle(fontWeight: FontWeight.w700)),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }
}
