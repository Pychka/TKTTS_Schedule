import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:tktts_schedule/ui_models/road_map.dart';

part 'nav_item.g.dart';

@HiveType(typeId: 8)
class NavItem {
  @HiveField(0)
  final IconData baseIcon;
  @HiveField(1)
  final IconData activeIcon;
  @HiveField(2)
  final RoadMap? obj;
  final String? tooltip;
  final String? title;
  NavItem({
    required this.baseIcon,
    required this.activeIcon,
    this.obj,
    this.tooltip,
    this.title
  });
}