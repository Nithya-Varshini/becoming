import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../data/models/profile.dart';

/// Daily reminders, planned on the phone. No server is involved.
class ReminderService {
  ReminderService();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'daily',
      'Daily reminders',
      channelDescription: 'A nudge to do one task today',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> init() async {
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_flame'),
      ),
    );
    _ready = true;
  }

  /// Android 13 and newer ask the user first.
  Future<bool> askPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }

  /// Plans the next days again. Call it when the settings change or when the
  /// streak is lit, so that the evening reminder stays quiet that day.
  Future<void> sync(Profile profile, {required bool litToday}) async {
    if (!_ready) return;
    try {
      await _plugin.cancelAll();
      if (!profile.remindersOn) return;
      for (var i = 0; i < profile.reminders.length; i++) {
        final reminder = profile.reminders[i];
        if (!reminder.on) continue;
        final (title, body) = _text(i, profile.name);
        await _plugin.zonedSchedule(
          id: i,
          title: title,
          body: body,
          scheduledDate: _next(reminder.minutes, skipToday: litToday),
          notificationDetails: _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      }
    } catch (e) {
      // A phone that blocks reminders must not stop the app.
      debugPrint('Reminders could not be planned: $e');
    }
  }

  (String, String) _text(int slot, String name) => switch (slot) {
    0 => ('Good morning, $name', 'One task today turns your flame yellow.'),
    1 => ('Still time today', 'Any one task keeps your streak.'),
    _ => ('Your flame is still grey', 'Any one task keeps your streak.'),
  };

  tz.TZDateTime _next(int minutes, {required bool skipToday}) {
    final now = DateTime.now();
    var at = DateTime(now.year, now.month, now.day, minutes ~/ 60, minutes % 60);
    if (skipToday || !at.isAfter(now)) {
      at = DateTime(at.year, at.month, at.day + 1, at.hour, at.minute);
    }
    final u = at.toUtc();
    return tz.TZDateTime.utc(u.year, u.month, u.day, u.hour, u.minute);
  }
}
