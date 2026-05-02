// lib/screens/onboarding_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../models/user_profile.dart';
import '../providers/app_provider.dart';
import 'main_screen.dart';

class OnboardingScreen extends StatefulWidget {
  /// isEditing = true  →  Profile update mode (from Profile screen)
  /// isEditing = false →  First time setup
  final bool isEditing;

  const OnboardingScreen({super.key, this.isEditing = false});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isLoading = false;

  // Form controllers
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  String _selectedGoal = 'maintenance';

  final List<Map<String, dynamic>> _goals = [
    {
      'key': 'cutting',
      'label': 'Cutting',
      'desc': 'Lose fat, preserve muscle',
      'icon': '🔥',
    },
    {
      'key': 'maintenance',
      'label': 'Maintenance',
      'desc': 'Stay lean and fit',
      'icon': '⚖️',
    },
    {
      'key': 'bulking',
      'label': 'Bulking',
      'desc': 'Build muscle and mass',
      'icon': '💪',
    },
  ];

  @override
  void initState() {
    super.initState();
    // If editing, pre-fill existing profile values
    if (widget.isEditing) {
      final profile = context.read<AppProvider>().userProfile;
      if (profile != null) {
        _nameController.text = profile.name;
        _ageController.text = profile.age.toString();
        _heightController.text = profile.height.toString();
        _weightController.text = profile.weight.toString();
        _selectedGoal = profile.goal;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  Future<void> _saveProfile() async {
    final age = int.tryParse(_ageController.text) ?? 25;
    final height = double.tryParse(_heightController.text) ?? 170;
    final weight = double.tryParse(_weightController.text) ?? 70;

    // Recalculate calorie goal
    final bmr = (10 * weight) + (6.25 * height) - (5 * age) + 5;
    final tdee = bmr * 1.55;

    double calMultiplier = 1.0;
    if (_selectedGoal == 'cutting') calMultiplier = 0.8;
    if (_selectedGoal == 'bulking') calMultiplier = 1.15;

    final existingProfile = context.read<AppProvider>().userProfile;

    final profile = UserProfile(
      name: _nameController.text.trim().isEmpty
          ? 'Athlete'
          : _nameController.text.trim(),
      age: age,
      height: height,
      weight: weight,
      goal: _selectedGoal,
      dailyCalorieGoal: (tdee * calMultiplier).round(),
      // Keep existing values if editing
      dailyWaterGoal: existingProfile?.dailyWaterGoal ?? 2500,
      createdAt: existingProfile?.createdAt ?? DateTime.now(),
      currentStreak: existingProfile?.currentStreak ?? 0,
      lastActiveDate: existingProfile?.lastActiveDate,
    );

    setState(() => _isLoading = true);

    if (mounted) {
      await context.read<AppProvider>().saveUserProfile(profile);

      if (mounted) {
        if (widget.isEditing) {
          // Go back to profile screen with success message
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('✅ Profile updated successfully!'),
              backgroundColor: AppColors.neonGreen,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          );
        } else {
          // Fresh start — go to main screen
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const MainScreen()),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: [
                  // Skip welcome page in edit mode, go straight to profile
                  if (!widget.isEditing) _buildWelcomePage(),
                  _buildProfilePage(),
                  _buildGoalPage(),
                ],
              ),
            ),
            _buildNavButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    // In edit mode, only 2 pages (profile + goal)
    final totalPages = widget.isEditing ? 2 : 3;
    return Padding(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      child: Row(
        children: [
          ShaderMask(
            shaderCallback: (bounds) =>
                AppColors.neonGradient.createShader(bounds),
            child: Text(
              widget.isEditing ? 'Update Profile' : AppStrings.appName,
              style: GoogleFonts.spaceGrotesk(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white),
            ),
          ),
          const Spacer(),
          Row(
            children: List.generate(
              totalPages,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: _currentPage == i ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: _currentPage == i
                      ? AppColors.neonGreen
                      : AppColors.textMuted,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomePage() {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),
          Text(
            'Welcome to\nStoriva Fit 🏋️',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 38,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              height: 1.1,
              letterSpacing: -1.5,
            ),
          ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.2),
          const SizedBox(height: 16),
          Text(
            'Your premium fitness companion. Track calories, crush workouts, and dominate your goals.',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 16,
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ).animate().fadeIn(delay: 200.ms, duration: 600.ms),
          const SizedBox(height: 48),
          ...[
            ('🔥', 'Smart Calorie Tracking', 'Track meals with real food data'),
            ('💪', 'Workout Logger', 'Log exercises & calories burned'),
            ('📊', 'Progress Analytics', 'Weekly charts & insights'),
            ('💧', 'Hydration Tracker', 'Stay hydrated, stay strong'),
          ].asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value;
            return _buildFeatureRow(item.$1, item.$2, item.$3, delay: i * 100);
          }),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(String emoji, String title, String subtitle,
      {int delay = 0}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.paddingM),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
              border: Border.all(color: AppColors.surfaceVariant),
            ),
            child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 22))),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 15)),
              Text(subtitle,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 13)),
            ],
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: 400 + delay), duration: 500.ms)
        .slideX(begin: 0.2);
  }

  Widget _buildProfilePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.isEditing
                ? 'Update your\ndetails 📝'
                : 'Tell us about\nyourself 👤',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              height: 1.2,
              letterSpacing: -1,
            ),
          ).animate().fadeIn(duration: 400.ms),
          const SizedBox(height: 8),
          const Text(
            'This helps us calculate your personalized calorie goal.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ).animate().fadeIn(delay: 100.ms),
          const SizedBox(height: 32),
          _buildInput('Your Name', 'e.g. Ahmed Khan', _nameController,
              icon: Icons.person_outline),
          const SizedBox(height: 16),
          _buildInput('Age', 'e.g. 25', _ageController,
              icon: Icons.cake_outlined, isNumber: true),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildInput('Height (cm)', 'e.g. 175', _heightController,
                    icon: Icons.height, isNumber: true),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInput('Weight (kg)', 'e.g. 75', _weightController,
                    icon: Icons.monitor_weight_outlined, isNumber: true),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInput(String label, String hint, TextEditingController ctrl,
      {IconData? icon, bool isNumber = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: icon != null
                ? Icon(icon, color: AppColors.textMuted, size: 20)
                : null,
          ),
        ),
      ],
    );
  }

  Widget _buildGoalPage() {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.isEditing
                ? 'Update your\nfitness goal 🎯'
                : 'What\'s your\nfitness goal? 🎯',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              height: 1.2,
              letterSpacing: -1,
            ),
          ).animate().fadeIn(duration: 400.ms),
          const SizedBox(height: 8),
          const Text(
            'We\'ll tailor your calorie targets accordingly.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 32),
          ..._goals.asMap().entries.map((entry) {
            final i = entry.key;
            final goal = entry.value;
            final isSelected = _selectedGoal == goal['key'];
            return GestureDetector(
              onTap: () => setState(() => _selectedGoal = goal['key']),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(AppSizes.paddingM),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.neonGreen.withValues(alpha: 0.15)
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radiusL),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.neonGreen
                        : AppColors.surfaceVariant,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Text(goal['icon'], style: const TextStyle(fontSize: 36)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            goal['label'],
                            style: TextStyle(
                              color: isSelected
                                  ? AppColors.neonGreen
                                  : AppColors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            goal['desc'],
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      const Icon(Icons.check_circle,
                          color: AppColors.neonGreen, size: 24),
                  ],
                ),
              ),
            )
                .animate()
                .fadeIn(
                    delay: Duration(milliseconds: i * 100), duration: 400.ms)
                .slideX(begin: 0.2);
          }),
        ],
      ),
    );
  }

  Widget _buildNavButtons() {
    // In edit mode: page 0 = profile, page 1 = goal
    final isLastPage = widget.isEditing ? _currentPage == 1 : _currentPage == 2;

    return Padding(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      child: Row(
        children: [
          if (_currentPage > 0)
            GestureDetector(
              onTap: _prevPage,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  border: Border.all(color: AppColors.surfaceVariant),
                ),
                child: const Icon(Icons.arrow_back_rounded,
                    color: AppColors.textPrimary),
              ),
            ),
          if (_currentPage > 0) const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed:
                    _isLoading ? null : (isLastPage ? _saveProfile : _nextPage),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation(AppColors.background),
                        ),
                      )
                    : Text(
                        isLastPage
                            ? (widget.isEditing
                                ? 'Save Changes ✅'
                                : 'Start My Journey 🚀')
                            : 'Continue',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
