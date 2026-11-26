import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_language.dart';
import 'l10n/app_localizations.dart';
import 'models/todo_item.dart';
import 'screens/calendar_screen.dart';
import 'screens/focus_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/stats_screen.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';
import 'utils/date_utils.dart';
import 'widgets/task_editor_sheet.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController();
  await controller.initialize();
  runApp(TodoApp(controller: controller));
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final accent = controller.settings.accent;
        return MaterialApp(
          onGenerateTitle: (context) =>
              AppLocalizations.of(context).tr('appTitle'),
          debugShowCheckedModeBanner: false,
          locale: controller.settings.language.locale,
          supportedLocales: AppLanguage.values.map((e) => e.locale).toList(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.light(accent),
          darkTheme: AppTheme.dark(accent),
          themeMode: controller.settings.themeMode,
          home: MainShell(controller: controller),
        );
      },
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.controller});

  final AppController controller;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;
  DateTime _selectedCalendarDate = AppDateUtils.dateOnly(DateTime.now());

  Future<void> _openCreateTask({DateTime? initialDate}) async {
    final created = await showTaskEditorSheet(
      context: context,
      settings: widget.controller.settings,
      initialDate: initialDate,
    );
    if (created != null) {
      await widget.controller.addTask(created);
    }
  }

  Future<void> _openEditTask(TodoItem task) async {
    final updated = await showTaskEditorSheet(
      context: context,
      settings: widget.controller.settings,
      existingTask: task,
    );
    if (updated != null) {
      await widget.controller.updateTask(updated);
    }
  }

  Future<void> _handleToggleTask(TodoItem task) async {
    final spawned = await widget.controller.toggleTask(task);
    if (!mounted) return;
    if (spawned != null) {
      final l10n = AppLocalizations.of(context);
      final nextDateText = AppDateUtils.formatRelativeDate(
        spawned.dueDateOnly,
        l10n.language,
      );
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.tr('recurringCreated', {'date': nextDateText}),
          ),
        ),
      );
    }
  }

  void _openFocusMode(TodoItem? task) {
    widget.controller.triggerSelectionHaptic();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FocusScreen(
          controller: widget.controller,
          initialTask: task,
        ),
      ),
    );
  }

  Future<void> _handleDeleteTask(TodoItem task) async {
    final l10n = AppLocalizations.of(context);
    if (widget.controller.settings.confirmBeforeDelete) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.tr('deleteDialogTitle')),
          content: Text(
            l10n.tr('deleteDialogContent', {'title': task.title}),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.tr('cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
              ),
              child: Text(l10n.tr('delete')),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    await widget.controller.deleteTask(task);
    if (!mounted) return;

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.tr('taskDeleted', {'title': task.title})),
        action: SnackBarAction(
          label: l10n.tr('undo'),
          onPressed: () => widget.controller.restoreTask(task),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final pages = [
      HomeScreen(
        controller: widget.controller,
        onAddTask: () => _openCreateTask(),
        onEditTask: _openEditTask,
        onToggleTask: _handleToggleTask,
        onDeleteTask: _handleDeleteTask,
        onOpenFocus: _openFocusMode,
      ),
      CalendarScreen(
        controller: widget.controller,
        selectedDate: _selectedCalendarDate,
        onDateSelected: (date) {
          setState(() => _selectedCalendarDate = AppDateUtils.dateOnly(date));
        },
        onAddTaskForDate: (date) => _openCreateTask(initialDate: date),
        onEditTask: _openEditTask,
        onToggleTask: _handleToggleTask,
        onDeleteTask: _handleDeleteTask,
        onOpenFocus: _openFocusMode,
      ),
      StatsScreen(
        controller: widget.controller,
        onStartFocus: () => _openFocusMode(null),
      ),
      SettingsScreen(controller: widget.controller),
    ];

    final showFab = _tabIndex == 0 || _tabIndex == 1;

    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: pages,
      ),
      floatingActionButton: showFab
          ? FloatingActionButton.extended(
              onPressed: () => _openCreateTask(
                initialDate: _tabIndex == 1 ? _selectedCalendarDate : null,
              ),
              icon: const Icon(Icons.add_rounded),
              label: Text(
                l10n.tr('newTask'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: theme.dividerColor)),
        ),
        child: NavigationBar(
          selectedIndex: _tabIndex,
          onDestinationSelected: (index) {
            widget.controller.triggerSelectionHaptic();
            setState(() => _tabIndex = index);
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.checklist_rounded),
              selectedIcon: const Icon(Icons.checklist_rounded),
              label: l10n.tr('navTasks'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.calendar_month_outlined),
              selectedIcon: const Icon(Icons.calendar_month_rounded),
              label: l10n.tr('navCalendar'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.insights_outlined),
              selectedIcon: const Icon(Icons.insights_rounded),
              label: l10n.tr('navStats'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings_rounded),
              label: l10n.tr('navSettings'),
            ),
          ],
        ),
      ),
    );
  }
}
