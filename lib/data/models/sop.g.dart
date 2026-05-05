part of 'sop.dart';

class SopAdapter extends TypeAdapter<Sop> {
  @override
  final int typeId = 2;

  @override
  Sop read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Sop(
      name: fields[0] as String,
      createdAt: fields[1] as DateTime,
      order: fields[2] as int,
    );
  }

  @override
  void write(BinaryWriter writer, Sop obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.createdAt)
      ..writeByte(2)
      ..write(obj.order);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SopAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}