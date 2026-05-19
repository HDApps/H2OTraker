import 'package:hive/hive.dart';

class ReminderModel extends HiveObject {
  String id;
  String label;
  int hour;
  int minute;
  bool isEnabled;
  List<bool> daysOfWeek; // [Mon, Tue, Wed, Thu, Fri, Sat, Sun]

  ReminderModel({
    required this.id,
    required this.label,
    required this.hour,
    required this.minute,
    this.isEnabled = true,
    List<bool>? daysOfWeek,
  }) : daysOfWeek = daysOfWeek ?? List.filled(7, true);

  String get timeFormatted {
    final h = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final m = minute.toString().padLeft(2, '0');
    final period = hour < 12 ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  List<String> get activeDaysShort {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return [for (int i = 0; i < 7; i++) if (daysOfWeek[i]) days[i]];
  }

  ReminderModel copyWith({
    String? id,
    String? label,
    int? hour,
    int? minute,
    bool? isEnabled,
    List<bool>? daysOfWeek,
  }) {
    return ReminderModel(
      id: id ?? this.id,
      label: label ?? this.label,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      isEnabled: isEnabled ?? this.isEnabled,
      daysOfWeek: daysOfWeek ?? List.from(this.daysOfWeek),
    );
  }
}

class ReminderModelAdapter extends TypeAdapter<ReminderModel> {
  @override
  final int typeId = 2;

  @override
  ReminderModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ReminderModel(
      id: fields[0] as String,
      label: fields[1] as String,
      hour: fields[2] as int,
      minute: fields[3] as int,
      isEnabled: fields[4] as bool? ?? true,
      daysOfWeek: (fields[5] as List?)?.cast<bool>() ?? List.filled(7, true),
    );
  }

  @override
  void write(BinaryWriter writer, ReminderModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.label)
      ..writeByte(2)..write(obj.hour)
      ..writeByte(3)..write(obj.minute)
      ..writeByte(4)..write(obj.isEnabled)
      ..writeByte(5)..write(obj.daysOfWeek);
  }

  @override
  int get hashCode => typeId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReminderModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
