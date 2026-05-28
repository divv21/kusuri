import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
class NotificationService {
  static final FlutterLocalNotificationsPlugin notificationPlugin =
  FlutterLocalNotificationsPlugin();

  static bool _isInitialized = false;


  static bool get isInitialized => _isInitialized;

  static Future<void> initNotifications() async {
    if (_isInitialized) return;

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(android: android, iOS: ios);

    await notificationPlugin.initialize(settings);

    final androidPlugin =
    notificationPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          'kusuri_channel',
          'Medicine Reminders',
          description: 'Reminders to take your medicines',
          importance: Importance.max,
        ),
      );
    }

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    debugPrint('Local TZ: ${tz.local.name}');
    debugPrint('Now: ${tz.TZDateTime.now(tz.local)}');

    _isInitialized = true;
    debugPrint('Notifications initialized');
  }

  static NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'kusuri_channel',
        'Medicine Reminders',
        channelDescription: 'Reminders to take your medicines',
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
  }

  static Future<void> showNotification({
    int id = 0,
    String? title,
    String? body,
  }) async {
    await notificationPlugin.show(
      id,
      title,
      body,
      _notificationDetails(),
    );
  }

  static Future<void> scheduleDailyNotification({
    required int id,
    required String title,
    required String body,
    required DateTime time,
  }) async {
    await notificationPlugin.zonedSchedule(
      id,
      title,
      body,
      _nextInstanceOf(time),
      _notificationDetails(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> scheduleFixedTimeReminders({
    required String medName,
    required List<TimeOfDay> times,
    required int durationDays,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    int id = now.millisecondsSinceEpoch ~/ 1000;

    for (int day = 0; day < durationDays; day++) {
      for (final time in times) {
        final scheduledDate = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day,
          time.hour,
          time.minute,
        ).add(Duration(days: day));

        debugPrint('Scheduling "$medName" at $scheduledDate');

        if (scheduledDate.isBefore(now)) {
          debugPrint('Skipped (past time)');
          continue;
        }

        await notificationPlugin.zonedSchedule(
          id++,
          'Time to take: $medName',
          'Medicine reminder',
          scheduledDate,
          _notificationDetails(),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    }
  }

  static tz.TZDateTime _nextInstanceOf(DateTime time) {
    final now = tz.TZDateTime.now(tz.local);

    tz.TZDateTime scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    if (scheduled.isBefore(now.add(const Duration(minutes: 1)))) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    return scheduled;
  }
}
