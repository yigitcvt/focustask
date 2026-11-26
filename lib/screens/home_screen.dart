import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/todo_item.dart';
import '../state/app_controller.dart';
import '../utils/date_utils.dart';
import '../widgets/ambient_header_backdrop.dart';
import '../widgets/empty_state.dart';
import '../widgets/hero_progress_card.dart';
import '../widgets/task_card.dart';

enum HomeSectionFilter {
  all('filterAll'),
  today('filterToday'),
  upcoming('filterUpcoming'),
  overdue('filterOverdue');

  const HomeSectionFilter(this.labelKey);
  final String labelKey;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onAddTask,
    required this.onEditTask,
    required this.onToggleTask,
    required this.onDeleteTask,
    required this.onOpenFocus,
  });

  final AppController controller;
  final VoidCallback onAddTask;
  final ValueChanged<TodoItem> onEditTask;
  final ValueChanged<TodoItem> onToggleTask;
  final ValueChanged<TodoItem> onDeleteTask;
  final ValueChanged<TodoItem?> onOpenFocus;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HomeSectionFilter _filter = HomeSectionFilter.all;
  TaskCategory? _selectedCategory;
  bool _searchVisible = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TodoItem> _applyFilters(List<TodoItem> list) {
    final query = _searchQuery.trim().toLowerCase();
    return list.where((task) {
      if (_selectedCategory != null && task.category != _selectedCategory) {
        return false;
      }
      if (query.isNotEmpty) {
        final inTitle = task.title.toLowerCase().contains(query);
        final inNote = task.note.toLowerCase().contains(query);
        final inSub =
            task.subtasks.any((s) => s.title.toLowerCase().contains(query));
        if (!inTitle && !inNote && !inSub) return false;
      }
      return true;
    }).toList();
  }

  bool get _hasActiveQueryOrCategory =>
      _selectedCategory != null || _searchQuery.trim().isNotEmpty;

  void _resetSearchAndCategory() {
    setState(() {
      _selectedCategory = null;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final controller = widget.controller;
    final accent = controller.settings.accent;

    final rawOverdue = controller.overdueTasks;
    final rawToday = controller.todayTasks;
    final rawUpcoming = controller.upcomingTasks;

    final overdue = _applyFilters(rawOverdue);
    final today = _applyFilters(rawToday);
    final upcoming = _applyFilters(rawUpcoming);

    final showOverdue =
        (_filter == HomeSectionFilter.all ||
            _filter == HomeSectionFilter.overdue) &&
        overdue.isNotEmpty;
    final showToday = _filter == HomeSectionFilter.all ||
        _filter == HomeSectionFilter.today;
    final showUpcoming = _filter == HomeSectionFilter.all ||
        _filter == HomeSectionFilter.upcoming;

    final hasVisibleTasks = (showOverdue && overdue.isNotEmpty) ||
        (showToday && today.isNotEmpty) ||
        (showUpcoming && upcoming.isNotEmpty);

    return AmbientHeaderBackdrop(
      accent: accent,
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 16, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppDateUtils.formatFullDate(
                              DateTime.now(),
                              l10n.language,
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.6),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.tr('appTitle'),
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _HeaderIconButton(
                      icon: _searchVisible
                          ? Icons.close_rounded
                          : Icons.search_rounded,
                      active: _searchVisible || _searchQuery.isNotEmpty,
                      tooltip: l10n.tr('searchHint'),
                      onTap: () {
                        controller.triggerSelectionHaptic();
                        setState(() {
                          _searchVisible = !_searchVisible;
                          if (!_searchVisible) {
                            _searchQuery = '';
                            _searchController.clear();
                          }
                        });
                      },
                    ),
                    const SizedBox(width: 8),
                    _HeaderIconButton(
                      icon: Icons.timer_outlined,
                      tooltip: l10n.tr('focusTitle'),
                      onTap: () => widget.onOpenFocus(null),
                    ),
                  ],
                ),
              ),
            ),
            // Expandable Search Bar
            SliverToBoxAdapter(
              child: AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: _searchVisible
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                        child: TextField(
                          controller: _searchController,
                          autofocus: true,
                          onChanged: (v) => setState(() => _searchQuery = v),
                          decoration: InputDecoration(
                            hintText: l10n.tr('searchHint'),
                            prefixIcon: const Icon(Icons.search_rounded, size: 20),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close_rounded, size: 18),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                  )
                                : null,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
            // Hero Progress & Streak Card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: HeroProgressCard(
                  accent: accent,
                  completed: controller.todayCompletedCount,
                  total: controller.todayTotalCount,
                  overdueCount: rawOverdue.length,
                  streakDays: controller.stats.currentStreak(),
                ),
              ),
            ),
            // Section Filters
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 6),
                child: Row(
                  children: HomeSectionFilter.values.map((filter) {
                    final selected = _filter == filter;
                    final count = switch (filter) {
                      HomeSectionFilter.all =>
                        overdue.length + today.length + upcoming.length,
                      HomeSectionFilter.today => today.length,
                      HomeSectionFilter.upcoming => upcoming.length,
                      HomeSectionFilter.overdue => overdue.length,
                    };
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text('${l10n.tr(filter.labelKey)} ($count)'),
                        selected: selected,
                        onSelected: (_) {
                          controller.triggerSelectionHaptic();
                          setState(() => _filter = filter);
                        },
                        showCheckmark: false,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            // Category Quick Filters
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.fromSTEB(20, 2, 20, 8),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: FilterChip(
                        label: Text(l10n.tr('allCategories')),
                        selected: _selectedCategory == null,
                        showCheckmark: false,
                        visualDensity: VisualDensity.compact,
                        onSelected: (_) {
                          controller.triggerSelectionHaptic();
                          setState(() => _selectedCategory = null);
                        },
                      ),
                    ),
                    ...TaskCategory.values.map((cat) {
                      final selected = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(end: 6),
                        child: FilterChip(
                          avatar: Icon(
                            cat.icon,
                            size: 14,
                            color: selected
                                ? cat.foreground(isDark)
                                : theme.colorScheme.onSurface
                                    .withValues(alpha: 0.6),
                          ),
                          label: Text(l10n.categoryLabel(cat)),
                          selected: selected,
                          selectedColor: cat.background(isDark),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? cat.foreground(isDark)
                                : theme.colorScheme.onSurface
                                    .withValues(alpha: 0.78),
                          ),
                          showCheckmark: false,
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) {
                            controller.triggerSelectionHaptic();
                            setState(
                              () => _selectedCategory = selected ? null : cat,
                            );
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            if (!hasVisibleTasks)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _hasActiveQueryOrCategory
                    ? EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: l10n.tr('noSearchMatchesTitle'),
                        subtitle: l10n.tr('noSearchMatchesSubtitle'),
                        actionLabel: l10n.tr('resetFilters'),
                        onAction: _resetSearchAndCategory,
                      )
                    : EmptyStateView(
                        icon: Icons.check_circle_outline_rounded,
                        title: _filter == HomeSectionFilter.overdue
                            ? l10n.tr('emptyOverdueTitle')
                            : l10n.tr('emptyTasksTitle'),
                        subtitle: _filter == HomeSectionFilter.overdue
                            ? l10n.tr('emptyOverdueSubtitle')
                            : l10n.tr('emptyTasksSubtitle'),
                        actionLabel: _filter == HomeSectionFilter.overdue
                            ? null
                            : l10n.tr('newTask'),
                        onAction: _filter == HomeSectionFilter.overdue
                            ? null
                            : widget.onAddTask,
                      ),
              )
            else ...[
              if (showOverdue) ...[
                _SectionHeader(
                  title: l10n.tr('sectionOverdue'),
                  count: overdue.length,
                  accentColor: const Color(0xFFEF4444),
                ),
                _TaskSliverList(
                  tasks: overdue,
                  onToggle: widget.onToggleTask,
                  onEdit: widget.onEditTask,
                  onDelete: widget.onDeleteTask,
                  onToggleSubtask: controller.toggleSubtask,
                  onStartFocus: widget.onOpenFocus,
                ),
              ],
              if (showToday && today.isNotEmpty) ...[
                _SectionHeader(
                  title: l10n.tr('sectionToday'),
                  count: today.length,
                  accentColor: theme.colorScheme.primary,
                ),
                _TaskSliverList(
                  tasks: today,
                  showDateBadge: false,
                  onToggle: widget.onToggleTask,
                  onEdit: widget.onEditTask,
                  onDelete: widget.onDeleteTask,
                  onToggleSubtask: controller.toggleSubtask,
                  onStartFocus: widget.onOpenFocus,
                ),
              ],
              if (showUpcoming && upcoming.isNotEmpty) ...[
                _SectionHeader(
                  title: l10n.tr('sectionUpcoming'),
                  count: upcoming.length,
                  accentColor: theme.colorScheme.secondary,
                ),
                _TaskSliverList(
                  tasks: upcoming,
                  onToggle: widget.onToggleTask,
                  onEdit: widget.onEditTask,
                  onDelete: widget.onDeleteTask,
                  onToggleSubtask: controller.toggleSubtask,
                  onStartFocus: widget.onOpenFocus,
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ],
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Material(
      color: active ? primary.withValues(alpha: 0.14) : theme.cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: active ? primary.withValues(alpha: 0.4) : theme.dividerColor,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(
              icon,
              size: 20,
              color: active ? primary : theme.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.count,
    required this.accentColor,
  });

  final String title;
  final int count;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 8),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: accentColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 0.1,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1.5),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11.5,
                  color: accentColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskSliverList extends StatelessWidget {
  const _TaskSliverList({
    required this.tasks,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleSubtask,
    required this.onStartFocus,
    this.showDateBadge = true,
  });

  final List<TodoItem> tasks;
  final ValueChanged<TodoItem> onToggle;
  final ValueChanged<TodoItem> onEdit;
  final ValueChanged<TodoItem> onDelete;
  final void Function(TodoItem task, String subtaskId) onToggleSubtask;
  final ValueChanged<TodoItem?> onStartFocus;
  final bool showDateBadge;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList.separated(
        itemCount: tasks.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final task = tasks[index];
          return TaskCard(
            item: task,
            showDateBadge: showDateBadge,
            onToggle: () => onToggle(task),
            onEdit: () => onEdit(task),
            onDelete: () => onDelete(task),
            onToggleSubtask: (subId) => onToggleSubtask(task, subId),
            onStartFocus: () => onStartFocus(task),
          );
        },
      ),
    );
  }
}
