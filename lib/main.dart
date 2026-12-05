import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:native_workmanager/native_workmanager.dart';
import 'package:tktts_schedule/initFileOpenHandler.dart';
import 'package:tktts_schedule/screens/main_screen.dart';
import 'package:tktts_schedule/services/auto_update_app/update_service.dart';
import 'package:tktts_schedule/services/background/android_background_sync_helper.dart';
import 'package:tktts_schedule/services/background/sync_schedule_worker.dart';
import 'package:tktts_schedule/services/background/windows_background_sync_helper.dart';
import 'package:tktts_schedule/services/notifications/android_notification_service.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/storage_service.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';

final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main(List<String> args) async {
  if (Platform.isWindows && args.contains('--background-sync')) {
    try {
      await StorageService.instance.init();
      await SessionInfo.instance.init();
      await SessionInfo.instance.scheduleService
          .updateFavorites()
          .timeout(const Duration(seconds: 30));
    } finally {
      exit(0);
    }
  }

  
  await StorageService.instance.init();
  await SessionInfo.instance.init();
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ru', null);
  Intl.defaultLocale = 'ru'; 
  if(Platform.isAndroid){
    await NativeWorkManager.initialize(
      dartWorkers: {
        'sync-schedule': syncScheduleWorker,
      },
      registerPlugins: true,
    );
    await AndroidNotificationService.init(requestPermissions: true);
    await AndroidBackgroundSyncHelper.schedulePeriodicSync(SessionInfo.instance.userInfo.syncIntervalMinutes);
  }
  if(Platform.isWindows){
    await registerWindowsFileAssociation();
    await WindowsBackgroundSyncHelper.syncTaskSchedule(
      SessionInfo.instance.userInfo.syncIntervalMinutes,
    );
  }
  runApp(const MainApp());
  initFileOpenHandler(args, scaffoldMessengerKey);
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _checkForUpdates();
  });
}

Future<void> _checkForUpdates() async {
  try {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    String version = 'v${packageInfo.version}';
    final result = await hasUpdate(version);
    if (!result.success) return;

    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    final shouldUpdate = await _showUpdateDialog(context, version, result.body!);
    if (shouldUpdate != true) return;

    if (!context.mounted) return;
    await upload(context, result.body!);
  } catch (e) {
    debugPrint('Update check failed: $e');
  }
}

Future<void> registerWindowsFileAssociation() async {
  if (!Platform.isWindows) return;
  final exePath = Platform.resolvedExecutable;

  await Process.run('reg', [
    'add', r'HKCU\Software\Classes\.tktts', '/ve', '/d', 'TkttsScheduleFile', '/f',
  ]);
  await Process.run('reg', [
    'add', r'HKCU\Software\Classes\TkttsScheduleFile', '/ve', '/d', 'Файл расписания ТКТТС', '/f',
  ]);
  await Process.run('reg', [
    'add', r'HKCU\Software\Classes\TkttsScheduleFile\shell\open\command',
    '/ve', '/d', '"$exePath" "%1"', '/f',
  ]);
}

Future<bool?> _showUpdateDialog(BuildContext context, String currentVersion, Release result) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.system_update),
      title: const Text('Доступно обновление'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text('Текущая версия: $currentVersion'),
          Text('Новая версия: ${result.version}'),
          const SizedBox(height: 8),
          const Text('Обновить сейчас?'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Позже'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Обновить'),
        ),
      ],
    ),
  );
}


class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: scaffoldMessengerKey,
      title: 'Tktts Schedule',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.lightBlueAccent,
          brightness: Brightness.light, 
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: Colors.blueAccent,
          unselectedItemColor: Color(0xFF94A3B8)
        ),
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ru', 'RU'),
        Locale('en', 'US'),
      ],
      home: const MainScreen(),
    );
  }
}
