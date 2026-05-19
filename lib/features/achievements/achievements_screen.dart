import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../models/achievement_model.dart';
import '../../providers/user_profile_provider.dart';
import '../../providers/water_intake_provider.dart';
import '../../shared/widgets/glass_card.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final all = AchievementModel.allAchievements;
    final todayMl = ref.watch(todayIntakeProvider);

    // Compute unlocked state
    final achievements = all.map((a) {
      bool unlocked = false;
      switch (a.category) {
        case AchievementCategory.milestone:
          unlocked = todayMl > 0;
          break;
        case AchievementCategory.streak:
          unlocked = profile.currentStreak >= a.requiredValue;
          break;
        case AchievementCategory.total:
          unlocked = profile.totalIntakeMl >= a.requiredValue;
          break;
        case AchievementCategory.goal:
          unlocked = profile.unlockedAchievements.contains(a.id);
          break;
      }
      return a.copyWith(isUnlocked: unlocked);
    }).toList();

    final unlockedCount = achievements.where((a) => a.isUnlocked).length;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(unlockedCount, all.length)),
              SliverToBoxAdapter(child: _buildProgressBar(unlockedCount, all.length)),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => _AchievementCard(achievement: achievements[i])
                        .animate()
                        .fadeIn(delay: (i * 60).ms)
                        .scale(begin: const Offset(0.8, 0.8)),
                    childCount: achievements.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.88,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(int unlocked, int total) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Achievements',
              style: TextStyle(
                  fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 4),
          Text('$unlocked / $total unlocked',
              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14)),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildProgressBar(int unlocked, int total) {
    final pct = total == 0 ? 0.0 : unlocked / total;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: GlassCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Collection Progress',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                Text('${(pct * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(color: AppColors.aqua, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: pct,
                minHeight: 8,
                backgroundColor: Colors.white.withOpacity(0.1),
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.aqua),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 150.ms);
  }
}

class _AchievementCard extends StatelessWidget {
  final AchievementModel achievement;
  const _AchievementCard({required this.achievement});

  @override
  Widget build(BuildContext context) {
    final unlocked = achievement.isUnlocked;
    return GlassCard(
      gradient: unlocked
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.aqua.withOpacity(0.15),
                AppColors.oceanBlue.withOpacity(0.1),
              ],
            )
          : null,
      borderColor: unlocked ? AppColors.aqua.withOpacity(0.3) : Colors.white.withOpacity(0.08),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Badge
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: unlocked ? AppColors.glowGradient : null,
              color: unlocked ? null : Colors.white.withOpacity(0.06),
              boxShadow: unlocked
                  ? [BoxShadow(color: AppColors.aqua.withOpacity(0.4), blurRadius: 20)]
                  : null,
            ),
            child: Center(
              child: Text(
                achievement.emoji,
                style: TextStyle(
                    fontSize: 30,
                    color: unlocked ? null : const Color(0xFF333355)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            achievement.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: unlocked ? Colors.white : Colors.white.withOpacity(0.35),
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            achievement.description,
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Colors.white.withOpacity(unlocked ? 0.55 : 0.25),
                fontSize: 11,
                height: 1.3),
          ),
          if (unlocked) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.aqua.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('Unlocked ✓',
                  style: TextStyle(
                      color: AppColors.aqua, fontSize: 10, fontWeight: FontWeight.w700)),
            ),
          ],
        ],
      ),
    );
  }
}
