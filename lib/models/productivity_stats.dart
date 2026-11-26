class ProductivityStats {
  const ProductivityStats({
    this.completionsByDay = const {},
    this.totalFocusMinutes = 0,
    this.completedFocusSessions = 0,
    this.bestStreak = 0,
  });

  final Map<String, int> completionsByDay;
  final int totalFocusMinutes;
  final int completedFocusSessions;
  final int bestStreak;

  static String dayKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  int countForDay(DateTime date) => completionsByDay[dayKey(date)] ?? 0;

  int currentStreak([DateTime? reference]) {
    final now = reference ?? DateTime.now();
    var day = DateTime(now.year, now.month, now.day);
    var streak = 0;

    if (countForDay(day) == 0) {
      day = day.subtract(const Duration(days: 1));
    }

    while (countForDay(day) > 0) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get effectiveBestStreak {
    final current = currentStreak();
    return current > bestStreak ? current : bestStreak;
  }

  int get totalCompletions =>
      completionsByDay.values.fold<int>(0, (sum, v) => sum + v);

  List<({DateTime date, int count})> last7Days([DateTime? reference]) {
    final now = reference ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) {
      final date = today.subtract(Duration(days: 6 - i));
      return (date: date, count: countForDay(date));
    });
  }

  ProductivityStats recordCompletion(DateTime when, {int delta = 1}) {
    final key = dayKey(when);
    final updated = Map<String, int>.from(completionsByDay);
    final nextVal = (updated[key] ?? 0) + delta;
    if (nextVal <= 0) {
      updated.remove(key);
    } else {
      updated[key] = nextVal;
    }

    final nextStats = ProductivityStats(
      completionsByDay: updated,
      totalFocusMinutes: totalFocusMinutes,
      completedFocusSessions: completedFocusSessions,
      bestStreak: bestStreak,
    );

    final newBest = nextStats.effectiveBestStreak;
    return ProductivityStats(
      completionsByDay: updated,
      totalFocusMinutes: totalFocusMinutes,
      completedFocusSessions: completedFocusSessions,
      bestStreak: newBest,
    );
  }

  ProductivityStats recordFocusSession(int minutes) {
    return ProductivityStats(
      completionsByDay: completionsByDay,
      totalFocusMinutes: totalFocusMinutes + minutes,
      completedFocusSessions: completedFocusSessions + 1,
      bestStreak: effectiveBestStreak,
    );
  }

  Map<String, dynamic> toJson() => {
        'completionsByDay': completionsByDay,
        'totalFocusMinutes': totalFocusMinutes,
        'completedFocusSessions': completedFocusSessions,
        'bestStreak': effectiveBestStreak,
      };

  factory ProductivityStats.fromJson(Map<String, dynamic> json) {
    final rawMap = json['completionsByDay'] as Map<String, dynamic>? ?? const {};
    final parsedMap = <String, int>{};
    rawMap.forEach((key, value) {
      if (value is int && value > 0) {
        parsedMap[key] = value;
      }
    });
    return ProductivityStats(
      completionsByDay: parsedMap,
      totalFocusMinutes: json['totalFocusMinutes'] as int? ?? 0,
      completedFocusSessions: json['completedFocusSessions'] as int? ?? 0,
      bestStreak: json['bestStreak'] as int? ?? 0,
    );
  }
}
