import 'package:flutter/material.dart';

enum TaskCategory {
  genel(
    'Genel',
    Icons.layers_outlined,
    Color(0xFF4F46E5),
    Color(0xFFEEF2FF),
    Color(0xFFA5B4FC),
    Color(0xFF23254A),
  ),
  is_(
    'İş',
    Icons.work_outline_rounded,
    Color(0xFF0284C7),
    Color(0xFFE0F2FE),
    Color(0xFF7DD3FC),
    Color(0xFF172E40),
  ),
  kisisel(
    'Kişisel',
    Icons.person_outline_rounded,
    Color(0xFF059669),
    Color(0xFFD1FAE5),
    Color(0xFF6EE7B7),
    Color(0xFF14352B),
  ),
  alisveris(
    'Alışveriş',
    Icons.shopping_bag_outlined,
    Color(0xFFD97706),
    Color(0xFFFEF3C7),
    Color(0xFFFCD34D),
    Color(0xFF3B2D14),
  ),
  saglik(
    'Sağlık',
    Icons.favorite_border_rounded,
    Color(0xFFDB2777),
    Color(0xFFFCE7F3),
    Color(0xFFF9A8D4),
    Color(0xFF3C1B2E),
  );

  const TaskCategory(
    this.label,
    this.icon,
    this.lightForeground,
    this.lightBackground,
    this.darkForeground,
    this.darkBackground,
  );

  final String label;
  final IconData icon;
  final Color lightForeground;
  final Color lightBackground;
  final Color darkForeground;
  final Color darkBackground;

  Color foreground(bool isDark) => isDark ? darkForeground : lightForeground;
  Color background(bool isDark) => isDark ? darkBackground : lightBackground;

  static TaskCategory fromName(String? name) {
    for (final value in TaskCategory.values) {
      if (value.name == name) return value;
    }
    return TaskCategory.genel;
  }
}

enum TaskPriority {
  low(
    Color(0xFF64748B),
    Color(0xFFF1F5F9),
    Color(0xFF94A3B8),
    Color(0xFF1E293B),
  ),
  medium(
    Color(0xFFD97706),
    Color(0xFFFEF3C7),
    Color(0xFFFBBF24),
    Color(0xFF3B2D14),
  ),
  high(
    Color(0xFFDC2626),
    Color(0xFFFEE2E2),
    Color(0xFFF87171),
    Color(0xFF3F1D22),
  );

  const TaskPriority(
    this.lightColor,
    this.lightBg,
    this.darkColor,
    this.darkBg,
  );

  final Color lightColor;
  final Color lightBg;
  final Color darkColor;
  final Color darkBg;

  Color color(bool isDark) => isDark ? darkColor : lightColor;
  Color background(bool isDark) => isDark ? darkBg : lightBg;

  int get sortWeight => switch (this) {
        TaskPriority.high => 0,
        TaskPriority.medium => 1,
        TaskPriority.low => 2,
      };

  static TaskPriority fromName(String? name) {
    for (final value in TaskPriority.values) {
      if (value.name == name) return value;
    }
    return TaskPriority.medium;
  }
}

enum RecurrenceRule {
  none,
  daily,
  weekdays,
  weekly,
  monthly;

  DateTime? nextDueDate(DateTime current) {
    final base = DateTime(current.year, current.month, current.day);
    switch (this) {
      case RecurrenceRule.none:
        return null;
      case RecurrenceRule.daily:
        return base.add(const Duration(days: 1));
      case RecurrenceRule.weekdays:
        var next = base.add(const Duration(days: 1));
        while (next.weekday == DateTime.saturday ||
            next.weekday == DateTime.sunday) {
          next = next.add(const Duration(days: 1));
        }
        return next;
      case RecurrenceRule.weekly:
        return base.add(const Duration(days: 7));
      case RecurrenceRule.monthly:
        final nextMonth = DateTime(base.year, base.month + 1, 1);
        final maxDay =
            DateTime(nextMonth.year, nextMonth.month + 1, 0).day;
        return DateTime(
          nextMonth.year,
          nextMonth.month,
          base.day.clamp(1, maxDay),
        );
    }
  }

  static RecurrenceRule fromName(String? name) {
    for (final value in RecurrenceRule.values) {
      if (value.name == name) return value;
    }
    return RecurrenceRule.none;
  }
}

