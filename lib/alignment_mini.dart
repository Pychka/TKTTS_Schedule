import 'package:hive_ce/hive.dart';

part 'alignment_mini.g.dart';

@HiveType(typeId: 7)
class AlignmentMini{
  @HiveField(0, defaultValue: 0)
  double x;
  @HiveField(1, defaultValue: 1.0)
  double y;
  AlignmentMini({
    required this.x,
    required this.y
  });
}