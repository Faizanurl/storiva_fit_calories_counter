// lib/models/user_profile.dart

class UserProfile {
  static const String boxName = 'user_profile';
  static const String key = 'profile';

  String name;
  int age;
  double height; // cm
  double weight; // kg
  String goal; // cutting, bulking, maintenance
  int dailyWaterGoal; // ml
  int dailyCalorieGoal;
  DateTime createdAt;
  int currentStreak;
  DateTime? lastActiveDate;

  UserProfile({
    required this.name,
    required this.age,
    required this.height,
    required this.weight,
    required this.goal,
    this.dailyWaterGoal = 2500,
    required this.dailyCalorieGoal,
    required this.createdAt,
    this.currentStreak = 0,
    this.lastActiveDate,
  });

  /// BMR using Mifflin-St Jeor Equation (assuming male; can be extended)
  double get bmr {
    return (10 * weight) + (6.25 * height) - (5 * age) + 5;
  }

  /// TDEE with moderate activity
  double get tdee => bmr * 1.55;

  double get bmi => weight / ((height / 100) * (height / 100));

  String get bmiCategory {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'age': age,
      'height': height,
      'weight': weight,
      'goal': goal,
      'dailyWaterGoal': dailyWaterGoal,
      'dailyCalorieGoal': dailyCalorieGoal,
      'createdAt': createdAt.toIso8601String(),
      'currentStreak': currentStreak,
      'lastActiveDate': lastActiveDate?.toIso8601String(),
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      name: map['name'] ?? '',
      age: map['age'] ?? 25,
      height: (map['height'] ?? 170).toDouble(),
      weight: (map['weight'] ?? 70).toDouble(),
      goal: map['goal'] ?? 'maintenance',
      dailyWaterGoal: map['dailyWaterGoal'] ?? 2500,
      dailyCalorieGoal: map['dailyCalorieGoal'] ?? 2000,
      createdAt:
          DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      currentStreak: map['currentStreak'] ?? 0,
      lastActiveDate: map['lastActiveDate'] != null
          ? DateTime.parse(map['lastActiveDate'])
          : null,
    );
  }
}
