import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class AndroidNotificationService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static bool _isInitialized = false;

  static Future<void> init({bool requestPermissions = false}) async {
    if (_isInitialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/launcher_icon');

    const windowsSettings = WindowsInitializationSettings(
      appName: 'Tktts Schedule',
      appUserModelId: 'com.example.tktts_schedule',
      guid: '7f8b3e10-4c2a-4b9d-8e1f-9a0b1c2d3e4f',
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      windows: windowsSettings
    );

    await _plugin.initialize(settings: initSettings);

    if (requestPermissions) {
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }

    _isInitialized = true;
  }
  
  static Future<void> showScheduleChanged({
    required int id,
    required String title,
    required String body,
  }) async {
    await init();

    const androidDetails = AndroidNotificationDetails(
      'schedule_updates_channel',
      'Изменения в расписании',
      channelDescription: 'Уведомления об изменении пар в избранном расписании',
      importance: Importance.high,
      priority: Priority.high,
    );
    const windowsDetails = WindowsNotificationDetails();

    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: androidDetails,
        windows: windowsDetails,
      ),
    );
  }
}
