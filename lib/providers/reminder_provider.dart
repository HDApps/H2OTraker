import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/reminder_model.dart';
import '../core/storage/hive_storage.dart';

final reminderListProvider =
    StateNotifierProvider<ReminderNotifier, List<ReminderModel>>(
  (ref) => ReminderNotifier(),
);

class ReminderNotifier extends StateNotifier<List<ReminderModel>> {
  static const _uuid = Uuid();

  ReminderNotifier() : super([]) {
    _load();
  }

  void _load() {
    state = HiveStorage.reminderBox.values.toList();
  }

  Future<void> addReminder(ReminderModel reminder) async {
    await HiveStorage.reminderBox.put(reminder.id, reminder);
    state = [...state, reminder];
  }

  Future<void> toggleReminder(String id) async {
    state = state.map((r) {
      if (r.id == id) {
        final updated = r.copyWith(isEnabled: !r.isEnabled);
        HiveStorage.reminderBox.put(r.id, updated);
        return updated;
      }
      return r;
    }).toList();
  }

  Future<void> deleteReminder(String id) async {
    await HiveStorage.reminderBox.delete(id);
    state = state.where((r) => r.id != id).toList();
  }

  Future<void> updateReminder(ReminderModel reminder) async {
    await HiveStorage.reminderBox.put(reminder.id, reminder);
    state = state.map((r) => r.id == reminder.id ? reminder : r).toList();
  }

  ReminderModel createDefault() => ReminderModel(
        id: _uuid.v4(),
        label: 'Hydration Reminder',
        hour: 8,
        minute: 0,
      );
}
