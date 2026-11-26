import 'package:flutter/material.dart';
import '../l10n/app_language.dart';
import 'accent_palette.dart';

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.language = AppLanguage.en,
    this.accent = AccentPalette.indigo,
    this.hapticsEnabled = true,
    this.notificationsEnabled = true,
    this.defaultReminderHour = 9,
    this.defaultReminderMinute = 0,
    this.defaultReminderOffsetMinutes = 0,
    this.showCompletedTasks = true,
    this.confirmBeforeDelete = false,
  });

  final ThemeMode themeMode;
  final AppLanguage language;
  final AccentPalette accent;
  final bool hapticsEnabled;
  final bool notificationsEnabled;
  final int defaultReminderHour;
  final int defaultReminderMinute;
  final int defaultReminderOffsetMinutes;
  final bool showCompletedTasks;
  final bool confirmBeforeDelete;

  AppSettings copyWith({
    ThemeMode? themeMode,
    AppLanguage? language,
    AccentPalette? accent,
    bool? hapticsEnabled,
    bool? notificationsEnabled,
    int? defaultReminderHour,
    int? defaultReminderMinute,
    int? defaultReminderOffsetMinutes,
    bool? showCompletedTasks,
    bool? confirmBeforeDelete,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      accent: accent ?? this.accent,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      defaultReminderHour: defaultReminderHour ?? this.defaultReminderHour,
      defaultReminderMinute:
          defaultReminderMinute ?? this.defaultReminderMinute,
      defaultReminderOffsetMinutes:
          defaultReminderOffsetMinutes ?? this.defaultReminderOffsetMinutes,
      showCompletedTasks: showCompletedTasks ?? this.showCompletedTasks,
      confirmBeforeDelete: confirmBeforeDelete ?? this.confirmBeforeDelete,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.name,
      'language': language.code,
      'accent': accent.name,
      'hapticsEnabled': hapticsEnabled,
      'notificationsEnabled': notificationsEnabled,
      'defaultReminderHour': defaultReminderHour,
      'defaultReminderMinute': defaultReminderMinute,
      'defaultReminderOffsetMinutes': defaultReminderOffsetMinutes,
      'showCompletedTasks': showCompletedTasks,
      'confirmBeforeDelete': confirmBeforeDelete,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final modeName = json['themeMode'] as String?;
    final mode = switch (modeName) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    return AppSettings(
      themeMode: mode,
      language: AppLanguage.fromCode(json['language'] as String?),
      accent: AccentPalette.fromName(json['accent'] as String?),
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      defaultReminderHour: json['defaultReminderHour'] as int? ?? 9,
      defaultReminderMinute: json['defaultReminderMinute'] as int? ?? 0,
      defaultReminderOffsetMinutes:
          json['defaultReminderOffsetMinutes'] as int? ?? 0,
      showCompletedTasks: json['showCompletedTasks'] as bool? ?? true,
      confirmBeforeDelete: json['confirmBeforeDelete'] as bool? ?? false,
    );
  }
}
