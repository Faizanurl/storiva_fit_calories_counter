// lib/screens/profile_screen.dart
import 'dart:io';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../models/user_profile.dart';
import '../providers/app_provider.dart';
import '../widgets/food_item_card.dart';
import 'onboarding_screen.dart';
import 'add_meal_screen.dart';
import 'workout_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _profileImagePath;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('profile_image_path');
    if (mounted) setState(() => _profileImagePath = path);
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 400,
        maxHeight: 400,
      );
      if (picked != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('profile_image_path', picked.path);
        if (mounted) setState(() => _profileImagePath = picked.path);
      }
    } catch (_) {}
  }

  void _showImagePickerSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Profile Photo',
                  style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: _imgBtn(Icons.camera_alt_rounded, 'Camera',
                      AppColors.neonGreen,
                      () { Navigator.pop(context); _pickImage(ImageSource.camera); })),
                  const SizedBox(width: 12),
                  Expanded(child: _imgBtn(Icons.photo_library_rounded, 'Gallery',
                      AppColors.neonBlue,
                      () { Navigator.pop(context); _pickImage(ImageSource.gallery); })),
                  if (_profileImagePath != null) ...[
                    const SizedBox(width: 12),
                    Expanded(child: _imgBtn(Icons.delete_outline_rounded, 'Remove',
                        AppColors.fatColor, () async {
                      Navigator.pop(context);
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.remove('profile_image_path');
                      if (mounted) setState(() => _profileImagePath = null);
                    })),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imgBtn(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          border: Border.all(color: color.withOpacity(0.35)),
        ),
        child: Column(children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(children: [
          Text('⚠️', style: TextStyle(fontSize: 22)),
          SizedBox(width: 8),
          Text('Reset Progress', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 18)),
        ]),
        content: const Text(
          'This will delete ALL your meal logs, workout history, water records, and daily streak.\n\nYour profile info will be kept.\n\nThis cannot be undone!',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.6),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.fatColor, foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(context);
              final prefs = await SharedPreferences.getInstance();
              final profileJson = prefs.getString('user_profile');
              final imagePath = prefs.getString('profile_image_path');
              await prefs.clear();
              if (profileJson != null) await prefs.setString('user_profile', profileJson);
              if (imagePath != null) await prefs.setString('profile_image_path', imagePath);
              if (mounted) {
                await context.read<AppProvider>().refreshProfile();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: const Text('✅ All progress has been reset!'),
                  backgroundColor: AppColors.neonGreen,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ));
              }
            },
            child: const Text('Reset All', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final profile = provider.userProfile;
        if (profile == null) return const SizedBox.shrink();
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SingleChildScrollView(
            child: Column(
              children: [
                _buildHero(profile, provider),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      _buildMetricsAndMacro(profile, provider),
                      const SizedBox(height: 16),
                      _buildCalorieTargets(profile),
                      const SizedBox(height: 16),
                      _buildQuickActions(context),
                      const SizedBox(height: 16),
                      _buildMotivationBanner(profile),
                      const SizedBox(height: 16),
                      _buildSettings(context),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ══════════════════════════════════════════════
  // HERO SECTION
  // ══════════════════════════════════════════════
  Widget _buildHero(UserProfile profile, AppProvider provider) {
    return Stack(
      children: [
        Container(
          height: 230,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF111111), Color(0xFF1A1A1A)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        // Faint muscle icon background
        Positioned(
          right: -20,
          top: 20,
          child: Opacity(
            opacity: 0.05,
            child: Icon(Icons.accessibility_new_rounded,
                size: 220, color: AppColors.neonGreen),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Profile Photo ──
                    GestureDetector(
                      onTap: _showImagePickerSheet,
                      child: Stack(children: [
                        Container(
                          width: 72, height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.neonGreen, width: 2.5),
                            gradient: _profileImagePath == null ? AppColors.neonGradient : null,
                          ),
                          child: ClipOval(
                            child: _profileImagePath != null && File(_profileImagePath!).existsSync()
                                ? Image.file(File(_profileImagePath!), fit: BoxFit.cover)
                                : Center(
                                    child: Text(
                                      profile.name.isNotEmpty ? profile.name[0].toUpperCase() : 'A',
                                      style: GoogleFonts.spaceGrotesk(
                                          color: AppColors.background, fontSize: 30, fontWeight: FontWeight.w800),
                                    ),
                                  ),
                          ),
                        ),
                        Positioned(
                          bottom: 0, right: 0,
                          child: Container(
                            width: 22, height: 22,
                            decoration: const BoxDecoration(color: AppColors.neonGreen, shape: BoxShape.circle),
                            child: const Icon(Icons.camera_alt_rounded, color: AppColors.background, size: 12),
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(width: 14),
                    // ── Name & Goal ──
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(profile.name,
                              style: GoogleFonts.spaceGrotesk(
                                  color: AppColors.textPrimary, fontSize: 26,
                                  fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                          Row(children: [
                            Text(_goalEmoji(profile.goal), style: const TextStyle(fontSize: 13)),
                            const SizedBox(width: 4),
                            Text(_goalLabel(profile.goal),
                                style: const TextStyle(color: AppColors.neonGreen, fontSize: 13, fontWeight: FontWeight.w600)),
                          ]),
                          const SizedBox(height: 2),
                          GestureDetector(
                            onTap: _showImagePickerSheet,
                            child: const Text('Tap photo to change',
                                style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                          ),
                        ],
                      ),
                    ),
                    // ── Streak Badge ──
                    if (provider.streak > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.orange.withOpacity(0.4)),
                        ),
                        child: Column(children: [
                          const Text('🔥', style: TextStyle(fontSize: 20)),
                          Text('${provider.streak}',
                              style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.w800, fontSize: 18)),
                          const Text('Day Streak',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 10)),
                        ]),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                // ── Info Chips ──
                Row(
                  children: [
                    _infoChip(Icons.cake_outlined, '${profile.age}y', 'Age'),
                    const SizedBox(width: 10),
                    _infoChip(Icons.height_rounded, '${profile.height.toInt()}cm', 'Height'),
                    const SizedBox(width: 10),
                    _infoChip(Icons.monitor_weight_outlined, '${profile.weight.toStringAsFixed(1)}kg', 'Weight'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoChip(IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          border: Border.all(color: AppColors.surfaceVariant),
        ),
        child: Row(children: [
          Icon(icon, color: AppColors.textMuted, size: 15),
          const SizedBox(width: 6),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w700)),
            Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
          ]),
        ]),
      ),
    );
  }

  // ══════════════════════════════════════════════
  // KEY METRICS + MACRO SPLIT (side by side)
  // ══════════════════════════════════════════════
  Widget _buildMetricsAndMacro(UserProfile profile, AppProvider provider) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left: Key Metrics
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusL),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _sectionTitle('Key Metrics'),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _metricBox('BMI', profile.bmi.toStringAsFixed(1), profile.bmiCategory, AppColors.neonGreen)),
                const SizedBox(width: 8),
                Expanded(child: _metricBox('BMR', '${profile.bmr.toInt()}', 'kcal/day', AppColors.neonBlue)),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: _metricBox('TDEE', '${profile.tdee.toInt()}', 'kcal/day', AppColors.carbsColor)),
                const SizedBox(width: 8),
                Expanded(child: _metricBox('Goal', '${profile.dailyCalorieGoal}', 'kcal/day', AppColors.neonOrange)),
              ]),
            ]),
          ),
        ),
        const SizedBox(width: 12),
        // Right: Macro Donut
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusL),
            ),
            child: _buildMacroDonut(provider),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _metricBox(String title, String value, String sub, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
        const SizedBox(height: 3),
        Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w800)),
        Text(sub, style: const TextStyle(color: AppColors.textMuted, fontSize: 9)),
      ]),
    );
  }

  Widget _buildMacroDonut(AppProvider provider) {
    final p = provider.todayProtein;
    final c = provider.todayCarbs;
    final f = provider.todayFat;
    final total = p + c + f;
    final pPct = total > 0 ? (p / total * 100).round() : 0;
    final cPct = total > 0 ? (c / total * 100).round() : 0;
    final fPct = total > 0 ? (f / total * 100).round() : 0;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text("Today's Macro Split",
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 12)),
      const SizedBox(height: 8),
      SizedBox(
        height: 100,
        child: total == 0
            ? const Center(child: Text('No meals yet', style: TextStyle(color: AppColors.textMuted, fontSize: 11)))
            : Stack(alignment: Alignment.center, children: [
                PieChart(PieChartData(
                  sections: [
                    PieChartSectionData(value: f, color: AppColors.fatColor, title: '', radius: 35),
                    PieChartSectionData(value: p, color: AppColors.proteinColor, title: '', radius: 35),
                    PieChartSectionData(value: c, color: AppColors.carbsColor, title: '', radius: 35),
                  ],
                  sectionsSpace: 2,
                  centerSpaceRadius: 26,
                  centerSpaceColor: AppColors.surface,
                  pieTouchData: PieTouchData(enabled: false),
                )),
                Text('Total\n${total.toInt()}g',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 9, fontWeight: FontWeight.w700)),
              ]),
      ),
      const SizedBox(height: 8),
      _macroRow(AppColors.fatColor, 'Fat', '${f.toInt()}g', '($fPct%)'),
      const SizedBox(height: 3),
      _macroRow(AppColors.proteinColor, 'Protein', '${p.toInt()}g', '($pPct%)'),
      const SizedBox(height: 3),
      _macroRow(AppColors.carbsColor, 'Carbs', '${c.toInt()}g', '($cPct%)'),
    ]);
  }

  Widget _macroRow(Color color, String label, String val, String pct) {
    return Row(children: [
      Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)),
      const Spacer(),
      Text(val, style: const TextStyle(color: AppColors.textPrimary, fontSize: 10, fontWeight: FontWeight.w600)),
      const SizedBox(width: 3),
      Text(pct, style: const TextStyle(color: AppColors.textMuted, fontSize: 9)),
    ]);
  }

  // ══════════════════════════════════════════════
  // CALORIE TARGETS — 3 cards
  // ══════════════════════════════════════════════
  Widget _buildCalorieTargets(UserProfile profile) {
    final cutting = (profile.tdee * 0.8).toInt();
    final maintenance = profile.tdee.toInt();
    final bulking = (profile.tdee * 1.15).toInt();

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          _sectionTitle('Calorie Targets'),
          const Spacer(),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20),
        ]),
        const SizedBox(height: 4),
        const Text('Based on your Mifflin-St Jeor BMR',
            style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _targetCard(
            emoji: '🔥', label: 'Cutting', desc: 'Caloric deficit (-20%)',
            kcal: cutting, color: AppColors.fatColor,
            isActive: profile.goal == 'cutting', isRecommended: false,
          )),
          const SizedBox(width: 10),
          Expanded(child: _targetCard(
            emoji: '⚖️', label: 'Maintenance', desc: 'Maintain current weight',
            kcal: maintenance, color: AppColors.neonGreen,
            isActive: profile.goal == 'maintenance',
            isRecommended: profile.goal == 'maintenance',
          )),
          const SizedBox(width: 10),
          Expanded(child: _targetCard(
            emoji: '💪', label: 'Bulking', desc: 'Caloric surplus (+15%)',
            kcal: bulking, color: AppColors.carbsColor,
            isActive: profile.goal == 'bulking', isRecommended: false,
          )),
        ]),
      ]),
    ).animate().fadeIn(delay: 200.ms, duration: 400.ms);
  }

  Widget _targetCard({
    required String emoji, required String label, required String desc,
    required int kcal, required Color color,
    required bool isActive, required bool isRecommended,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isActive ? color.withOpacity(0.1) : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(
            color: isActive ? color.withOpacity(0.5) : Colors.transparent, width: 1.5),
      ),
      child: Stack(clipBehavior: Clip.none, children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 6),
          Text(label,
              style: TextStyle(
                  color: isActive ? color : AppColors.textSecondary,
                  fontSize: 11, fontWeight: FontWeight.w700)),
          Text(desc,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 8),
              maxLines: 2),
          const SizedBox(height: 6),
          Text('$kcal kcal',
              style: TextStyle(
                  color: isActive ? color : AppColors.textPrimary,
                  fontSize: 13, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: 0.7,
              backgroundColor: color.withOpacity(0.15),
              valueColor: AlwaysStoppedAnimation(isActive ? color : AppColors.textMuted),
              minHeight: 3,
            ),
          ),
        ]),
        if (isRecommended)
          Positioned(
            top: -18, left: 0, right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.neonGreen,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text('Recommended',
                    style: TextStyle(color: AppColors.background, fontSize: 8, fontWeight: FontWeight.w700)),
              ),
            ),
          ),
      ]),
    );
  }

  // ══════════════════════════════════════════════
  // QUICK ACTIONS — 4 buttons
  // ══════════════════════════════════════════════
  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      ('🍎', 'Add Food', AppColors.neonGreen,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddMealScreen()))),
      ('🏋️', 'Add Workout', AppColors.neonOrange,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WorkoutScreen()))),
      ('📊', 'Progress', AppColors.neonBlue, () {}),
      ('⚙️', 'Settings', AppColors.neonPurple,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OnboardingScreen(isEditing: true)))),
    ];

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _sectionTitle('Quick Actions'),
      const SizedBox(height: 14),
      Row(
        children: actions.map((a) {
          return Expanded(
            child: GestureDetector(
              onTap: a.$4,
              child: Container(
                margin: EdgeInsets.only(right: a == actions.last ? 0 : 10),
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  border: Border.all(color: (a.$3 as Color).withOpacity(0.2)),
                ),
                child: Column(children: [
                  Text(a.$1, style: const TextStyle(fontSize: 24)),
                  const SizedBox(height: 6),
                  Text(a.$2,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.w500)),
                ]),
              ),
            ),
          );
        }).toList(),
      ),
    ]).animate().fadeIn(delay: 300.ms, duration: 400.ms);
  }

  // ══════════════════════════════════════════════
  // MOTIVATION BANNER
  // ══════════════════════════════════════════════
  Widget _buildMotivationBanner(UserProfile profile) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        border: Border.all(color: AppColors.neonGreen.withOpacity(0.2)),
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              'Keep Going, ${profile.name.split(' ').first}! 💪',
              style: GoogleFonts.spaceGrotesk(
                  color: AppColors.neonGreen, fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text('Consistency today, results tomorrow.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ]),
        ),
        Opacity(
          opacity: 0.12,
          child: Icon(Icons.fitness_center_rounded, color: AppColors.neonGreen, size: 64),
        ),
      ]),
    ).animate().fadeIn(delay: 350.ms, duration: 400.ms);
  }

  // ══════════════════════════════════════════════
  // SETTINGS
  // ══════════════════════════════════════════════
  Widget _buildSettings(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _sectionTitle('Settings'),
      const SizedBox(height: 12),
      _settingsRow(
        icon: Icons.track_changes_rounded,
        label: 'Set New Target 🎯',
        desc: 'Update weight, goal & calorie target',
        color: AppColors.neonGreen,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const OnboardingScreen(isEditing: true))),
      ),
      const SizedBox(height: 10),
      _settingsRow(
        icon: Icons.restart_alt_rounded,
        label: 'Reset All Progress ⚠️',
        desc: 'Delete meals, workouts & streak',
        color: AppColors.fatColor,
        onTap: _showResetDialog,
      ),
    ]).animate().fadeIn(delay: 450.ms, duration: 400.ms);
  }

  Widget _settingsRow({
    required IconData icon,
    required String label,
    required String desc,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: TextStyle(
                color: color == AppColors.fatColor ? color : AppColors.textPrimary,
                fontSize: 14, fontWeight: FontWeight.w600)),
            Text(desc, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ])),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20),
        ]),
      ),
    );
  }

  // ── helpers ──
  Widget _sectionTitle(String text) {
    return Row(children: [
      Container(width: 3, height: 16,
          decoration: BoxDecoration(color: AppColors.neonGreen, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 8),
      Text(text, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 15)),
    ]);
  }

  String _goalLabel(String g) {
    if (g == 'cutting') return 'Cutting Phase';
    if (g == 'bulking') return 'Bulking Phase';
    return 'Maintenance';
  }

  String _goalEmoji(String g) {
    if (g == 'cutting') return '🔥';
    if (g == 'bulking') return '💪';
    return '⚖️';
  }
}