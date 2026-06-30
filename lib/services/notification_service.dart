
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'package:flutter_timezone/flutter_timezone.dart';

/// 本地通知服务
///
/// 负责初始化通知、设置每日学习提醒、取消提醒等功能
class NotificationService {

  static final FlutterLocalNotificationsPlugin
      notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {

    const AndroidInitializationSettings
        androidSettings =
        AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const InitializationSettings settings =
        InitializationSettings(
      android: androidSettings,
    );

    await notifications.initialize(
      settings,
    );

    await notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    // 初始化时区
    tz.initializeTimeZones();

    String timeZone =
        await FlutterTimezone.getLocalTimezone();

    tz.setLocalLocation(
      tz.getLocation(timeZone),
    );
  }

  /// 测试通知
  static Future<void> testNotification() async {

    const AndroidNotificationDetails details =
        AndroidNotificationDetails(
      'study_channel',
      'Study Reminder',
      importance: Importance.max,
      priority: Priority.high,
    );

    await notifications.show(
      0,
      '测试通知',
      '如果你看到了这条通知，说明通知功能正常',
      const NotificationDetails(
        android: details,
      ),
    );
  }

  /// 每日提醒
  static Future<void> scheduleReminder(
    int hour,
    int minute,
  ) async {

    await notifications.cancel(1);

print(
  "准备设置通知：${_nextInstance(hour, minute)}",
);

await notifications.zonedSchedule(

      1,

      '单词学习提醒',

      '今天还没有完成学习计划哦 📖',

      _nextInstance(hour, minute),

      const NotificationDetails(

        android: AndroidNotificationDetails(

          'study_channel',

          'Study Reminder',

          importance: Importance.max,

          priority: Priority.high,
        ),
      ),

      androidScheduleMode:
          AndroidScheduleMode.exactAllowWhileIdle,

      matchDateTimeComponents:
          DateTimeComponents.time,
    );
  }

  /// 取消提醒
  static Future<void> cancelReminder() async {

    await notifications.cancel(1);
  }

  static tz.TZDateTime _nextInstance(
      int hour,
      int minute) {

    final now = tz.TZDateTime.now(
      tz.local,
    );

    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduledDate.isBefore(now)) {

      scheduledDate =
          scheduledDate.add(
        const Duration(days: 1),
      );
    }

    return scheduledDate;
  }
}

