// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sop_step.dart';

class SopStepAdapter extends TypeAdapter<SopStep> {
  @override
  final int typeId = 0;

  @override
  SopStep read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SopStep(
      name: fields[0] as String,
      required: fields[1] as bool,
      order: fields[2] as int,
      sopId: fields[3] as int,
    );
  }

  @override
  void write(BinaryWriter writer, SopStep obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.required)
      ..writeByte(2)
      ..write(obj.order)
      ..writeByte(3)
      ..write(obj.sopId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SopStepAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}