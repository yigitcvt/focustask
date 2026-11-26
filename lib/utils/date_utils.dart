import '../l10n/app_language.dart';
import '../l10n/app_localizations.dart';

class AppDateUtils {
  static const Map<AppLanguage, List<String>> _monthsShort = {
    AppLanguage.en: [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ],
    AppLanguage.tr: [
      'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz',
      'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara',
    ],
  };

  static const Map<AppLanguage, List<String>> _monthsFull = {
    AppLanguage.en: [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ],
    AppLanguage.tr: [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
    ],
  };

  static const Map<AppLanguage, List<String>> _weekdaysShort = {
    AppLanguage.en: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    AppLanguage.tr: ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'],
  };

  static const Map<AppLanguage, List<String>> _weekdaysFull = {
    AppLanguage.en: [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday',
      'Friday', 'Saturday', 'Sunday',
    ],
    AppLanguage.tr: [
      'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe',
      'Cuma', 'Cumartesi', 'Pazar',
    ],
  };

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String formatShortDate(DateTime date, AppLanguage language) {
    final month = _monthsShort[language]![date.month - 1];
    if (language == AppLanguage.en) {
      return '$month ${date.day}';
    }
    return '${date.day} $month';
  }

  static String formatFullDate(DateTime date, AppLanguage language) {
    final month = _monthsFull[language]![date.month - 1];
    final weekday = _weekdaysFull[language]![date.weekday - 1];
    if (language == AppLanguage.en) {
      return '$weekday, $month ${date.day}, ${date.year}';
    }
    return '${date.day} $month ${date.year}, $weekday';
  }

  static String formatMonthYear(DateTime date, AppLanguage language) {
    final month = _monthsFull[language]![date.month - 1];
    return '$month ${date.year}';
  }

  static String weekdayShort(int weekday, AppLanguage language) =>
      _weekdaysShort[language]![weekday - 1];

  static String formatRelativeDate(
    DateTime date,
    AppLanguage language, [
    DateTime? reference,
  ]) {
    final l10n = AppLocalizations.forLanguage(language);
    final now = dateOnly(reference ?? DateTime.now());
    final target = dateOnly(date);
    final diff = target.difference(now).inDays;

    if (diff == 0) return l10n.tr('today');
    if (diff == 1) return l10n.tr('tomorrow');
    if (diff == -1) return l10n.tr('yesterday');
    if (diff > 1 && diff < 7) {
      final weekday = _weekdaysFull[language]![target.weekday - 1];
      return '$weekday (${formatShortDate(target, language)})';
    }
    final month = _monthsShort[language]![target.month - 1];
    final weekday = _weekdaysShort[language]![target.weekday - 1];
    if (target.year == now.year) {
      if (language == AppLanguage.en) {
        return '$weekday, $month ${target.day}';
      }
      return '${target.day} $month $weekday';
    }
    if (language == AppLanguage.en) {
      return '$month ${target.day}, ${target.year}';
    }
    return '${target.day} $month ${target.year}';
  }

  static String formatTime(int hour, int minute) {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static const List<int> reminderOffsetOptions = [0, 15, 30, 60, 1440];
}
