// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppSettingsAdapter extends TypeAdapter<AppSettings> {
  @override
  final typeId = 6;

  @override
  AppSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppSettings()
      ..bottomNavContentAligment = fields[0] == null
          ? 2
          : (fields[0] as num).toInt()
      ..bottomNavAligment = fields[1] as AlignmentMini?
      ..bottomNavStretch = fields[2] == null ? 1 : (fields[2] as num).toInt();
  }

  @override
  void write(BinaryWriter writer, AppSettings obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.bottomNavContentAligment)
      ..writeByte(1)
      ..write(obj.bottomNavAligment)
      ..writeByte(2)
      ..write(obj.bottomNavStretch);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
