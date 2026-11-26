import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/todo_item.dart';
import '../utils/date_utils.dart';

class TaskCard extends StatefulWidget {
  const TaskCard({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    this.onToggleSubtask,
    this.onStartFocus,
    this.showDateBadge = true,
  });

  final TodoItem item;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<String>? onToggleSubtask;
  final VoidCallback? onStartFocus;
  final bool showDateBadge;

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  bool _subtasksExpanded = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final isOverdue = item.isOverdueAt(DateTime.now());
    final priorityColor = item.priority.color(isDark);

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => widget.onDelete(),
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 22),
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isOverdue
                ? const Color(0xFFEF4444).withValues(alpha: 0.45)
                : theme.dividerColor,
          ),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.035),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onEdit,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Tasteful vertical priority accent strip
                    Container(
                      width: 4,
                      color: item.isCompleted
                          ? theme.dividerColor
                          : priorityColor.withValues(
                              alpha: item.priority == TaskPriority.low
                                  ? 0.45
                                  : 0.9,
                            ),
                    ),
                    Expanded(
                      child: Padding(
                        padding:
                            const EdgeInsetsDirectional.fromSTEB(14, 14, 10, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  onTap: widget.onToggle,
                                  behavior: HitTestBehavior.opaque,
                                  child: Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                      top: 1,
                                      end: 12,
                                    ),
                                    child: AnimatedScale(
                                      scale: item.isCompleted ? 1.05 : 1.0,
                                      duration:
                                          const Duration(milliseconds: 180),
                                      curve: Curves.easeOutBack,
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 200),
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: item.isCompleted
                                              ? primary
                                              : Colors.transparent,
                                          border: Border.all(
                                            color: item.isCompleted
                                                ? primary
                                                : isOverdue
                                                    ? const Color(0xFFEF4444)
                                                    : theme.colorScheme.outline
                                                        .withValues(
                                                            alpha: 0.75),
                                            width: 2,
                                          ),
                                        ),
                                        child: item.isCompleted
                                            ? const Icon(
                                                Icons.check_rounded,
                                                size: 15,
                                                color: Colors.white,
                                              )
                                            : null,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: -0.1,
                                          color: item.isCompleted
                                              ? theme.colorScheme.onSurface
                                                  .withValues(alpha: 0.45)
                                              : theme.colorScheme.onSurface,
                                          decoration: item.isCompleted
                                              ? TextDecoration.lineThrough
                                              : TextDecoration.none,
                                        ),
                                      ),
                                      if (item.note.trim().isNotEmpty) ...[
                                        const SizedBox(height: 3),
                                        Text(
                                          item.note,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: theme.colorScheme.onSurface
                                                .withValues(alpha: 0.6),
                                            height: 1.35,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 9),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          _CategoryPill(
                                            category: item.category,
                                            label:
                                                l10n.categoryLabel(item.category),
                                            isDark: isDark,
                                          ),
                                          if (item.priority ==
                                                  TaskPriority.high &&
                                              !item.isCompleted)
                                            _PriorityPill(
                                              label: l10n
                                                  .priorityLabel(item.priority),
                                              color: priorityColor,
                                              background:
                                                  item.priority.background(isDark),
                                            ),
                                          if (widget.showDateBadge)
                                            _MetaBadge(
                                              icon: Icons.calendar_today_rounded,
                                              label: AppDateUtils
                                                  .formatRelativeDate(
                                                item.dueDateOnly,
                                                l10n.language,
                                              ),
                                              color: isOverdue
                                                  ? const Color(0xFFEF4444)
                                                  : theme.colorScheme.onSurface
                                                      .withValues(alpha: 0.58),
                                            ),
                                          if (item.reminderEnabled)
                                            _MetaBadge(
                                              icon: Icons
                                                  .notifications_active_outlined,
                                              label: AppDateUtils.formatTime(
                                                item.reminderHour,
                                                item.reminderMinute,
                                              ),
                                              color: primary,
                                            ),
                                          if (item.recurrence !=
                                              RecurrenceRule.none)
                                            _MetaBadge(
                                              icon: Icons.repeat_rounded,
                                              label: l10n.recurrenceLabel(
                                                item.recurrence,
                                              ),
                                              color: theme.colorScheme.secondary,
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                if (!item.isCompleted &&
                                    widget.onStartFocus != null)
                                  IconButton(
                                    onPressed: widget.onStartFocus,
                                    icon: Icon(
                                      Icons.timer_outlined,
                                      size: 19,
                                      color: primary.withValues(alpha: 0.85),
                                    ),
                                    tooltip: l10n.tr('focusAction'),
                                    visualDensity: VisualDensity.compact,
                                  ),
                              ],
                            ),
                            if (item.hasSubtasks) ...[
                              const SizedBox(height: 10),
                              InkWell(
                                onTap: () => setState(
                                  () => _subtasksExpanded = !_subtasksExpanded,
                                ),
                                borderRadius: BorderRadius.circular(10),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                    horizontal: 2,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.checklist_rtl_rounded,
                                        size: 14,
                                        color: primary,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        l10n.tr('subtasksProgress', {
                                          'done':
                                              '${item.completedSubtaskCount}',
                                          'total': '${item.subtasks.length}',
                                        }),
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: theme.colorScheme.onSurface
                                              .withValues(alpha: 0.72),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          child: LinearProgressIndicator(
                                            value: item.subtaskProgress,
                                            minHeight: 5,
                                            backgroundColor: theme.dividerColor,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              primary,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Icon(
                                        _subtasksExpanded
                                            ? Icons.expand_less_rounded
                                            : Icons.expand_more_rounded,
                                        size: 18,
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.5),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              AnimatedCrossFade(
                                duration: const Duration(milliseconds: 200),
                                crossFadeState: _subtasksExpanded
                                    ? CrossFadeState.showSecond
                                    : CrossFadeState.showFirst,
                                firstChild: const SizedBox.shrink(),
                                secondChild: Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: 4,
                                    top: 6,
                                  ),
                                  child: Column(
                                    children: item.subtasks.map((sub) {
                                      return InkWell(
                                        onTap: () => widget.onToggleSubtask
                                            ?.call(sub.id),
                                        borderRadius: BorderRadius.circular(8),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 5,
                                            horizontal: 4,
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                sub.isCompleted
                                                    ? Icons
                                                        .check_circle_rounded
                                                    : Icons
                                                        .radio_button_unchecked_rounded,
                                                size: 16,
                                                color: sub.isCompleted
                                                    ? primary
                                                    : theme
                                                        .colorScheme.outline,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  sub.title,
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    color: sub.isCompleted
                                                        ? theme.colorScheme
                                                            .onSurface
                                                            .withValues(
                                                                alpha: 0.45)
                                                        : theme.colorScheme
                                                            .onSurface,
                                                    decoration: sub.isCompleted
                                                        ? TextDecoration
                                                            .lineThrough
                                                        : TextDecoration.none,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.category,
    required this.label,
    required this.isDark,
  });

  final TaskCategory category;
  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final fg = category.foreground(isDark);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: category.background(isDark),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(category.icon, size: 11.5, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _PriorityPill extends StatelessWidget {
  const _PriorityPill({
    required this.label,
    required this.color,
    required this.background,
  });

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flag_rounded, size: 11, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}
