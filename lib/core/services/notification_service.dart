import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/entities/task.dart';
import '../error/app_exception.dart';
import 'native_platform_service.dart';

abstract interface class NotificationService {
  Future<void> initialize();

  Future<bool> requestPermission();

  Future<void> scheduleTaskReminder(Task task);

  Future<void> cancelTaskReminder(String taskId);
}

@lazySingleton
class LocalNotificationService implements NotificationService {
  LocalNotificationService(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    try {
      timezone_data.initializeTimeZones();
      final localTimezone = await NativePlatformService.localTimezone();
      tz.setLocalLocation(_locationFor(localTimezone));

      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const ios = DarwinInitializationSettings();
      const settings = InitializationSettings(android: android, iOS: ios);

      await _plugin.initialize(settings);
      _initialized = true;
    } catch (error) {
      throw NotificationException('Unable to initialize notifications', error);
    }
  }

  tz.Location _locationFor(String? identifier) {
    final aliases = {'Asia/Yangon': 'Asia/Rangoon'};
    final locationName = aliases[identifier] ?? identifier ?? 'UTC';
    try {
      return tz.getLocation(locationName);
    } catch (_) {
      return tz.UTC;
    }
  }

  @override
  Future<bool> requestPermission() async {
    await initialize();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();

    final androidGranted = await android?.requestNotificationsPermission();
    final iosGranted = await ios?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );

    return (androidGranted ?? true) && (iosGranted ?? true);
  }

  @override
  Future<void> scheduleTaskReminder(Task task) async {
    await initialize();
    final dueAt = task.dueAt;
    if (dueAt == null || !dueAt.isAfter(DateTime.now())) {
      return;
    }

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final notificationsGranted =
        await android?.requestNotificationsPermission() ?? true;
    if (!notificationsGranted) {
      return;
    }
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'task_reminders',
        'Task reminders',
        channelDescription: 'Reminder notifications for scheduled tasks',
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    try {
      await _plugin.zonedSchedule(
        _notificationId(task.id),
        task.title,
        task.notes.isEmpty ? 'Task reminder' : task.notes,
        tz.TZDateTime.from(dueAt, tz.local),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: task.id,
      );
    } catch (error) {
      throw NotificationException('Unable to schedule task reminder', error);
    }
  }

  @override
  Future<void> cancelTaskReminder(String taskId) async {
    await initialize();
    try {
      await _plugin.cancel(_notificationId(taskId));
    } catch (error) {
      throw NotificationException('Unable to cancel task reminder', error);
    }
  }

  int _notificationId(String taskId) {
    var hash = 0;
    for (final codeUnit in taskId.codeUnits) {
      hash = (hash * 31 + codeUnit) & 0x7fffffff;
    }
    return hash;
  }
}
