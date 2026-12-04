// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nav_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class NavItemAdapter extends TypeAdapter<NavItem> {
  @override
  final typeId = 8;

  @override
  NavItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NavItem(
      baseIcon: fields[0] as IconData,
      activeIcon: fields[1] as IconData,
      obj: fields[2] as RoadMap?,
    );
  }

  @override
  void write(BinaryWriter writer, NavItem obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.baseIcon)
      ..writeByte(1)
      ..write(obj.activeIcon)
      ..writeByte(2)
      ..write(obj.obj);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NavItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
