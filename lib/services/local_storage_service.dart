// lib/services/local_storage_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import '../models/food_item.dart';
import '../models/workout_model.dart';

class LocalStorageService {
  static LocalStorageService? _instance;
  late SharedPreferences _prefs;

  // Storage keys
  static const String _profileKey = 'user_profile';
  static const String _mealsPrefix = 'meals_';
  static const String _workoutsPrefix = 'workouts_';
  static const String _waterPrefix = 'water_';
  static const String _favoritesKey = 'favorites';

  static Future<LocalStorageService> getInstance() async {
    if (_instance == null) {
      _instance = LocalStorageService();
      _instance!._prefs = await SharedPreferences.getInstance();
    }
    return _instance!;
  }

  // ─── USER PROFILE ──────────────────────────────────────────────────────

  Future<void> saveUserProfile(UserProfile profile) async {
    final json = jsonEncode(profile.toMap());
    await _prefs.setString(_profileKey, json);
  }

  UserProfile? getUserProfile() {
    final json = _prefs.getString(_profileKey);
    if (json == null) return null;
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return UserProfile.fromMap(map);
    } catch (_) {
      return null;
    }
  }

  bool get hasProfile => _prefs.containsKey(_profileKey);

  // ─── MEAL ENTRIES ──────────────────────────────────────────────────────

  String _mealsKey(DateTime date) => '$_mealsPrefix${_dateString(date)}';

  Future<void> saveMealEntries(List<MealEntry> entries, DateTime date) async {
    final list = entries.map((e) => e.toMap()).toList();
    await _prefs.setString(_mealsKey(date), jsonEncode(list));
  }

  List<MealEntry> getMealEntries(DateTime date) {
    final json = _prefs.getString(_mealsKey(date));
    if (json == null) return [];
    try {
      final list = jsonDecode(json) as List;
      return list
          .map((m) => MealEntry.fromMap(m as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> addMealEntry(MealEntry entry) async {
    final entries = getMealEntries(entry.addedAt);
    entries.add(entry);
    await saveMealEntries(entries, entry.addedAt);
  }

  Future<void> removeMealEntry(String entryId, DateTime date) async {
    final entries = getMealEntries(date);
    entries.removeWhere((e) => e.id == entryId);
    await saveMealEntries(entries, date);
  }

  // ─── WATER TRACKER ──────────────────────────────────────────────────────

  String _waterKey(DateTime date) => '$_waterPrefix${_dateString(date)}';

  int getWaterIntake(DateTime date) {
    return _prefs.getInt(_waterKey(date)) ?? 0;
  }

  Future<void> setWaterIntake(int ml, DateTime date) async {
    await _prefs.setInt(_waterKey(date), ml);
  }

  Future<void> addWater(int ml, DateTime date) async {
    final current = getWaterIntake(date);
    await setWaterIntake(current + ml, date);
  }

  // ─── WORKOUT SESSIONS ──────────────────────────────────────────────────

  String _workoutsKey(DateTime date) => '$_workoutsPrefix${_dateString(date)}';

  Future<void> saveWorkoutSession(WorkoutSession session) async {
    final sessions = getWorkoutSessions(session.date);
    sessions.add(session);
    final list = sessions.map((s) => s.toMap()).toList();
    await _prefs.setString(_workoutsKey(session.date), jsonEncode(list));
  }

  List<WorkoutSession> getWorkoutSessions(DateTime date) {
    final json = _prefs.getString(_workoutsKey(date));
    if (json == null) return [];
    try {
      final list = jsonDecode(json) as List;
      return list
          .map((s) => WorkoutSession.fromMap(s as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  // ─── FAVORITES ──────────────────────────────────────────────────────────

  List<FoodItem> getFavorites() {
    final json = _prefs.getString(_favoritesKey);
    if (json == null) return [];
    try {
      final list = jsonDecode(json) as List;
      return list
          .map((f) => FoodItem.fromMap(f as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> toggleFavorite(FoodItem food) async {
    final favs = getFavorites();
    final idx = favs.indexWhere((f) => f.id == food.id);
    if (idx >= 0) {
      favs.removeAt(idx);
    } else {
      favs.add(food.copyWith(isFavorite: true));
    }
    await _prefs.setString(
        _favoritesKey, jsonEncode(favs.map((f) => f.toMap()).toList()));
  }

  bool isFavorite(String foodId) {
    return getFavorites().any((f) => f.id == foodId);
  }

  // ─── WEEKLY DATA ────────────────────────────────────────────────────────

  /// Returns calories consumed for the last 7 days
  Map<String, double> getWeeklyCalories() {
    final result = <String, double>{};
    for (int i = 6; i >= 0; i--) {
      final date = DateTime.now().subtract(Duration(days: i));
      final entries = getMealEntries(date);
      final total =
          entries.fold<double>(0, (sum, e) => sum + e.adjustedCalories);
      result[_dateString(date)] = total;
    }
    return result;
  }

  // ─── STREAK ─────────────────────────────────────────────────────────────

  Future<void> updateStreak() async {
    final profile = getUserProfile();
    if (profile == null) return;

    final today = DateTime.now();
    final todayStr = _dateString(today);
    final lastStr = profile.lastActiveDate != null
        ? _dateString(profile.lastActiveDate!)
        : '';

    if (lastStr == todayStr) return; // Already updated today

    final yesterday = today.subtract(const Duration(days: 1));
    final yesterdayStr = _dateString(yesterday);

    if (lastStr == yesterdayStr) {
      profile.currentStreak += 1;
    } else if (lastStr != todayStr) {
      profile.currentStreak = 1;
    }

    profile.lastActiveDate = today;
    await saveUserProfile(profile);
  }

  // ─── HELPERS ────────────────────────────────────────────────────────────

  String _dateString(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
