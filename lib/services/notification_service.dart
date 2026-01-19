import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

final FlutterLocalNotificationsPlugin notificationsPlugin =
FlutterLocalNotificationsPlugin();

Future<void> initNotifications() async {
  // Khởi tạo timezone (quan trọng cho zonedSchedule)
  tz.initializeTimeZones();

  const AndroidInitializationSettings androidSettings =
  AndroidInitializationSettings('@mipmap/ic_launcher');

  await notificationsPlugin.initialize(
    const InitializationSettings(android: androidSettings),
  );
}

Future<void> showDailyReminder() async {
  await notificationsPlugin.zonedSchedule(
    0,
    'Nhắc nhở uống thuốc',
    'Đã đến giờ uống thuốc sáng!',
    tz.TZDateTime.now(tz.local).add(const Duration(seconds: 5)), // test 5s
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'reminder_channel', // id kênh
        'Reminders', // tên kênh
        importance: Importance.high,
        priority: Priority.high,
      ),
    ),
    androidAllowWhileIdle: true,
    uiLocalNotificationDateInterpretation:
    UILocalNotificationDateInterpretation.absoluteTime,
  );
}
