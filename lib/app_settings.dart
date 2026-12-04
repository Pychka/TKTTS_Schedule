import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:hive_ce/hive.dart';
import 'package:tktts_schedule/alignment_mini.dart';
import 'package:tktts_schedule/nav_item.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/storage_service.dart';

part 'app_settings.g.dart';

@HiveType(typeId: 6)
class AppSettings {
  @HiveField(0, defaultValue: 2)
  int bottomNavContentAligment = 2;
  @HiveField(1)
  AlignmentMini? bottomNavAligment = AlignmentMini(x: 0, y: 1.0);
  @HiveField(2, defaultValue: 1)
  int bottomNavStretch = 1;
  @HiveField(3)
  List<NavItem>? navItems;

  AppSettings(){
    bottomNavContentAligmentNotifier = ValueNotifier(bottomNavContentAligmentValue);
    bottomNavAligmentNotifier = ValueNotifier(bottomNavAligmentValue);
    bottomNavStretchNotifier = ValueNotifier(bottomNavStretchValue);
  }

  late ValueNotifier<MainAxisAlignment> bottomNavContentAligmentNotifier;
  late ValueNotifier<Alignment> bottomNavAligmentNotifier;
  late ValueNotifier<MainAxisSize> bottomNavStretchNotifier;

  MainAxisAlignment get bottomNavContentAligmentValue => MainAxisAlignment.values[bottomNavContentAligment];

  Future<void> addNavItem(NavItem item) async {
    navItems ??= [];
    navItems!.add(item);
    await StorageService.instance.saveAppSettings(this);
  }

  Future<void> removeNavItem(NavItem item) async {
    navItems ??= [];
    if(navItems!.remove(item)){
      await StorageService.instance.saveAppSettings(this);
    }
  }

  set bottomNavContentAligmentValue(MainAxisAlignment value){
    bottomNavContentAligment = value.index;
    bottomNavContentAligmentNotifier.value = value;
    unawaited(StorageService.instance.saveAppSettings(this));
  }

  Alignment get bottomNavAligmentValue => bottomNavAligment == null ? Alignment(0, 1.0) : Alignment(bottomNavAligment!.x, bottomNavAligment!.y);

  set bottomNavAligmentValue(Alignment value){
    bottomNavAligment = AlignmentMini(x: value.x, y: value.y);
    bottomNavAligmentNotifier.value = value;
    unawaited(StorageService.instance.saveAppSettings(this));
  }

  MainAxisSize get bottomNavStretchValue => MainAxisSize.values[bottomNavStretch];

  set bottomNavStretchValue(MainAxisSize value){
    bottomNavStretch = value.index;
    bottomNavStretchNotifier.value = value;
    unawaited(StorageService.instance.saveAppSettings(this));
  }
}