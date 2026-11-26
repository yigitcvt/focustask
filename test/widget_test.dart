import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/l10n/app_language.dart';
import 'package:todo_app/main.dart';
import 'package:todo_app/models/accent_palette.dart';
import 'package:todo_app/models/todo_item.dart';
import 'package:todo_app/state/app_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.example.todo_app/widget'),
      (_) async => null,
    );
  });
  testWidgets(
      'Defaults to English LTR, switches live to Turkish LTR, and persists',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = AppController();
    await controller.initialize(requestNotificationPermission: false);

    await tester.pumpWidget(TodoApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 600));

    // 1. Default language is English (LTR) with 4 tabs
    expect(controller.settings.language, AppLanguage.en);
    expect(find.text('My Tasks'), findsOneWidget);
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Insights'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('My Tasks'))),
      TextDirection.ltr,
    );

    // 2. Navigate to Insights tab
    await tester.tap(find.text('Insights'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Current Streak'), findsOneWidget);
    expect(find.text('Last 7 Days'), findsOneWidget);

    // 3. Navigate to Settings -> Language
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Accent Color'), findsOneWidget);
    await tester.ensureVisible(find.text('Language'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);

    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Türkçe'), findsOneWidget);

    // 4. Switch to Turkish (LTR) -> updates immediately
    await tester.tap(find.text('Türkçe'));
    await tester.pumpAndSettle();
    expect(controller.settings.language, AppLanguage.tr);
    expect(find.text('Dil'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('Dil'))),
      TextDirection.ltr,
    );

    // 5. Verify persistence across controller restart
    final restartedController = AppController();
    await restartedController.initialize(requestNotificationPermission: false);
    expect(restartedController.settings.language, AppLanguage.tr);
  });

  test('Recurring tasks spawn next occurrence, subtasks toggle, stats & accent persist',
      () async {
    SharedPreferences.setMockInitialValues({});
    final controller = AppController();
    await controller.initialize(requestNotificationPermission: false);

    await controller.updateSettings(
      controller.settings.copyWith(accent: AccentPalette.emerald),
    );
    expect(controller.settings.accent, AccentPalette.emerald);

    final today = DateTime(2026, 11, 26);
    final task = TodoItem(
      id: 'rec_test',
      title: 'Morning run',
      dueDate: today,
      priority: TaskPriority.high,
      recurrence: RecurrenceRule.daily,
      subtasks: const [
        SubtaskItem(id: 's1', title: 'Warm up'),
        SubtaskItem(id: 's2', title: 'Run 5km'),
      ],
    );
    await controller.addTask(task);

    await controller.toggleSubtask(task, 's1');
    final updatedTask = controller.tasks.firstWhere((t) => t.id == 'rec_test');
    expect(updatedTask.completedSubtaskCount, 1);

    final spawned = await controller.toggleTask(updatedTask);
    expect(spawned, isNotNull);
    expect(spawned!.dueDateOnly, DateTime(2026, 11, 27));
    expect(spawned.completedSubtaskCount, 0);

    await controller.recordFocusSession(25);
    expect(controller.stats.totalFocusMinutes, 25);
    expect(controller.stats.completedFocusSessions, 1);

    final reloaded = AppController();
    await reloaded.initialize(requestNotificationPermission: false);
    expect(reloaded.settings.accent, AccentPalette.emerald);
    expect(reloaded.stats.totalFocusMinutes, 25);
  });
}