class SubtaskItem {
  const SubtaskItem({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final bool isCompleted;

  SubtaskItem copyWith({
    String? id,
    String? title,
    bool? isCompleted,
  }) {
    return SubtaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isCompleted': isCompleted,
      };

  factory SubtaskItem.fromJson(Map<String, dynamic> json) {
    return SubtaskItem(
      id: json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: json['title'] as String? ?? '',
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}

class TodoItem {
  TodoItem({
    required this.id,
    required this.title,
    required this.dueDate,
    this.note = '',
    this.category = TaskCategory.genel,
    this.priority = TaskPriority.medium,
    this.recurrence = RecurrenceRule.none,
    this.subtasks = const [],
    this.isCompleted = false,
    this.completedAt,
    this.reminderEnabled = false,
    this.reminderHour = 9,
    this.reminderMinute = 0,
    this.reminderOffsetMinutes = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final String title;
  final String note;
  final TaskCategory category;
  final TaskPriority priority;
  final RecurrenceRule recurrence;
  final List<SubtaskItem> subtasks;
  final DateTime dueDate;
  final bool isCompleted;
  final DateTime? completedAt;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final int reminderOffsetMinutes;
  final DateTime createdAt;

  DateTime get dueDateOnly => DateTime(dueDate.year, dueDate.month, dueDate.day);

  DateTime get targetDateTime => DateTime(
        dueDate.year,
        dueDate.month,
        dueDate.day,
        reminderHour,
        reminderMinute,
      );

  DateTime get scheduledNotificationTime =>
      targetDateTime.subtract(Duration(minutes: reminderOffsetMinutes));

  int get notificationId => id.hashCode & 0x7FFFFFFF;

  bool get hasSubtasks => subtasks.isNotEmpty;
  int get completedSubtaskCount =>
      subtasks.where((s) => s.isCompleted).length;
  double get subtaskProgress =>
      subtasks.isEmpty ? 0.0 : completedSubtaskCount / subtasks.length;

  bool isOverdueAt(DateTime now) {
    if (isCompleted) return false;
    final today = DateTime(now.year, now.month, now.day);
    return dueDateOnly.isBefore(today);
  }

  bool isTodayAt(DateTime now) {
    return dueDate.year == now.year &&
        dueDate.month == now.month &&
        dueDate.day == now.day;
  }

  bool isUpcomingAt(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return dueDateOnly.isAfter(today);
  }

  TodoItem copyWith({
    String? id,
    String? title,
    String? note,
    TaskCategory? category,
    TaskPriority? priority,
    RecurrenceRule? recurrence,
    List<SubtaskItem>? subtasks,
    DateTime? dueDate,
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    int? reminderOffsetMinutes,
    DateTime? createdAt,
  }) {
    return TodoItem(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      recurrence: recurrence ?? this.recurrence,
      subtasks: subtasks ?? this.subtasks,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt:
          clearCompletedAt ? null : (completedAt ?? this.completedAt),
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      reminderOffsetMinutes:
          reminderOffsetMinutes ?? this.reminderOffsetMinutes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'note': note,
      'category': category.name,
      'priority': priority.name,
      'recurrence': recurrence.name,
      'subtasks': subtasks.map((s) => s.toJson()).toList(),
      'dueDate': dueDateOnly.toIso8601String(),
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
      'reminderEnabled': reminderEnabled,
      'reminderHour': reminderHour,
      'reminderMinute': reminderMinute,
      'reminderOffsetMinutes': reminderOffsetMinutes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory TodoItem.fromJson(Map<String, dynamic> json) {
    final parsedDue = DateTime.tryParse(json['dueDate'] as String? ?? '');
    final parsedCreated = DateTime.tryParse(json['createdAt'] as String? ?? '');
    final parsedCompleted =
        DateTime.tryParse(json['completedAt'] as String? ?? '');
    final now = DateTime.now();

    final rawSubtasks = json['subtasks'] as List<dynamic>? ?? const [];
    final subtasks = rawSubtasks
        .whereType<Map<String, dynamic>>()
        .map(SubtaskItem.fromJson)
        .toList();

    return TodoItem(
      id: json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: json['title'] as String? ?? '',
      note: json['note'] as String? ?? '',
      category: TaskCategory.fromName(json['category'] as String?),
      priority: TaskPriority.fromName(json['priority'] as String?),
      recurrence: RecurrenceRule.fromName(json['recurrence'] as String?),
      subtasks: subtasks,
      dueDate: parsedDue ?? DateTime(now.year, now.month, now.day),
      isCompleted: json['isCompleted'] as bool? ?? false,
      completedAt: parsedCompleted,
      reminderEnabled: json['reminderEnabled'] as bool? ?? false,
      reminderHour: json['reminderHour'] as int? ?? 9,
      reminderMinute: json['reminderMinute'] as int? ?? 0,
      reminderOffsetMinutes: json['reminderOffsetMinutes'] as int? ?? 0,
      createdAt: parsedCreated ?? now,
    );
  }
}
