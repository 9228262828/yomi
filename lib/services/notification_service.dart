import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../models/task.dart';

class NotificationService {
  NotificationService._();
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;
  static Future<void> initialize() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    const settings = InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher'), iOS: DarwinInitializationSettings());
    await _plugin.initialize(settings: settings, onDidReceiveNotificationResponse: (details) {});
    _initialized = true;
  }
  static int _notificationId(String id) => id.hashCode & 0x7fffffff;
  static Future<void> schedule(YomiTask task, {required bool arabic}) async {
    await initialize();
    if (task.isDone || task.dueTime == null) return;
    final parts = task.dueTime!.split(':');
    if (parts.length != 2) return;
    final hour = int.tryParse(parts[0]); final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null || hour < 0 || hour > 23 || minute < 0 || minute > 59) return;
    final date = DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day, hour, minute);
    if (!date.isAfter(DateTime.now())) return;
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);
    await _plugin.zonedSchedule(
      id: _notificationId(task.id),
      title: task.title,
      body: arabic ? 'حان وقت المهمة' : 'It is time for your task',
      scheduledDate: tz.TZDateTime.from(date, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'yomi_reminders',
          'YOMI reminders',
          channelDescription: 'Task reminders',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );  }
  static Future<void> cancel(YomiTask task) async { await initialize(); await _plugin.cancel(id: _notificationId(task.id)); }
  static Future<void> cancelAll() async { await initialize(); await _plugin.cancelAll(); }
}
