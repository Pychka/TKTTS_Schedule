import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';

class IconDataAdapter extends TypeAdapter<IconData> {
  @override
  final int typeId = 9;

  @override
  IconData read(BinaryReader reader) {
    final codePoint = reader.readInt();
    final fontFamily = reader.readString();
    return IconData(
      // ignore: non_const_argument_for_const_parameter
      codePoint,
      // ignore: non_const_argument_for_const_parameter
      fontFamily: fontFamily.isEmpty ? null : fontFamily,
    );
  }

  @override
  void write(BinaryWriter writer, IconData obj) {
    writer.writeInt(obj.codePoint);
    writer.writeString(obj.fontFamily ?? '');
  }
}