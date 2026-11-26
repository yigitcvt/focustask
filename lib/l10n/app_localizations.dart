import 'package:flutter/material.dart';
import '../models/accent_palette.dart';
import '../models/todo_item.dart';
import 'app_language.dart';
import 'translations_en.dart';
import 'translations_tr.dart';

class AppLocalizations {
  AppLocalizations(this.language);

  final AppLanguage language;

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    final instance =
        Localizations.of<AppLocalizations>(context, AppLocalizations);
    return instance ?? AppLocalizations(AppLanguage.en);
  }

  static AppLocalizations forLanguage(AppLanguage language) {
    return AppLocalizations(language);
  }

  Map<String, String> get _strings => switch (language) {
        AppLanguage.en => translationsEn,
        AppLanguage.tr => translationsTr,
      };

  String tr(String key, [Map<String, String>? params]) {
    var value = _strings[key] ?? translationsEn[key] ?? key;
    if (params != null) {
      params.forEach((k, v) {
        value = value.replaceAll('{$k}', v);
      });
    }
    return value;
  }

  String categoryLabel(TaskCategory category) {
    return switch (category) {
      TaskCategory.genel => tr('catGeneral'),
      TaskCategory.is_ => tr('catWork'),
      TaskCategory.kisisel => tr('catPersonal'),
      TaskCategory.alisveris => tr('catShopping'),
      TaskCategory.saglik => tr('catHealth'),
    };
  }

  String priorityLabel(TaskPriority priority) {
    return switch (priority) {
      TaskPriority.low => tr('priorityLow'),
      TaskPriority.medium => tr('priorityMedium'),
      TaskPriority.high => tr('priorityHigh'),
    };
  }

  String recurrenceLabel(RecurrenceRule rule) {
    return switch (rule) {
      RecurrenceRule.none => tr('repeatNone'),
      RecurrenceRule.daily => tr('repeatDaily'),
      RecurrenceRule.weekdays => tr('repeatWeekdays'),
      RecurrenceRule.weekly => tr('repeatWeekly'),
      RecurrenceRule.monthly => tr('repeatMonthly'),
    };
  }

  String accentLabel(AccentPalette accent) => tr(accent.key);

  String offsetLabel(int minutes) {
    return switch (minutes) {
      0 => tr('offsetOnTime'),
      15 => tr('offset15m'),
      30 => tr('offset30m'),
      60 => tr('offset1h'),
      1440 => tr('offset1d'),
      _ => tr('offsetCustom', {'minutes': '$minutes'}),
    };
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLanguage.values.any((l) => l.code == locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(AppLanguage.fromCode(locale.languageCode));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
