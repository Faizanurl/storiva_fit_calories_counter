// lib/widgets/water_tracker_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_constants.dart';
import '../providers/app_provider.dart';

class WaterTrackerWidget extends StatelessWidget {
  final AppProvider provider;

  const WaterTrackerWidget({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final intake = provider.waterIntake;
    final goal = provider.waterGoal;
    final progress = provider.waterProgress;
    final remaining = (goal - intake).clamp(0, goal);

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        border: Border.all(color: AppColors.neonBlue.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('💧', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              const Text(
                'Water Intake',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '${intake}ml / ${goal}ml',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.neonBlue.withValues(alpha: 0.12),
              valueColor: const AlwaysStoppedAnimation(AppColors.neonBlue),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            remaining > 0
                ? '${remaining}ml more to reach your goal'
                : '🎉 Goal achieved! Well done!',
            style: TextStyle(
              color: remaining > 0 ? AppColors.textMuted : AppColors.neonGreen,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          // Quick add buttons
          Row(
            children: [
              _waterBtn(context, 150, '☕ 150ml'),
              const SizedBox(width: 8),
              _waterBtn(context, 250, '🥤 250ml'),
              const SizedBox(width: 8),
              _waterBtn(context, 500, '🍶 500ml'),
              const Spacer(),
              // Reset button
              GestureDetector(
                onTap: () async {
                  HapticFeedback.mediumImpact();
                  await provider.setWater(0);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppSizes.radiusS),
                  ),
                  child: const Text('Reset',
                      style:
                          TextStyle(color: AppColors.textMuted, fontSize: 11)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _waterBtn(BuildContext context, int ml, String label) {
    return GestureDetector(
      onTap: () async {
        HapticFeedback.lightImpact();
        await provider.addWater(ml);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.neonBlue.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(AppSizes.radiusS),
          border: Border.all(color: AppColors.neonBlue.withValues(alpha: 0.3)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.neonBlue,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
