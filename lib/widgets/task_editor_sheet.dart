import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/app_settings.dart';
import '../models/todo_item.dart';
import '../utils/date_utils.dart';

Future<TodoItem?> showTaskEditorSheet({
  required BuildContext context,
  required AppSettings settings,
  TodoItem? existingTask,
  DateTime? initialDate,
}) {
  return showModalBottomSheet<TodoItem>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => _TaskEditorSheet(
      settings: settings,
      existingTask: existingTask,
      initialDate: initialDate,
    ),
  );
}

class _TaskEditorSheet extends StatefulWidget {
  const _TaskEditorSheet({
    required this.settings,
    this.existingTask,
    this.initialDate,
  });

  final AppSettings settings;
  final TodoItem? existingTask;
  final DateTime? initialDate;

  @override
  State<_TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends State<_TaskEditorSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  final TextEditingController _subtaskController = TextEditingController();

  late TaskCategory _category;
  late TaskPriority _priority;
  late RecurrenceRule _recurrence;
  late List<SubtaskItem> _subtasks;
  late DateTime _dueDate;
  late bool _reminderEnabled;
  late TimeOfDay _reminderTime;
  late int _reminderOffsetMinutes;

  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    final task = widget.existingTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _noteController = TextEditingController(text: task?.note ?? '');
    _category = task?.category ?? TaskCategory.genel;
    _priority = task?.priority ?? TaskPriority.medium;
    _recurrence = task?.recurrence ?? RecurrenceRule.none;
    _subtasks = List<SubtaskItem>.from(task?.subtasks ?? const []);
    _dueDate = AppDateUtils.dateOnly(
      task?.dueDate ?? widget.initialDate ?? DateTime.now(),
    );
    _reminderEnabled = task?.reminderEnabled ?? false;
    _reminderTime = TimeOfDay(
      hour: task?.reminderHour ?? widget.settings.defaultReminderHour,
      minute: task?.reminderMinute ?? widget.settings.defaultReminderMinute,
    );
    _reminderOffsetMinutes = task?.reminderOffsetMinutes ??
        widget.settings.defaultReminderOffsetMinutes;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    _subtaskController.dispose();
    super.dispose();
  }

  void _addSubtask() {
    final text = _subtaskController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _subtasks.add(
        SubtaskItem(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: text,
        ),
      );
      _subtaskController.clear();
    });
  }

  Future<void> _pickDate() async {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
      helpText: l10n.tr('pickDateHelp'),
      cancelText: l10n.tr('cancel'),
      confirmText: l10n.tr('select'),
    );
    if (picked != null) {
      setState(() => _dueDate = AppDateUtils.dateOnly(picked));
    }
  }

  Future<void> _pickTime() async {
    final l10n = AppLocalizations.of(context);
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
      helpText: l10n.tr('pickTimeHelp'),
      cancelText: l10n.tr('cancel'),
      confirmText: l10n.tr('select'),
    );
    if (picked != null) {
      setState(() => _reminderTime = picked);
    }
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.tr('titleRequiredError'))),
      );
      return;
    }

    if (_subtaskController.text.trim().isNotEmpty) {
      _addSubtask();
    }

    final existing = widget.existingTask;
    final result = (existing ??
            TodoItem(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              title: title,
              dueDate: _dueDate,
            ))
        .copyWith(
      title: title,
      note: _noteController.text.trim(),
      category: _category,
      priority: _priority,
      recurrence: _recurrence,
      subtasks: _subtasks,
      dueDate: _dueDate,
      reminderEnabled: _reminderEnabled,
      reminderHour: _reminderTime.hour,
      reminderMinute: _reminderTime.minute,
      reminderOffsetMinutes: _reminderOffsetMinutes,
    );

    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final today = AppDateUtils.dateOnly(DateTime.now());
    final tomorrow = today.add(const Duration(days: 1));
    final nextWeek = today.add(const Duration(days: 7));

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: theme.dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _isEditing ? l10n.tr('editTask') : l10n.tr('newTask'),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _titleController,
            autofocus: !_isEditing,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              hintText: l10n.tr('taskTitleHint'),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _noteController,
            maxLines: 2,
            minLines: 1,
            decoration: InputDecoration(
              hintText: l10n.tr('taskNoteHint'),
            ),
          ),
          const SizedBox(height: 16),
          // Priority
          Text(
            l10n.tr('priorityLabel'),
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: TaskPriority.values.map((priority) {
              final selected = _priority == priority;
              final pColor = priority.color(isDark);
              return Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    end: priority == TaskPriority.high ? 0 : 8,
                  ),
                  child: InkWell(
                    onTap: () => setState(() => _priority = priority),
                    borderRadius: BorderRadius.circular(13),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? priority.background(isDark)
                            : theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: selected
                              ? pColor.withValues(alpha: 0.65)
                              : Colors.transparent,
                          width: 1.4,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: pColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            l10n.priorityLabel(priority),
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected
                                  ? pColor
                                  : theme.colorScheme.onSurface
                                      .withValues(alpha: 0.78),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          // Date
          Text(
            l10n.tr('dateLabel'),
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _QuickDateChip(
                label: l10n.tr('today'),
                selected: AppDateUtils.isSameDay(_dueDate, today),
                onTap: () => setState(() => _dueDate = today),
              ),
              _QuickDateChip(
                label: l10n.tr('tomorrow'),
                selected: AppDateUtils.isSameDay(_dueDate, tomorrow),
                onTap: () => setState(() => _dueDate = tomorrow),
              ),
              _QuickDateChip(
                label: l10n.tr('nextWeek'),
                selected: AppDateUtils.isSameDay(_dueDate, nextWeek),
                onTap: () => setState(() => _dueDate = nextWeek),
              ),
              ActionChip(
                avatar: const Icon(Icons.calendar_month_rounded, size: 16),
                label: Text(
                  AppDateUtils.formatRelativeDate(_dueDate, l10n.language),
                ),
                onPressed: _pickDate,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Repeat
          Text(
            l10n.tr('repeatLabel'),
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: RecurrenceRule.values.map((rule) {
              final selected = _recurrence == rule;
              return ChoiceChip(
                label: Text(l10n.recurrenceLabel(rule)),
                selected: selected,
                onSelected: (_) => setState(() => _recurrence = rule),
                showCheckmark: false,
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          // Category
          Text(
            l10n.tr('categoryLabel'),
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: TaskCategory.values.map((category) {
              final selected = _category == category;
              return ChoiceChip(
                avatar: Icon(
                  category.icon,
                  size: 16,
                  color: selected
                      ? category.foreground(isDark)
                      : theme.colorScheme.onSurface.withValues(alpha: 0.65),
                ),
                label: Text(l10n.categoryLabel(category)),
                selected: selected,
                onSelected: (_) => setState(() => _category = category),
                selectedColor: category.background(isDark),
                showCheckmark: false,
                labelStyle: TextStyle(
                  color: selected
                      ? category.foreground(isDark)
                      : theme.colorScheme.onSurface.withValues(alpha: 0.78),
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
                side: BorderSide(
                  color: selected
                      ? category.foreground(isDark).withValues(alpha: 0.45)
                      : theme.dividerColor,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          // Subtasks
          Text(
            l10n.tr('subtasksLabel'),
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                for (var i = 0; i < _subtasks.length; i++)
                  Row(
                    children: [
                      Checkbox(
                        value: _subtasks[i].isCompleted,
                        visualDensity: VisualDensity.compact,
                        onChanged: (v) {
                          setState(() {
                            _subtasks[i] = _subtasks[i]
                                .copyWith(isCompleted: v ?? false);
                          });
                        },
                      ),
                      Expanded(
                        child: Text(
                          _subtasks[i].title,
                          style: TextStyle(
                            fontSize: 13.5,
                            decoration: _subtasks[i].isCompleted
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 17),
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          setState(() => _subtasks.removeAt(i));
                        },
                      ),
                    ],
                  ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _subtaskController,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _addSubtask(),
                        decoration: InputDecoration(
                          hintText: l10n.tr('addSubtaskHint'),
                          filled: true,
                          fillColor: theme.colorScheme.surface,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      onPressed: _addSubtask,
                      icon: const Icon(Icons.add_rounded, size: 20),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Reminder Notification
          Material(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.tr('reminderNotification'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      _reminderEnabled
                          ? '${AppDateUtils.formatTime(_reminderTime.hour, _reminderTime.minute)} • ${l10n.offsetLabel(_reminderOffsetMinutes)}'
                          : l10n.tr('reminderOff'),
                      style: const TextStyle(fontSize: 12),
                    ),
                    value: _reminderEnabled,
                    onChanged: (v) => setState(() => _reminderEnabled = v),
                  ),
                  if (_reminderEnabled) ...[
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: const Icon(Icons.access_time_rounded, size: 20),
                      title: Text(l10n.tr('reminderTime')),
                      trailing: TextButton(
                        onPressed: _pickTime,
                        child: Text(
                          AppDateUtils.formatTime(
                            _reminderTime.hour,
                            _reminderTime.minute,
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: const Icon(
                        Icons.notifications_paused_outlined,
                        size: 20,
                      ),
                      title: Text(l10n.tr('reminderTiming')),
                      trailing: DropdownButton<int>(
                        value: _reminderOffsetMinutes,
                        underline: const SizedBox.shrink(),
                        items: AppDateUtils.reminderOffsetOptions
                            .map(
                              (m) => DropdownMenuItem(
                                value: m,
                                child: Text(l10n.offsetLabel(m)),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _reminderOffsetMinutes = val);
                          }
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                _isEditing ? l10n.tr('saveChanges') : l10n.tr('addTaskButton'),
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickDateChip extends StatelessWidget {
  const _QuickDateChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
    );
  }
}
