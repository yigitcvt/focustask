import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../l10n/app_language.dart';
import '../l10n/app_localizations.dart';
import '../models/todo_item.dart';
import '../utils/date_utils.dart';

class NotificationService {
  NotificationService();

  static const String _channelId = 'todo_reminders_channel';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const settings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
      macOS: darwinInit,
    );

    try {
      await _plugin.initialize(settings);
    } catch (_) {
      // Safe fallback in headless tests / unsupported platforms
    }
    _initialized = true;
  }

  Future<bool> requestPermissions() async {
    await init();
    if (kIsWeb) return false;

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      final granted = await androidPlugin.requestNotificationsPermission();
      await androidPlugin.requestExactAlarmsPermission();
      return granted ?? true;
    }
    return true;
  }

  NotificationDetails _buildDetails(AppLanguage language) {
    final l10n = AppLocalizations.forLanguage(language);
    final androidDetails = AndroidNotificationDetails(
      _channelId,
      l10n.tr('notifChannelName'),
      channelDescription: l10n.tr('notifChannelDesc'),
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      enableVibration: true,
    );
    return NotificationDetails(android: androidDetails);
  }

  Future<void> scheduleTaskNotification(
    TodoItem task, {
    required bool globalEnabled,
    AppLanguage language = AppLanguage.en,
  }) async {
    await init();
    if (kIsWeb) return;

    await cancelTaskNotification(task);

    if (!globalEnabled || !task.reminderEnabled || task.isCompleted) {
      return;
    }

    final scheduledLocal = task.scheduledNotificationTime;
    final now = DateTime.now();
    if (!scheduledLocal.isAfter(now)) {
      return;
    }

    final l10n = AppLocalizations.forLanguage(language);
    final tzTime = tz.TZDateTime.from(scheduledLocal.toUtc(), tz.UTC);
    final timeStr = AppDateUtils.formatTime(
      task.reminderHour,
      task.reminderMinute,
    );
    final catLabel = l10n.categoryLabel(task.category);
    final body = task.reminderOffsetMinutes == 0
        ? l10n.tr('notifBodyOnTime', {'category': catLabel, 'time': timeStr})
        : l10n.tr('notifBodyOffset', {
            'category': catLabel,
            'time': timeStr,
            'offset': l10n.offsetLabel(task.reminderOffsetMinutes),
          });

    try {
      await _plugin.zonedSchedule(
        task.notificationId,
        task.title,
        body,
        tzTime,
        _buildDetails(language),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {
      try {
        await _plugin.zonedSchedule(
          task.notificationId,
          task.title,
          body,
          tzTime,
          _buildDetails(language),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (_) {
        // Ignore on unsupported platforms (e.g. unit tests)
      }
    }
  }

  Future<void> cancelTaskNotification(TodoItem task) async {
    await init();
    if (kIsWeb) return;
    try {
      await _plugin.cancel(task.notificationId);
    } catch (_) {}
  }

  Future<void> cancelAll() async {
    await init();
    if (kIsWeb) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  Future<void> rescheduleAll(
    List<TodoItem> tasks, {
    required bool globalEnabled,
    AppLanguage language = AppLanguage.en,
  }) async {
    await cancelAll();
    if (!globalEnabled) return;
    for (final task in tasks) {
      await scheduleTaskNotification(
        task,
        globalEnabled: globalEnabled,
        language: language,
      );
    }
  }

  Future<void> sendTestNotification({
    AppLanguage language = AppLanguage.en,
  }) async {
    await init();
    if (kIsWeb) return;
    await requestPermissions();
    final l10n = AppLocalizations.forLanguage(language);
    await _plugin.show(
      999999,
      l10n.tr('testNotificationTitle'),
      l10n.tr('testNotificationBody'),
      _buildDetails(language),
    );
  }
}
