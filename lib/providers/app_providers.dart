// lib/providers/app_provider.dart
import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';
import '../models/food_item.dart';
import '../models/workout_model.dart';
import '../services/local_storage_service.dart';

class AppProvider extends ChangeNotifier {
  final LocalStorageService _storage;

  UserProfile? _userProfile;
  List<MealEntry> _todaysMeals = [];
  List<WorkoutSession> _todaysWorkouts = [];
  int _waterIntake = 0;
  final DateTime _selectedDate = DateTime.now();

  AppProvider(this._storage) {
    _loadData();
  }

  // ─── GETTERS ────────────────────────────────────────────────────────────

  UserProfile? get userProfile => _userProfile;
  List<MealEntry> get todaysMeals => _todaysMeals;
  List<WorkoutSession> get todaysWorkouts => _todaysWorkouts;
  int get waterIntake => _waterIntake;
  DateTime get selectedDate => _selectedDate;
  bool get hasProfile => _userProfile != null;

  double get todayCalories =>
      _todaysMeals.fold(0, (sum, e) => sum + e.adjustedCalories);
  double get todayProtein =>
      _todaysMeals.fold(0, (sum, e) => sum + e.adjustedProtein);
  double get todayCarbs =>
      _todaysMeals.fold(0, (sum, e) => sum + e.adjustedCarbs);
  double get todayFat => _todaysMeals.fold(0, (sum, e) => sum + e.adjustedFat);

  double get calorieGoal => _userProfile?.dailyCalorieGoal.toDouble() ?? 2000;
  double get remainingCalories =>
      (calorieGoal - todayCalories).clamp(0, calorieGoal);
  double get calorieProgress => (todayCalories / calorieGoal).clamp(0, 1);

  int get waterGoal => _userProfile?.dailyWaterGoal ?? 2500;
  double get waterProgress => (waterIntake / waterGoal).clamp(0, 1);

  double get totalCaloriesBurned =>
      _todaysWorkouts.fold(0, (sum, w) => sum + w.caloriesBurned);

  List<MealEntry> getMealsByType(String type) =>
      _todaysMeals.where((e) => e.mealType == type).toList();

  Map<String, double> get weeklyCalories => _storage.getWeeklyCalories();

  List<FoodItem> get favorites => _storage.getFavorites();

  int get streak => _userProfile?.currentStreak ?? 0;

  // ─── ACTIONS ────────────────────────────────────────────────────────────

  Future<void> _loadData() async {
    _userProfile = _storage.getUserProfile();
    _todaysMeals = _storage.getMealEntries(_selectedDate);
    _todaysWorkouts = _storage.getWorkoutSessions(_selectedDate);
    _waterIntake = _storage.getWaterIntake(_selectedDate);
    notifyListeners();
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    await _storage.saveUserProfile(profile);
    _userProfile = profile;
    notifyListeners();
  }

  Future<void> addMealEntry(MealEntry entry) async {
    await _storage.addMealEntry(entry);
    _todaysMeals = _storage.getMealEntries(_selectedDate);
    await _storage.updateStreak();
    _userProfile = _storage.getUserProfile();
    notifyListeners();
  }

  Future<void> removeMealEntry(String entryId) async {
    await _storage.removeMealEntry(entryId, _selectedDate);
    _todaysMeals = _storage.getMealEntries(_selectedDate);
    notifyListeners();
  }

  Future<void> addWater(int ml) async {
    await _storage.addWater(ml, _selectedDate);
    _waterIntake = _storage.getWaterIntake(_selectedDate);
    notifyListeners();
  }

  Future<void> setWater(int ml) async {
    await _storage.setWaterIntake(ml, _selectedDate);
    _waterIntake = ml;
    notifyListeners();
  }

  Future<void> logWorkout(WorkoutSession session) async {
    await _storage.saveWorkoutSession(session);
    _todaysWorkouts = _storage.getWorkoutSessions(_selectedDate);
    notifyListeners();
  }

  Future<void> toggleFavorite(FoodItem food) async {
    await _storage.toggleFavorite(food);
    notifyListeners();
  }

  bool isFavorite(String foodId) => _storage.isFavorite(foodId);

  Future<void> refreshProfile() async {
    _userProfile = _storage.getUserProfile();
    notifyListeners();
  }
}
