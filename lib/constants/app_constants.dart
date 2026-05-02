// lib/constants/app_constants.dart
import 'package:flutter/material.dart';

class AppColors {
  // Core Dark Theme
  static const Color background = Color(0xFF0D0D0D);
  static const Color surface = Color(0xFF1A1A1A);
  static const Color surfaceVariant = Color(0xFF242424);
  static const Color card = Color(0xFF1E1E1E);

  // Accent Colors
  static const Color neonGreen = Color(0xFF00FF88);
  static const Color neonGreenDim = Color(0xFF00CC6A);
  static const Color neonBlue = Color(0xFF00D4FF);
  static const Color neonOrange = Color(0xFFFF6B35);
  static const Color neonPurple = Color(0xFFBB86FC);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9E9E9E);
  static const Color textMuted = Color(0xFF616161);

  // Macros
  static const Color proteinColor = Color(0xFF00D4FF);
  static const Color carbsColor = Color(0xFFFFD166);
  static const Color fatColor = Color(0xFFFF6B6B);
  static const Color calorieColor = Color(0xFF00FF88);

  // Gradient
  static const LinearGradient neonGradient = LinearGradient(
    colors: [Color(0xFF00FF88), Color(0xFF00D4FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF1A1A1A), Color(0xFF0D0D0D)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class AppStrings {
  static const String appName = 'Storiva Fit';
  static const String tagline = 'Fuel Your Beast';

  // Meals
  static const String breakfast = 'Breakfast';
  static const String lunch = 'Lunch';
  static const String dinner = 'Dinner';
  static const String snacks = 'Snacks';

  // Goals
  static const String cutting = 'Cutting';
  static const String bulking = 'Bulking';
  static const String maintenance = 'Maintenance';

  // USDA API
  static const String usdaApiKey = 'DEMO_KEY'; // Replace with your USDA key
  static const String usdaBaseUrl = 'https://api.nal.usda.gov/fdc/v1';
}

class AppSizes {
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;

  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;
  static const double radiusXXL = 32.0;
}
