import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';

class IconDataAdapter extends TypeAdapter<IconData> {
  @override
  final int typeId = 9;

  static const List<IconData> _icons = [
    Icons.table_chart_outlined,
    Icons.table_chart_rounded,
    Icons.person_outline,
    Icons.person,
    Icons.person_outlined,
    Icons.person_rounded,
    Icons.settings,
    Icons.group_outlined,
    Icons.group_rounded,
    Icons.grade_rounded,
    Icons.door_back_door_outlined,
    Icons.door_back_door_rounded,
  ];

  @override
  IconData read(BinaryReader reader) {
    final codePoint = reader.readInt();
    for (final icon in _icons) {
      if (icon.codePoint == codePoint) return icon;
    }
    return Icons.circle_outlined;
  }

  @override
  void write(BinaryWriter writer, IconData obj) {
    writer.writeInt(obj.codePoint);
  }
}