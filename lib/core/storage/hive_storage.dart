import 'package:hive_flutter/hive_flutter.dart';
import '../../models/water_intake_model.dart';
import '../../models/reminder_model.dart';
import '../../models/user_profile_model.dart';

class HiveStorage {
  static const String waterIntakeBox = 'water_intake_box';
  static const String userProfileBox = 'user_profile_box';
  static const String remindersBox = 'reminders_box';
  static const String settingsBox = 'settings_box';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register Adapters
    Hive.registerAdapter(WaterIntakeModelAdapter());
    Hive.registerAdapter(ReminderModelAdapter());
    Hive.registerAdapter(UserProfileModelAdapter());

    // Open Boxes
    await Hive.openBox<WaterIntakeModel>(waterIntakeBox);
    await Hive.openBox<ReminderModel>(remindersBox);
    await Hive.openBox<UserProfileModel>(userProfileBox);
    await Hive.openBox(settingsBox);
  }

  static Box<WaterIntakeModel> get waterBox =>
      Hive.box<WaterIntakeModel>(waterIntakeBox);

  static Box<ReminderModel> get reminderBox =>
      Hive.box<ReminderModel>(remindersBox);

  static Box<UserProfileModel> get profileBox =>
      Hive.box<UserProfileModel>(userProfileBox);

  static Box get settings => Hive.box(settingsBox);
}
