import 'package:hive/hive.dart';

class UserProfileModel extends HiveObject {
  String name;
  double weightKg;
  int dailyGoalMl;
  String gender; // 'male' | 'female' | 'other'
  int age;
  bool notificationsEnabled;
  int reminderIntervalMinutes;
  int currentStreak;
  int bestStreak;
  int totalIntakeMl;
  DateTime lastActiveDate;
  List<String> unlockedAchievements;

  UserProfileModel({
    required this.name,
    required this.weightKg,
    required this.dailyGoalMl,
    this.gender = 'other',
    this.age = 25,
    this.notificationsEnabled = true,
    this.reminderIntervalMinutes = 60,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.totalIntakeMl = 0,
    DateTime? lastActiveDate,
    List<String>? unlockedAchievements,
  })  : lastActiveDate = lastActiveDate ?? DateTime.now(),
        unlockedAchievements = unlockedAchievements ?? [];

  factory UserProfileModel.defaultProfile() => UserProfileModel(
        name: 'Hydration Hero',
        weightKg: 70,
        dailyGoalMl: 2500,
      );

  UserProfileModel copyWith({
    String? name,
    double? weightKg,
    int? dailyGoalMl,
    String? gender,
    int? age,
    bool? notificationsEnabled,
    int? reminderIntervalMinutes,
    int? currentStreak,
    int? bestStreak,
    int? totalIntakeMl,
    DateTime? lastActiveDate,
    List<String>? unlockedAchievements,
  }) {
    return UserProfileModel(
      name: name ?? this.name,
      weightKg: weightKg ?? this.weightKg,
      dailyGoalMl: dailyGoalMl ?? this.dailyGoalMl,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderIntervalMinutes: reminderIntervalMinutes ?? this.reminderIntervalMinutes,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      totalIntakeMl: totalIntakeMl ?? this.totalIntakeMl,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      unlockedAchievements: unlockedAchievements ?? this.unlockedAchievements,
    );
  }
}

class UserProfileModelAdapter extends TypeAdapter<UserProfileModel> {
  @override
  final int typeId = 1;

  @override
  UserProfileModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserProfileModel(
      name: fields[0] as String,
      weightKg: fields[1] as double,
      dailyGoalMl: fields[2] as int,
      gender: fields[3] as String? ?? 'other',
      age: fields[4] as int? ?? 25,
      notificationsEnabled: fields[5] as bool? ?? true,
      reminderIntervalMinutes: fields[6] as int? ?? 60,
      currentStreak: fields[7] as int? ?? 0,
      bestStreak: fields[8] as int? ?? 0,
      totalIntakeMl: fields[9] as int? ?? 0,
      lastActiveDate: fields[10] as DateTime? ?? DateTime.now(),
      unlockedAchievements: (fields[11] as List?)?.cast<String>() ?? [],
    );
  }

  @override
  void write(BinaryWriter writer, UserProfileModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)..write(obj.name)
      ..writeByte(1)..write(obj.weightKg)
      ..writeByte(2)..write(obj.dailyGoalMl)
      ..writeByte(3)..write(obj.gender)
      ..writeByte(4)..write(obj.age)
      ..writeByte(5)..write(obj.notificationsEnabled)
      ..writeByte(6)..write(obj.reminderIntervalMinutes)
      ..writeByte(7)..write(obj.currentStreak)
      ..writeByte(8)..write(obj.bestStreak)
      ..writeByte(9)..write(obj.totalIntakeMl)
      ..writeByte(10)..write(obj.lastActiveDate)
      ..writeByte(11)..write(obj.unlockedAchievements);
  }

  @override
  int get hashCode => typeId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfileModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
