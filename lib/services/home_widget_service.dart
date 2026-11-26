import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../models/app_settings.dart';
import '../models/todo_item.dart';
import '../utils/date_utils.dart';

class HomeWidgetService {
  static const MethodChannel _channel =
      MethodChannel('com.example.todo_app/widget');

  Future<void> syncTodayTasks({
    required List<TodoItem> allTasks,
    required AppSettings settings,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    final now = DateTime.now();
    final l10n = AppLocalizations.forLanguage(settings.language);
    final todayTasks = allTasks.where((t) => t.isTodayAt(now)).toList();
    final completedCount = todayTasks.where((t) => t.isCompleted).length;
    final activeToday = todayTasks.where((t) => !t.isCompleted).toList();

    final displayLines = <String>[];
    for (final task in activeToday.take(4)) {
      final timePart = task.reminderEnabled
          ? ' (${AppDateUtils.formatTime(task.reminderHour, task.reminderMinute)})'
          : '';
      displayLines.add('• ${task.title}$timePart');
    }

    final remaining = activeToday.length - displayLines.length;
    if (remaining > 0) {
      displayLines.add(l10n.tr('widgetMore', {'count': '$remaining'}));
    }

    final payload = {
      'title': l10n.tr('widgetTitle'),
      'date': AppDateUtils.formatShortDate(now, settings.language),
      'progress': '$completedCount/${todayTasks.length}',
      'lines': displayLines.join('\n'),
      'emptyText': l10n.tr('widgetEmpty'),
      'accentArgb': settings.accent.lightPrimary.toARGB32(),
    };

    try {
      await _channel
          .invokeMethod<void>('updateWidget', payload)
          .timeout(const Duration(milliseconds: 500));
    } catch (_) {
      // Safe no-op in tests or if platform channel is unavailable
    }
  }
}
