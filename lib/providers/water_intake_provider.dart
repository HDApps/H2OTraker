import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/water_intake_model.dart';
import '../core/storage/hive_storage.dart';
import 'user_profile_provider.dart';

// ── Today's Intake Sum ────────────────────────────────────────────────────────
final todayIntakeProvider = Provider<int>((ref) {
  final entries = ref.watch(waterIntakeListProvider);
  final today = DateTime.now();
  return entries
      .where((e) =>
          e.timestamp.year == today.year &&
          e.timestamp.month == today.month &&
          e.timestamp.day == today.day)
      .fold(0, (sum, e) => sum + e.amountMl);
});

// ── Progress (0.0 – 1.0+) ────────────────────────────────────────────────────
final hydrationProgressProvider = Provider<double>((ref) {
  final intake = ref.watch(todayIntakeProvider);
  final goal = ref.watch(userProfileProvider).dailyGoalMl;
  return goal > 0 ? intake / goal : 0;
});

// ── Full Water Intake List ────────────────────────────────────────────────────
final waterIntakeListProvider =
    StateNotifierProvider<WaterIntakeNotifier, List<WaterIntakeModel>>(
  (ref) => WaterIntakeNotifier(ref),
);

class WaterIntakeNotifier extends StateNotifier<List<WaterIntakeModel>> {
  final Ref _ref;
  static const _uuid = Uuid();

  WaterIntakeNotifier(this._ref) : super([]) {
    _loadFromStorage();
  }

  void _loadFromStorage() {
    final box = HiveStorage.waterBox;
    state = box.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Future<void> addIntake(int amountMl, {String note = ''}) async {
    final entry = WaterIntakeModel(
      id: _uuid.v4(),
      amountMl: amountMl,
      timestamp: DateTime.now(),
      note: note,
    );
    final box = HiveStorage.waterBox;
    await box.put(entry.id, entry);
    state = [entry, ...state];

    // Update total in profile
    final profile = _ref.read(userProfileProvider);
    await _ref
        .read(userProfileProvider.notifier)
        .updateTotalIntake(profile.totalIntakeMl + amountMl);

    // Streak check
    await _ref.read(userProfileProvider.notifier).checkAndUpdateStreak();
  }

  Future<void> removeIntake(String id) async {
    final entry = state.firstWhere((e) => e.id == id,
        orElse: () => WaterIntakeModel(
            id: '', amountMl: 0, timestamp: DateTime.now()));
    if (entry.id.isEmpty) return;

    await HiveStorage.waterBox.delete(id);
    state = state.where((e) => e.id != id).toList();

    final profile = _ref.read(userProfileProvider);
    final newTotal = (profile.totalIntakeMl - entry.amountMl).clamp(0, 999999);
    await _ref.read(userProfileProvider.notifier).updateTotalIntake(newTotal);
  }

  /// Returns daily totals for last [days] days
  List<DailyIntakeSummary> getDailySummary(int days) {
    final now = DateTime.now();
    return List.generate(days, (i) {
      final day = DateTime(now.year, now.month, now.day - (days - 1 - i));
      final total = state
          .where((e) =>
              e.timestamp.year == day.year &&
              e.timestamp.month == day.month &&
              e.timestamp.day == day.day)
          .fold(0, (sum, e) => sum + e.amountMl);
      return DailyIntakeSummary(date: day, totalMl: total);
    });
  }

  /// Returns daily totals for every day in [year]/[month]
  List<DailyIntakeSummary> getMonthlySummary(int year, int month) {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    return List.generate(daysInMonth, (i) {
      final day = DateTime(year, month, i + 1);
      final total = state
          .where((e) =>
              e.timestamp.year == year &&
              e.timestamp.month == month &&
              e.timestamp.day == i + 1)
          .fold(0, (sum, e) => sum + e.amountMl);
      return DailyIntakeSummary(date: day, totalMl: total);
    });
  }

  List<WaterIntakeModel> get todayEntries {
    final today = DateTime.now();
    return state
        .where((e) =>
            e.timestamp.year == today.year &&
            e.timestamp.month == today.month &&
            e.timestamp.day == today.day)
        .toList();
  }
}

class DailyIntakeSummary {
  final DateTime date;
  final int totalMl;
  const DailyIntakeSummary({required this.date, required this.totalMl});
}
