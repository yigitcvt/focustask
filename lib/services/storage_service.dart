import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';
import '../models/productivity_stats.dart';
import '../models/todo_item.dart';

class StorageService {
  static const String _tasksKey = 'todo_app_tasks_v2';
  static const String _settingsKey = 'todo_app_settings_v2';
  static const String _statsKey = 'todo_app_stats_v2';
  static const String _initializedKey = 'todo_app_initialized_v2';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<bool> isFirstRun() async {
    await init();
    return !(_prefs!.getBool(_initializedKey) ?? false);
  }

  Future<void> markInitialized() async {
    await init();
    await _prefs!.setBool(_initializedKey, true);
  }

  Future<List<TodoItem>> loadTasks() async {
    await init();
    final raw = _prefs!.getString(_tasksKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(TodoItem.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTasks(List<TodoItem> tasks) async {
    await init();
    final encoded = jsonEncode(tasks.map((e) => e.toJson()).toList());
    await _prefs!.setString(_tasksKey, encoded);
  }

  Future<AppSettings> loadSettings() async {
    await init();
    final raw = _prefs!.getString(_settingsKey);
    if (raw == null || raw.isEmpty) return const AppSettings();

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return AppSettings.fromJson(decoded);
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    await init();
    await _prefs!.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  Future<ProductivityStats> loadStats() async {
    await init();
    final raw = _prefs!.getString(_statsKey);
    if (raw == null || raw.isEmpty) return const ProductivityStats();

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return ProductivityStats.fromJson(decoded);
    } catch (_) {
      return const ProductivityStats();
    }
  }

  Future<void> saveStats(ProductivityStats stats) async {
    await init();
    await _prefs!.setString(_statsKey, jsonEncode(stats.toJson()));
  }
}
