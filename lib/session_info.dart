import 'package:flutter/foundation.dart';
import 'package:tktts_schedule/app_settings.dart';
import 'package:tktts_schedule/nav_item.dart';
import 'package:tktts_schedule/services/schedule_service.dart';
import 'package:tktts_schedule/storage_service.dart';
import 'package:tktts_schedule/user_info.dart';

class SessionInfo extends ChangeNotifier{
  late UserInfo userInfo;
  late AppSettings appSettings;
  late ScheduleService scheduleService;
  SessionInfo._internal();
  SessionInfo();

  static final SessionInfo instance = SessionInfo._internal();

  void insert(NavItem item, int index){
    final navItems = appSettings.navItems ??= [];
    final navIndex = index.clamp(0, navItems.length);
    navItems.insert(navIndex, item);
    notifyListeners();
  }

  void moveNavItem(int oldIndex, int newIndex) {
    final list = appSettings.navItems;
    if (list == null) return;
    if (oldIndex < 0 || oldIndex >= list.length) return;
    if (newIndex < 0 || newIndex >= list.length) return;

    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
  }

  Future init() async {
    userInfo = await StorageService.instance.getUserInfo() ?? UserInfo();
    appSettings = await StorageService.instance.getAppSettings() ?? AppSettings();
    scheduleService = ScheduleService(null);
    scheduleService.showType = userInfo.showType;
  }

  Future<void> clearUserInfo() async {
    await StorageService.instance.clearUserInfo();
    userInfo = UserInfo();
    scheduleService.showType = userInfo.showType;
    scheduleService.currentModel = null;
    await StorageService.instance.saveUserInfo(userInfo);
    notifyListeners();
  }

  Future<void> clearAppSettings() async {
    await StorageService.instance.clearAppSettings();
    appSettings = AppSettings();
    await StorageService.instance.saveAppSettings(appSettings);
    notifyListeners();
  }

  Future<void> clearSearchHistory() async {
    userInfo.roadMap = null;
    scheduleService.currentModel = null;
    await StorageService.instance.saveUserInfo(userInfo);
    notifyListeners();
  }
}