import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../models/app_settings.dart';
import '../models/productivity_stats.dart';
import '../models/todo_item.dart';
import '../services/home_widget_service.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../utils/date_utils.dart';

class AppController extends ChangeNotifier {
  AppController({
    StorageService? storage,
    NotificationService? notifications,
    HomeWidgetService? homeWidget,
  })  : _storage = storage ?? StorageService(),
        _notifications = notifications ?? NotificationService(),
        _homeWidget = homeWidget ?? HomeWidgetService();

  final StorageService _storage;
  final NotificationService _notifications;
  final HomeWidgetService _homeWidget;

  List<TodoItem> _tasks = [];
  AppSettings _settings = const AppSettings();
  ProductivityStats _stats = const ProductivityStats();
  bool _isLoaded = false;

  List<TodoItem> get tasks => List.unmodifiable(_tasks);
  AppSettings get settings => _settings;
  ProductivityStats get stats => _stats;
  bool get isLoaded => _isLoaded;

  Future<void> initialize({bool requestNotificationPermission = true}) async {
    await _storage.init();
    await _notifications.init();

    _settings = await _storage.loadSettings();
    _stats = await _storage.loadStats();
    final isFirst = await _storage.isFirstRun();

    if (isFirst) {
      _tasks = _createInitialSampleTasks();
      _stats = _stats.recordCompletion(DateTime.now(), delta: 1);
      await _storage.saveTasks(_tasks);
      await _storage.saveStats(_stats);
      await _storage.markInitialized();
      if (requestNotificationPermission && _settings.notificationsEnabled) {
        await _notifications.requestPermissions();
      }
    } else {
      _tasks = await _storage.loadTasks();
    }

    _sortTasks();
    _isLoaded = true;
    notifyListeners();

    await _notifications.rescheduleAll(
      _tasks,
      globalEnabled: _settings.notificationsEnabled,
      language: _settings.language,
    );
    await _syncHomeWidget();
  }

  List<TodoItem> _createInitialSampleTasks() {
    final now = DateTime.now();
    final today = AppDateUtils.dateOnly(now);
    final l10n = AppLocalizations.forLanguage(_settings.language);
    return [
      TodoItem(
        id: 'sample_1',
        title: l10n.tr('sampleTask1Title'),
        note: l10n.tr('sampleTask1Note'),
        category: TaskCategory.is_,
        priority: TaskPriority.high,
        dueDate: today,
        isCompleted: true,
        completedAt: now,
      ),
      TodoItem(
        id: 'sample_2',
        title: l10n.tr('sampleTask2Title'),
        category: TaskCategory.alisveris,
        priority: TaskPriority.medium,
        dueDate: today,
        reminderEnabled: true,
        reminderHour: 18,
        reminderMinute: 30,
        subtasks: [
          SubtaskItem(
            id: 'sub_1',
            title: l10n.tr('sampleTask2Sub1'),
            isCompleted: true,
          ),
          SubtaskItem(
            id: 'sub_2',
            title: l10n.tr('sampleTask2Sub2'),
          ),
          SubtaskItem(
            id: 'sub_3',
            title: l10n.tr('sampleTask2Sub3'),
          ),
        ],
      ),
      TodoItem(
        id: 'sample_3',
        title: l10n.tr('sampleTask3Title'),
        category: TaskCategory.saglik,
        priority: TaskPriority.medium,
        recurrence: RecurrenceRule.daily,
        dueDate: today.add(const Duration(days: 1)),
        reminderEnabled: true,
        reminderHour: 19,
        reminderMinute: 0,
        reminderOffsetMinutes: 15,
      ),
      TodoItem(
        id: 'sample_4',
        title: l10n.tr('sampleTask4Title'),
        category: TaskCategory.kisisel,
        priority: TaskPriority.high,
        recurrence: RecurrenceRule.monthly,
        dueDate: today.add(const Duration(days: 3)),
        reminderEnabled: true,
        reminderHour: 10,
        reminderMinute: 0,
      ),
    ];
  }

