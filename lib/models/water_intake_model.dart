import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class WaterIntakeModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int amountMl;

  @HiveField(2)
  final DateTime timestamp;

  @HiveField(3)
  final String note;

  WaterIntakeModel({
    required this.id,
    required this.amountMl,
    required this.timestamp,
    this.note = '',
  });

  WaterIntakeModel copyWith({
    String? id,
    int? amountMl,
    DateTime? timestamp,
    String? note,
  }) {
    return WaterIntakeModel(
      id: id ?? this.id,
      amountMl: amountMl ?? this.amountMl,
      timestamp: timestamp ?? this.timestamp,
      note: note ?? this.note,
    );
  }

  @override
  String toString() =>
      'WaterIntakeModel(id: $id, amountMl: $amountMl, timestamp: $timestamp)';
}

// ── Manual TypeAdapter (avoids build_runner) ──────────────────────────────────
class WaterIntakeModelAdapter extends TypeAdapter<WaterIntakeModel> {
  @override
  final int typeId = 0;

  @override
  WaterIntakeModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WaterIntakeModel(
      id: fields[0] as String,
      amountMl: fields[1] as int,
      timestamp: fields[2] as DateTime,
      note: fields[3] as String? ?? '',
    );
  }

  @override
  void write(BinaryWriter writer, WaterIntakeModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.amountMl)
      ..writeByte(2)
      ..write(obj.timestamp)
      ..writeByte(3)
      ..write(obj.note);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WaterIntakeModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
