import 'package:flutter/material.dart';

enum AppLanguage {
  en('en', 'English', 'English', TextDirection.ltr),
  tr('tr', 'Türkçe', 'Turkish', TextDirection.ltr);

  const AppLanguage(
    this.code,
    this.nativeName,
    this.englishName,
    this.textDirection,
  );

  final String code;
  final String nativeName;
  final String englishName;
  final TextDirection textDirection;

  Locale get locale => Locale(code);
  bool get isRtl => textDirection == TextDirection.rtl;

  static AppLanguage fromCode(String? code) {
    for (final lang in AppLanguage.values) {
      if (lang.code == code) return lang;
    }
    return AppLanguage.en;
  }
}
