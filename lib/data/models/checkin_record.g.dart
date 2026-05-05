// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkin_record.dart';

class CheckinRecordAdapter extends TypeAdapter<CheckinRecord> {
  @override
  final int typeId = 1;

  @override
  CheckinRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CheckinRecord(
      sopId: fields[0] as int,
      stepId: fields[1] as int,
      dateTime: fields[2] as DateTime,
      skipped: fields[3] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, CheckinRecord obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.sopId)
      ..writeByte(1)
      ..write(obj.stepId)
      ..writeByte(2)
      ..write(obj.dateTime)
      ..writeByte(3)
      ..write(obj.skipped);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CheckinRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}