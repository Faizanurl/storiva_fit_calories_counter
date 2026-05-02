// lib/screens/workout_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../constants/app_constants.dart';
import '../models/workout_model.dart';
import '../providers/app_provider.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  String? _selectedCategory;
  final Set<String> _selectedExercises = {};
  final _durationController = TextEditingController(text: '45');

  // Muscle group icon + colors matching screenshot
  final List<_WorkoutCategory> _workoutCategories = const [
    _WorkoutCategory('Chest',  '💪', AppColors.neonGreen,   Icons.fitness_center_rounded,  'Chest'),
    _WorkoutCategory('Back',   '🏋️', AppColors.neonOrange,  Icons.accessibility_new_rounded, 'Back'),
    _WorkoutCategory('Legs',   '🦵', AppColors.carbsColor,  Icons.directions_run_rounded,  'Legs'),
    _WorkoutCategory('Arms',   '💪', AppColors.neonPurple,  Icons.sports_handball_rounded, 'Arms'),
    _WorkoutCategory('Cardio', '🏃', AppColors.fatColor,    Icons.directions_run_rounded,  'Cardio'),
    _WorkoutCategory('Core',   '🔥', AppColors.neonOrange,  Icons.sports_martial_arts_rounded, 'Core'),
  ];

  @override
  void dispose() {
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(provider),
            Expanded(
              child: _selectedCategory == null
                  ? _buildCategoryGrid()
                  : _buildExerciseList(),
            ),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════
  // HEADER
  // ══════════════════════════════════════════════
  Widget _buildHeader(AppProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text(
              'Workout 🏋️',
              style: GoogleFonts.spaceGrotesk(
                color: AppColors.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const Spacer(),
            if (provider.totalCaloriesBurned > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.neonOrange.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.neonOrange.withOpacity(0.4)),
                ),
                child: Row(children: [
                  const Text('🔥', style: TextStyle(fontSize: 13)),
                  const SizedBox(width: 4),
                  Text('${provider.totalCaloriesBurned.toInt()} burned',
                      style: const TextStyle(
                          color: AppColors.neonOrange, fontSize: 12, fontWeight: FontWeight.w600)),
                ]),
              ),
          ]),
          const SizedBox(height: 2),
          const Text('Train by muscle group',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          // Today's logged workouts
          if (provider.todaysWorkouts.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 64,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: provider.todaysWorkouts.map((w) {
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSizes.radiusM),
                      border: Border.all(color: AppColors.neonGreen.withOpacity(0.3)),
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(w.name,
                          style: const TextStyle(
                              color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600)),
                      Text('${w.durationMinutes}min • ${w.caloriesBurned.toInt()} kcal',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)),
                    ]),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════
  // WORKOUT CATEGORY GRID — like screenshot
  // ══════════════════════════════════════════════
  Widget _buildCategoryGrid() {
    final cats = PredefinedWorkouts.categories.entries.toList();

    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.1,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: cats.length,
      itemBuilder: (context, i) {
        final entry = cats[i];
        final wCat = _workoutCategories[i % _workoutCategories.length];
        return _buildWorkoutCard(
          name: entry.key,
          exercises: entry.value,
          wCat: wCat,
          index: i,
        );
      },
    );
  }

  Widget _buildWorkoutCard({
    required String name,
    required List<WorkoutExercise> exercises,
    required _WorkoutCategory wCat,
    required int index,
  }) {
    // Split "Chest 💪" into parts
    final nameParts = name.split(' ');
    final nameOnly = nameParts.first;
    final emoji = nameParts.length > 1 ? nameParts.last : wCat.emoji;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() => _selectedCategory = name);
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusL),
          border: Border.all(color: wCat.color.withOpacity(0.25)),
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            // ── Background faint muscle icon ──
            Positioned(
              right: -15,
              bottom: -15,
              child: Opacity(
                opacity: 0.07,
                child: Icon(wCat.iconData, color: wCat.color, size: 100),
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
                      wCat.color.withOpacity(0.08),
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
                  // Icon badge top-left
                  Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(
                      color: wCat.color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: wCat.color.withOpacity(0.3)),
                    ),
                    child: Center(
                      child: Icon(wCat.iconData, color: wCat.color, size: 20),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    nameOnly,
                    style: TextStyle(
                      color: wCat.color,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${exercises.length} exercises',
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
  // EXERCISE LIST
  // ══════════════════════════════════════════════
  Widget _buildExerciseList() {
    final exercises = PredefinedWorkouts.categories[_selectedCategory]!;
    final catIndex = PredefinedWorkouts.categories.keys.toList().indexOf(_selectedCategory!);
    final wCat = _workoutCategories[catIndex % _workoutCategories.length];

    return Column(children: [
      // Back header
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Row(children: [
          GestureDetector(
            onTap: () => setState(() {
              _selectedCategory = null;
              _selectedExercises.clear();
            }),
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
          Text(_selectedCategory!,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
        ]),
      ),
      Expanded(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: exercises.length,
          itemBuilder: (context, i) {
            final ex = exercises[i];
            final isSelected = _selectedExercises.contains(ex.id);
            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() {
                  if (isSelected) _selectedExercises.remove(ex.id);
                  else _selectedExercises.add(ex.id);
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(AppSizes.paddingM),
                decoration: BoxDecoration(
                  color: isSelected ? wCat.color.withOpacity(0.12) : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  border: Border.all(
                    color: isSelected ? wCat.color : AppColors.surfaceVariant,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: isSelected ? wCat.color.withOpacity(0.2) : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppSizes.radiusS),
                    ),
                    child: Icon(
                      isSelected ? Icons.check_rounded : Icons.fitness_center_rounded,
                      color: isSelected ? wCat.color : AppColors.textMuted,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(ex.name,
                        style: TextStyle(
                            color: isSelected ? AppColors.textPrimary : AppColors.textPrimary,
                            fontWeight: FontWeight.w600, fontSize: 15)),
                    Text('~${ex.caloriesPerMinute.toStringAsFixed(1)} kcal/min • ${ex.difficulty}',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                  ])),
                  if (isSelected)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: wCat.color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('Selected',
                          style: TextStyle(color: wCat.color, fontSize: 10, fontWeight: FontWeight.w700)),
                    ),
                ]),
              ).animate().fadeIn(delay: Duration(milliseconds: i * 50), duration: 300.ms),
            );
          },
        ),
      ),
      if (_selectedExercises.isNotEmpty)
        _buildLogButton(exercises, wCat),
    ]);
  }

  // ══════════════════════════════════════════════
  // LOG WORKOUT BUTTON
  // ══════════════════════════════════════════════
  Widget _buildLogButton(List<WorkoutExercise> allExercises, _WorkoutCategory wCat) {
    final selected = allExercises.where((e) => _selectedExercises.contains(e.id)).toList();
    final duration = int.tryParse(_durationController.text) ?? 45;
    final avgCalPerMin = selected.fold<double>(0, (s, e) => s + e.caloriesPerMinute) / selected.length;
    final totalCal = avgCalPerMin * duration;

    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.surfaceVariant)),
      ),
      child: Row(children: [
        // Duration input
        Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Duration', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
          Row(children: [
            SizedBox(
              width: 52,
              child: TextField(
                controller: _durationController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: AppColors.neonGreen, fontSize: 20, fontWeight: FontWeight.w800),
                decoration: const InputDecoration(contentPadding: EdgeInsets.zero, border: InputBorder.none),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const Text('min', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ]),
        ]),
        const SizedBox(width: 12),
        // Calories burned
        Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Est. Burned', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
          Text('${totalCal.toInt()} kcal',
              style: const TextStyle(color: AppColors.neonOrange, fontSize: 20, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _logWorkout(selected, duration, totalCal),
            icon: const Icon(Icons.play_arrow_rounded, size: 20),
            label: Text('Log ${selected.length} Exercise${selected.length > 1 ? 's' : ''}'),
            style: ElevatedButton.styleFrom(
              backgroundColor: wCat.color,
              foregroundColor: AppColors.background,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ]),
    );
  }

  Future<void> _logWorkout(
      List<WorkoutExercise> exercises, int duration, double calories) async {
    final session = WorkoutSession(
      id: const Uuid().v4(),
      name: exercises.length == 1 ? exercises.first.name : '${exercises.length} Exercises',
      muscleGroup: _selectedCategory?.split(' ').first ?? '',
      durationMinutes: duration,
      caloriesBurned: calories,
      date: DateTime.now(),
      exercises: exercises.map((e) => e.name).toList(),
    );
    await context.read<AppProvider>().logWorkout(session);
    if (mounted) {
      setState(() {
        _selectedCategory = null;
        _selectedExercises.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Workout logged! ${calories.toInt()} kcal burned 🔥'),
        backgroundColor: AppColors.neonOrange,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    }
  }
}

class _WorkoutCategory {
  final String name;
  final String emoji;
  final Color color;
  final IconData iconData;
  final String muscleGroup;
  const _WorkoutCategory(this.name, this.emoji, this.color, this.iconData, this.muscleGroup);
}