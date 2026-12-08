import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tktts_schedule/models/data_base.dart';
import 'package:tktts_schedule/nav_item.dart';
import 'package:tktts_schedule/screens/additional/menu_component.dart';
import 'package:tktts_schedule/screens/additional/settings/design_settings_sceen.dart';
import 'package:tktts_schedule/screens/additional/settings/updates_screen.dart';
import 'package:tktts_schedule/screens/import_schedule_screen.dart';
import 'package:tktts_schedule/screens/profile_screen.dart';
import 'package:tktts_schedule/screens/schedule_screen.dart';
import 'package:tktts_schedule/screens/settings_screen.dart';
import 'package:tktts_schedule/services/notifications/android_notification_service.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/storage_service.dart';
import 'package:tktts_schedule/ui_models/model_type.dart';
import 'package:tktts_schedule/ui_models/road_map.dart';
import 'package:tktts_schedule/ui_models/settings_group.dart';

class MainScreen extends StatefulWidget{
  const MainScreen({super.key});

  @override
  State<StatefulWidget> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  final ScrollController _scheduleScrollController = ScrollController();
  int _currentIndex = 0;
  int _selectedNavIndex = 0;
  late final List<Widget> _screens;
  List<NavItem> currentNavItems = [];
  final List<NavItem> _navItems = [
    NavItem(
      baseIcon: Icons.table_chart_outlined,
      activeIcon: Icons.table_chart_rounded,
      tooltip: 'Расписание',
      title: 'Расписание',
    ),
    NavItem(
      baseIcon: Icons.person_outline,
      activeIcon: Icons.person,
      tooltip: 'Экран профиля',
      title: 'Профиль',
    ),
    NavItem(
      baseIcon: Icons.settings,
      activeIcon: Icons.settings,
      tooltip: 'Настройки',
      title: 'Настройки',
    ),
  ];

  @override
  void initState() {
    super.initState();
    SessionInfo.instance.scheduleService.currentModelNotifier.addListener(_syncNavIndexWithCurrentModel);
    _screens = [
      ScheduleScreen(
        scrollController: _scheduleScrollController,
      ),
      const ProfileScreen(),
      Center(child: const SettingsScreen(
        groups: [
          SettingsGroup(
            title: 'Дизайн',
            icon: Icons.display_settings_rounded,
            widgets: [
              DesignSettingsSceen()
            ]
          ),
          SettingsGroup(
            title: 'Импорт',
            icon: Icons.import_export_outlined,
            widgets: [
              ImportScheduleScreen()
            ]
          ),
          SettingsGroup(
            title: "Обновление",
            icon: Icons.download_rounded,
            widgets: [
              UpdatesScreen()
            ]
          ),
        ]
      )),
    ];
    AndroidNotificationService.onNotificationTap = _handleNotificationPayload;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final initialPayload = await AndroidNotificationService.getInitialPayload();
      if (initialPayload != null) {
        _handleNotificationPayload(initialPayload);
      }
    });
  }

  Future<void> _handleNotificationPayload(String payload) async {
    try {
      final data = jsonDecode(payload) as Map<String, dynamic>;
      final id = data['id'] as int;
      final typeName = data['type'] as String;
      final dateStr = data['date'] as String?;

      final type = ModelType.values.firstWhere((e) => e.name == typeName);
      final date = dateStr != null ? DateTime.parse(dateStr) : null;

      if (mounted && _currentIndex != 0) {
        setState(() {
          _currentIndex = 0;
        });
      }

      await SessionInfo.instance.scheduleService.changeModel(
        RoadMap(
          id: id,
          type: type,
          showType: SessionInfo.instance.userInfo.showType,
          selectedDate: date,
        ),
      );
    } catch (e) {
      debugPrint('Ошибка обработки payload уведомления: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, 
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;

        if(_currentIndex == 0 && await SessionInfo.instance.userInfo.back()){
          await SessionInfo.instance.scheduleService.changeModel(SessionInfo.instance.userInfo.roadMap);
        }
        else if(context.mounted){
          final bool shouldLeave = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Вы хотите выйти?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Остаться'),
                ),
                TextButton(
                  onPressed: () {
                    if (Platform.isAndroid) {
                      SystemNavigator.pop();
                    } else if (!Platform.isIOS) {
                      exit(0);
                    }
                  },
                  child: const Text('Выйти'),
                ),
              ],
            ),
          ) ??
          false;

          if (shouldLeave && context.mounted) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Container(
        color: Color(0xFFFFFFFF),
        child: SafeArea(
          child: Scaffold(
            backgroundColor: Color(0xFFFFFFFF), 
            extendBody: true,
            body: IndexedStack(
              index: _currentIndex,
              children: _screens,
            ),
            bottomNavigationBar: ListenableBuilder(
              listenable: SessionInfo.instance,
              builder:(context, child) {
                final extraItems = SessionInfo.instance.appSettings.navItems;
                currentNavItems = extraItems != null 
                  ? [..._navItems, ...extraItems] 
                  : _navItems;
                return MenuComponent(
                  key: ValueKey(currentNavItems.length),
                  navItems: currentNavItems,
                  selectedIndex: _selectedNavIndex,
                  onTap: (index) {
                    final obj = currentNavItems[index];
                    if(obj.obj == null){
                      setState(() {
                        _currentIndex = index;
                        _selectedNavIndex = index;
                      });
                    }
                    else{
                      SessionInfo.instance.scheduleService.changeModel(obj.obj!);
                      setState(() {
                        _currentIndex = 0;
                        _selectedNavIndex = index;
                      });
                    }
                  },
                  onReTap: (index) async {
                    final item = currentNavItems[index];

                    if (index == 0 || item.obj != null) {
                      if (_scrollScheduleToTop()) return;

                      await SessionInfo.instance.scheduleService.updateSchedule();
                    }
                  },
                );
              },
            )
          ),
        )
      )
    );
    
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      await StorageService.instance.saveUserInfo(SessionInfo.instance.userInfo);
    }
  }
  
  void _syncNavIndexWithCurrentModel() {
    if (_currentIndex != 0) return;

    final currentObj = SessionInfo.instance.scheduleService.currentModel?.object.scheduleObject;
    if (currentObj == null) return;

    final targetType = currentObj is Group
        ? ModelType.group
        : currentObj is Teacher
            ? ModelType.teacher
            : ModelType.auditory;

    final index = currentNavItems.indexWhere(
      (item) => item.obj != null && item.obj!.id == currentObj.id && item.obj!.type == targetType,
    );

    final targetIndex = index != -1 ? index : 0;
    if (_selectedNavIndex != targetIndex) {
      setState(() {
        _selectedNavIndex = targetIndex;
      });
    }
  }

  bool _scrollScheduleToTop() {
    if (!_scheduleScrollController.hasClients) return false;
    if (_scheduleScrollController.offset > 20) {
      debugPrint((_scheduleScrollController.offset ~/ 4).toString());
      _scheduleScrollController.animateTo(
        0,
        duration: Duration(milliseconds: max(200, _scheduleScrollController.offset ~/ 4)),
        curve: Curves.easeInOutQuint,
      );
      return true;
    }
    return false;
  }

  @override
  void dispose() {
    SessionInfo.instance.scheduleService.currentModelNotifier.removeListener(_syncNavIndexWithCurrentModel);
    _scheduleScrollController.dispose();
    super.dispose();
  }
}