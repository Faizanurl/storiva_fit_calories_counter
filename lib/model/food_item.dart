// lib/models/food_item.dart

class FoodItem {
  final String id;
  final String name;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final double servingSize;
  final String servingUnit;
  final String? category;
  final String? imageUrl;
  bool isFavorite;

  FoodItem({
    required this.id,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.fiber = 0,
    this.servingSize = 100,
    this.servingUnit = 'g',
    this.category,
    this.imageUrl,
    this.isFavorite = false,
  });

  FoodItem copyWith({
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
    double? servingSize,
    bool? isFavorite,
  }) {
    return FoodItem(
      id: id,
      name: name,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      fiber: fiber,
      servingSize: servingSize ?? this.servingSize,
      servingUnit: servingUnit,
      category: category,
      imageUrl: imageUrl,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'fiber': fiber,
      'servingSize': servingSize,
      'servingUnit': servingUnit,
      'category': category,
      'imageUrl': imageUrl,
      'isFavorite': isFavorite ? 1 : 0,
    };
  }

  factory FoodItem.fromMap(Map<String, dynamic> map) {
    return FoodItem(
      id: map['id']?.toString() ?? '',
      name: map['name'] ?? '',
      calories: (map['calories'] ?? 0).toDouble(),
      protein: (map['protein'] ?? 0).toDouble(),
      carbs: (map['carbs'] ?? 0).toDouble(),
      fat: (map['fat'] ?? 0).toDouble(),
      fiber: (map['fiber'] ?? 0).toDouble(),
      servingSize: (map['servingSize'] ?? 100).toDouble(),
      servingUnit: map['servingUnit'] ?? 'g',
      category: map['category'],
      imageUrl: map['imageUrl'],
      isFavorite: (map['isFavorite'] ?? 0) == 1,
    );
  }

  /// Parse from USDA FoodData Central API response
  factory FoodItem.fromUsdaJson(Map<String, dynamic> json) {
    double cal = 0, prot = 0, carb = 0, fatVal = 0, fib = 0;

    final nutrients = json['foodNutrients'] as List? ?? [];
    for (final n in nutrients) {
      final id = n['nutrientId'] ?? n['nutrient']?['id'];
      final value = (n['value'] ?? n['amount'] ?? 0).toDouble();
      switch (id) {
        case 1008:
          cal = value;
          break; // Energy (kcal)
        case 1003:
          prot = value;
          break; // Protein
        case 1005:
          carb = value;
          break; // Carbs
        case 1004:
          fatVal = value;
          break; // Total fat
        case 1079:
          fib = value;
          break; // Fiber
      }
    }

    return FoodItem(
      id: json['fdcId']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: json['description'] ?? 'Unknown Food',
      calories: cal,
      protein: prot,
      carbs: carb,
      fat: fatVal,
      fiber: fib,
      servingSize: 100,
      servingUnit: 'g',
      category: json['foodCategory'] ?? json['brandOwner'],
    );
  }

  String get macroSummary =>
      'P: ${protein.toStringAsFixed(1)}g | C: ${carbs.toStringAsFixed(1)}g | F: ${fat.toStringAsFixed(1)}g';
}

// For adding food to a meal with custom serving size
class MealEntry {
  final String id;
  final FoodItem foodItem;
  final double quantity; // grams
  final String mealType; // breakfast, lunch, dinner, snacks
  final DateTime addedAt;

  MealEntry({
    required this.id,
    required this.foodItem,
    required this.quantity,
    required this.mealType,
    required this.addedAt,
  });

  double get adjustedCalories => foodItem.calories * quantity / 100;
  double get adjustedProtein => foodItem.protein * quantity / 100;
  double get adjustedCarbs => foodItem.carbs * quantity / 100;
  double get adjustedFat => foodItem.fat * quantity / 100;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'quantity': quantity,
      'mealType': mealType,
      'addedAt': addedAt.toIso8601String(),
      ...foodItem.toMap(),
    };
  }

  factory MealEntry.fromMap(Map<String, dynamic> map) {
    return MealEntry(
      id: map['id'] ?? '',
      foodItem: FoodItem.fromMap(map),
      quantity: (map['quantity'] ?? 100).toDouble(),
      mealType: map['mealType'] ?? 'snacks',
      addedAt:
          DateTime.parse(map['addedAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}
