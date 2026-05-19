import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_profile_model.dart';
import '../core/storage/hive_storage.dart';

final userProfileProvider =
    StateNotifierProvider<UserProfileNotifier, UserProfileModel>(
  (ref) => UserProfileNotifier(),
);

class UserProfileNotifier extends StateNotifier<UserProfileModel> {
  UserProfileNotifier() : super(UserProfileModel.defaultProfile()) {
    _load();
  }

  static const String _key = 'profile';

  void _load() {
    final box = HiveStorage.profileBox;
    final profile = box.get(_key);
    if (profile != null) state = profile;
  }

  Future<void> _save() async {
    await HiveStorage.profileBox.put(_key, state);
  }

  Future<void> updateName(String name) async {
    state = state.copyWith(name: name);
    await _save();
  }

  Future<void> updateDailyGoal(int goalMl) async {
    state = state.copyWith(dailyGoalMl: goalMl);
    await _save();
  }

  Future<void> updateWeight(double weightKg) async {
    state = state.copyWith(weightKg: weightKg);
    await _save();
  }

  Future<void> updateTotalIntake(int totalMl) async {
    state = state.copyWith(totalIntakeMl: totalMl);
    await _save();
  }

  Future<void> toggleNotifications(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await _save();
  }

  Future<void> updateReminderInterval(int minutes) async {
    state = state.copyWith(reminderIntervalMinutes: minutes);
    await _save();
  }

  Future<void> checkAndUpdateStreak() async {
    final now = DateTime.now();
    final last = state.lastActiveDate;
    final lastDay = DateTime(last.year, last.month, last.day);
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    int newStreak = state.currentStreak;

    if (lastDay == today) {
      // Same day — no change
      return;
    } else if (lastDay == yesterday) {
      // Consecutive day — increment streak
      newStreak = state.currentStreak + 1;
    } else {
      // Streak broken
      newStreak = 1;
    }

    final bestStreak = newStreak > state.bestStreak ? newStreak : state.bestStreak;
    state = state.copyWith(
      currentStreak: newStreak,
      bestStreak: bestStreak,
      lastActiveDate: now,
    );
    await _save();
  }

  Future<void> unlockAchievement(String achievementId) async {
    if (state.unlockedAchievements.contains(achievementId)) return;
    state = state.copyWith(
      unlockedAchievements: [...state.unlockedAchievements, achievementId],
    );
    await _save();
  }

  Future<void> saveProfile(UserProfileModel profile) async {
    state = profile;
    await _save();
  }
}