  void _triggerHaptic({bool strong = false}) {
    if (!_settings.hapticsEnabled) return;
    if (strong) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  void triggerSelectionHaptic() {
    if (!_settings.hapticsEnabled) return;
    HapticFeedback.selectionClick();
  }

  void _sortTasks() {
    _tasks.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      final dateCmp = a.dueDateOnly.compareTo(b.dueDateOnly);
      if (dateCmp != 0) return dateCmp;
      final priorityCmp = a.priority.sortWeight.compareTo(b.priority.sortWeight);
      if (priorityCmp != 0) return priorityCmp;
      if (a.reminderEnabled != b.reminderEnabled) {
        return a.reminderEnabled ? -1 : 1;
      }
      final aMin = a.reminderHour * 60 + a.reminderMinute;
      final bMin = b.reminderHour * 60 + b.reminderMinute;
      return aMin.compareTo(bMin);
    });
  }

  List<TodoItem> _applyCompletedVisibility(Iterable<TodoItem> source) {
    if (_settings.showCompletedTasks) return source.toList();
    return source.where((t) => !t.isCompleted).toList();
  }

  List<TodoItem> get activeTasks =>
      _tasks.where((t) => !t.isCompleted).toList();

  List<TodoItem> get overdueTasks {
    final now = DateTime.now();
    return _tasks.where((t) => t.isOverdueAt(now)).toList();
  }

  List<TodoItem> get todayTasks {
    final now = DateTime.now();
    return _applyCompletedVisibility(_tasks.where((t) => t.isTodayAt(now)));
  }

  List<TodoItem> get upcomingTasks {
    final now = DateTime.now();
    return _applyCompletedVisibility(_tasks.where((t) => t.isUpcomingAt(now)));
  }

  List<TodoItem> tasksForDate(DateTime date) {
    final target = AppDateUtils.dateOnly(date);
    return _applyCompletedVisibility(
      _tasks.where((t) => AppDateUtils.isSameDay(t.dueDateOnly, target)),
    );
  }

  int taskCountForDate(DateTime date) {
    final target = AppDateUtils.dateOnly(date);
    return _tasks
        .where(
          (t) => AppDateUtils.isSameDay(t.dueDateOnly, target) && !t.isCompleted,
        )
        .length;
  }

  int get todayTotalCount {
    final now = DateTime.now();
    return _tasks.where((t) => t.isTodayAt(now)).length;
  }

  int get todayCompletedCount {
    final now = DateTime.now();
    return _tasks.where((t) => t.isTodayAt(now) && t.isCompleted).length;
  }

  bool get isTodayAllCompleted =>
      todayTotalCount > 0 && todayCompletedCount == todayTotalCount;

  int get completedCount => _tasks.where((t) => t.isCompleted).length;

  Map<TaskCategory, int> get activeCountByCategory {
    final map = <TaskCategory, int>{};
    for (final task in _tasks) {
      if (!task.isCompleted) {
        map[task.category] = (map[task.category] ?? 0) + 1;
      }
    }
    return map;
  }

  Future<void> _syncHomeWidget() async {
    await _homeWidget.syncTodayTasks(allTasks: _tasks, settings: _settings);
  }

  Future<void> addTask(TodoItem item) async {
    _tasks.add(item);
    _sortTasks();
    _triggerHaptic();
    notifyListeners();
    await _storage.saveTasks(_tasks);
    if (item.reminderEnabled && _settings.notificationsEnabled) {
      await _notifications.requestPermissions();
    }
    await _notifications.scheduleTaskNotification(
      item,
      globalEnabled: _settings.notificationsEnabled,
      language: _settings.language,
    );
    await _syncHomeWidget();
  }

  Future<void> updateTask(TodoItem updated) async {
    final index = _tasks.indexWhere((t) => t.id == updated.id);
    if (index == -1) return;
    _tasks[index] = updated;
    _sortTasks();
    notifyListeners();
    await _storage.saveTasks(_tasks);
    if (updated.reminderEnabled && _settings.notificationsEnabled) {
      await _notifications.requestPermissions();
    }
    await _notifications.scheduleTaskNotification(
      updated,
      globalEnabled: _settings.notificationsEnabled,
      language: _settings.language,
    );
    await _syncHomeWidget();
  }

  /// Toggles task completion. If a recurring task is completed, returns the
  /// newly scheduled next occurrence so the UI can inform the user.
  Future<TodoItem?> toggleTask(TodoItem item) async {
    final now = DateTime.now();
    final completing = !item.isCompleted;
    TodoItem? spawnedRecurring;

    final updated = item.copyWith(
      isCompleted: completing,
      completedAt: completing ? now : null,
      clearCompletedAt: !completing,
    );

    final index = _tasks.indexWhere((t) => t.id == item.id);
    if (index == -1) return null;
    _tasks[index] = updated;

    if (completing) {
      _stats = _stats.recordCompletion(now, delta: 1);
      final nextDate = item.recurrence.nextDueDate(item.dueDateOnly);
      if (nextDate != null) {
        spawnedRecurring = TodoItem(
          id: '${DateTime.now().microsecondsSinceEpoch}_rec',
          title: item.title,
          note: item.note,
          category: item.category,
          priority: item.priority,
          recurrence: item.recurrence,
          subtasks: item.subtasks
              .map((s) => s.copyWith(isCompleted: false))
              .toList(),
          dueDate: nextDate,
          reminderEnabled: item.reminderEnabled,
          reminderHour: item.reminderHour,
          reminderMinute: item.reminderMinute,
          reminderOffsetMinutes: item.reminderOffsetMinutes,
        );
        _tasks.add(spawnedRecurring);
      }
      _triggerHaptic(strong: isTodayAllCompleted);
    } else {
      final undoDay = item.completedAt ?? now;
      _stats = _stats.recordCompletion(undoDay, delta: -1);
      _triggerHaptic();
    }

    _sortTasks();
    notifyListeners();

    await _storage.saveTasks(_tasks);
    await _storage.saveStats(_stats);
    await _notifications.scheduleTaskNotification(
      updated,
      globalEnabled: _settings.notificationsEnabled,
      language: _settings.language,
    );
    if (spawnedRecurring != null) {
      await _notifications.scheduleTaskNotification(
        spawnedRecurring,
        globalEnabled: _settings.notificationsEnabled,
        language: _settings.language,
      );
    }
    await _syncHomeWidget();
    return spawnedRecurring;
  }

  Future<void> toggleSubtask(TodoItem task, String subtaskId) async {
    final updatedSubtasks = task.subtasks.map((s) {
      if (s.id == subtaskId) {
        return s.copyWith(isCompleted: !s.isCompleted);
      }
      return s;
    }).toList();

    _triggerHaptic();
    await updateTask(task.copyWith(subtasks: updatedSubtasks));
  }

  Future<void> deleteTask(TodoItem item) async {
    _tasks.removeWhere((t) => t.id == item.id);
    _triggerHaptic();
    notifyListeners();
    await _storage.saveTasks(_tasks);
    await _notifications.cancelTaskNotification(item);
    await _syncHomeWidget();
  }

  Future<void> restoreTask(TodoItem item) async {
    if (_tasks.any((t) => t.id == item.id)) return;
    _tasks.add(item);
    _sortTasks();
    notifyListeners();
    await _storage.saveTasks(_tasks);
    await _notifications.scheduleTaskNotification(
      item,
      globalEnabled: _settings.notificationsEnabled,
      language: _settings.language,
    );
    await _syncHomeWidget();
  }

  Future<void> clearCompleted() async {
    final completed = _tasks.where((t) => t.isCompleted).toList();
    _tasks.removeWhere((t) => t.isCompleted);
    _triggerHaptic();
    notifyListeners();
    await _storage.saveTasks(_tasks);
    for (final task in completed) {
      await _notifications.cancelTaskNotification(task);
    }
    await _syncHomeWidget();
  }

  Future<void> recordFocusSession(int minutes) async {
    _stats = _stats.recordFocusSession(minutes);
    _triggerHaptic(strong: true);
    notifyListeners();
    await _storage.saveStats(_stats);
  }

  Future<void> updateSettings(AppSettings newSettings) async {
    final notifChanged =
        newSettings.notificationsEnabled != _settings.notificationsEnabled;
    final langChanged = newSettings.language != _settings.language;
    final accentChanged = newSettings.accent != _settings.accent;

    _settings = newSettings;
    notifyListeners();
    await _storage.saveSettings(_settings);

    if (notifChanged || langChanged) {
      if (notifChanged && _settings.notificationsEnabled) {
        await _notifications.requestPermissions();
      }
      await _notifications.rescheduleAll(
        _tasks,
        globalEnabled: _settings.notificationsEnabled,
        language: _settings.language,
      );
    }
    if (langChanged || accentChanged) {
      await _syncHomeWidget();
    }
  }

  Future<void> requestNotificationPermissions() async {
    await _notifications.requestPermissions();
  }

  Future<void> sendTestNotification() async {
    await _notifications.sendTestNotification(language: _settings.language);
  }
}
