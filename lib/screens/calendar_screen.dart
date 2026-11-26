import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/todo_item.dart';
import '../state/app_controller.dart';
import '../utils/date_utils.dart';
import '../widgets/ambient_header_backdrop.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_card.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.controller,
    required this.selectedDate,
    required this.onDateSelected,
    required this.onAddTaskForDate,
    required this.onEditTask,
    required this.onToggleTask,
    required this.onDeleteTask,
    required this.onOpenFocus,
  });

  final AppController controller;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<DateTime> onAddTaskForDate;
  final ValueChanged<TodoItem> onEditTask;
  final ValueChanged<TodoItem> onToggleTask;
  final ValueChanged<TodoItem> onDeleteTask;
  final ValueChanged<TodoItem?> onOpenFocus;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _focusedMonth;

  @override
  void initState() {
    super.initState();
    _focusedMonth =
        DateTime(widget.selectedDate.year, widget.selectedDate.month);
  }

  void _changeMonth(int delta) {
    widget.controller.triggerSelectionHaptic();
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + delta);
    });
  }

  void _goToToday() {
    widget.controller.triggerSelectionHaptic();
    final today = AppDateUtils.dateOnly(DateTime.now());
    setState(() {
      _focusedMonth = DateTime(today.year, today.month);
    });
    widget.onDateSelected(today);
  }

  List<DateTime?> _buildMonthCells(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingEmpty = firstDay.weekday - 1;

    final cells = <DateTime?>[];
    for (var i = 0; i < leadingEmpty; i++) {
      cells.add(null);
    }
    for (var day = 1; day <= daysInMonth; day++) {
      cells.add(DateTime(month.year, month.month, day));
    }
    return cells;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final today = AppDateUtils.dateOnly(DateTime.now());
    final cells = _buildMonthCells(_focusedMonth);
    final selectedTasks = widget.controller.tasksForDate(widget.selectedDate);

    return AmbientHeaderBackdrop(
      accent: widget.controller.settings.accent,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 14, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.tr('calendarTitle'),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                      ),
                    ),
                  ),
                  FilledButton.tonal(
                    onPressed: _goToToday,
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(l10n.tr('today')),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () => _changeMonth(-1),
                            icon: Icon(
                              isRtl
                                  ? Icons.chevron_right_rounded
                                  : Icons.chevron_left_rounded,
                            ),
                            tooltip: l10n.tr('previousMonth'),
                          ),
                          Text(
                            AppDateUtils.formatMonthYear(
                              _focusedMonth,
                              l10n.language,
                            ),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          IconButton(
                            onPressed: () => _changeMonth(1),
                            icon: Icon(
                              isRtl
                                  ? Icons.chevron_left_rounded
                                  : Icons.chevron_right_rounded,
                            ),
                            tooltip: l10n.tr('nextMonth'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: List.generate(7, (index) {
                          return Expanded(
                            child: Center(
                              child: Text(
                                AppDateUtils.weekdayShort(
                                  index + 1,
                                  l10n.language,
                                ),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.52),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 8),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: cells.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 4,
                          crossAxisSpacing: 4,
                          childAspectRatio: 1.05,
                        ),
                        itemBuilder: (context, index) {
                          final date = cells[index];
                          if (date == null) return const SizedBox.shrink();

                          final isSelected =
                              AppDateUtils.isSameDay(date, widget.selectedDate);
                          final isToday = AppDateUtils.isSameDay(date, today);
                          final activeCount =
                              widget.controller.taskCountForDate(date);

                          return InkWell(
                            onTap: () {
                              widget.controller.triggerSelectionHaptic();
                              widget.onDateSelected(date);
                            },
                            borderRadius: BorderRadius.circular(13),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : isToday
                                        ? theme.colorScheme.primary
                                            .withValues(alpha: 0.13)
                                        : Colors.transparent,
                                borderRadius: BorderRadius.circular(13),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: theme.colorScheme.primary
                                              .withValues(alpha: 0.3),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '${date.day}',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: isSelected || isToday
                                          ? FontWeight.w800
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? Colors.white
                                          : isToday
                                              ? theme.colorScheme.primary
                                              : theme.colorScheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  if (activeCount > 0)
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: List.generate(
                                        activeCount.clamp(1, 3),
                                        (_) => Container(
                                          width: 4.5,
                                          height: 4.5,
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? Colors.white
                                                : theme.colorScheme.primary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                    )
                                  else
                                    const SizedBox(height: 4.5),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      AppDateUtils.formatFullDate(
                        widget.selectedDate,
                        l10n.language,
                      ),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    l10n.tr('taskCount', {'count': '${selectedTasks.length}'}),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.55),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: selectedTasks.isEmpty
                  ? EmptyStateView(
                      icon: Icons.event_available_rounded,
                      title: l10n.tr('emptyDayTitle'),
                      subtitle: l10n.tr('emptyDaySubtitle'),
                      actionLabel: l10n.tr('addTaskForDay'),
                      onAction: () =>
                          widget.onAddTaskForDate(widget.selectedDate),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                      itemCount: selectedTasks.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final task = selectedTasks[index];
                        return TaskCard(
                          item: task,
                          showDateBadge: false,
                          onToggle: () => widget.onToggleTask(task),
                          onEdit: () => widget.onEditTask(task),
                          onDelete: () => widget.onDeleteTask(task),
                          onToggleSubtask: (subId) =>
                              widget.controller.toggleSubtask(task, subId),
                          onStartFocus: () => widget.onOpenFocus(task),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
