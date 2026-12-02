// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alignment_mini.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AlignmentMiniAdapter extends TypeAdapter<AlignmentMini> {
  @override
  final typeId = 7;

  @override
  AlignmentMini read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AlignmentMini(
      x: fields[0] == null ? 0 : (fields[0] as num).toDouble(),
      y: fields[1] == null ? 1.0 : (fields[1] as num).toDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, AlignmentMini obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.x)
      ..writeByte(1)
      ..write(obj.y);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AlignmentMiniAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
