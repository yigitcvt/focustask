import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/todo_item.dart';
import '../state/app_controller.dart';
import '../utils/date_utils.dart';
import '../widgets/ambient_header_backdrop.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({
    super.key,
    required this.controller,
    required this.onStartFocus,
  });

  final AppController controller;
  final VoidCallback onStartFocus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = controller.settings.accent;
    final primary = accent.primary(isDark);
    final secondary = accent.secondary(isDark);
    final stats = controller.stats;
    final weekly = stats.last7Days();
    final maxCount = weekly.fold<int>(1, (m, d) => math.max(m, d.count));
    final byCategory = controller.activeCountByCategory;
    final totalActive = byCategory.values.fold<int>(0, (s, v) => s + v);

    return AmbientHeaderBackdrop(
      accent: accent,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          children: [
            Text(
              l10n.tr('statsTitle'),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 16),
            // 2x2 Summary Metrics
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    icon: Icons.local_fire_department_rounded,
                    iconColor: const Color(0xFFF59E0B),
                    label: l10n.tr('currentStreak'),
                    value: l10n.tr('daysValue', {
                      'count': '${stats.currentStreak()}',
                    }),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricCard(
                    icon: Icons.emoji_events_rounded,
                    iconColor: primary,
                    label: l10n.tr('bestStreak'),
                    value: l10n.tr('daysValue', {
                      'count': '${stats.effectiveBestStreak}',
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    icon: Icons.task_alt_rounded,
                    iconColor: const Color(0xFF10B981),
                    label: l10n.tr('totalCompleted'),
                    value: '${stats.totalCompletions}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricCard(
                    icon: Icons.timer_rounded,
                    iconColor: secondary,
                    label: l10n.tr('focusTime'),
                    value: l10n.tr('minutesValue', {
                      'count': '${stats.totalFocusMinutes}',
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Focus Mode CTA Card
            InkWell(
              onTap: onStartFocus,
              borderRadius: BorderRadius.circular(22),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: accent.heroGradient(isDark),
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: primary.withValues(alpha: isDark ? 0.2 : 0.28),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.tr('startFocusCta'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.tr('startFocusCtaSub'),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.82),
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            // Weekly Activity Bar Chart
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.tr('weeklyActivity'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 150,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: weekly.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final item = entry.value;
                          final isToday = idx == weekly.length - 1;
                          final ratio = (item.count / maxCount).clamp(0.0, 1.0);
                          final barHeight =
                              item.count == 0 ? 10.0 : (16.0 + ratio * 84.0);

                          return Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  item.count > 0 ? '${item.count}' : '',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: isToday
                                        ? primary
                                        : theme.colorScheme.onSurface
                                            .withValues(alpha: 0.6),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 350),
                                  curve: Curves.easeOutCubic,
                                  width: 24,
                                  height: barHeight,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    gradient: item.count > 0
                                        ? LinearGradient(
                                            colors: isToday
                                                ? [primary, secondary]
                                                : [
                                                    primary.withValues(
                                                        alpha: 0.55),
                                                    primary.withValues(
                                                        alpha: 0.35),
                                                  ],
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                          )
                                        : null,
                                    color: item.count == 0
                                        ? theme.dividerColor
                                        : null,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  AppDateUtils.weekdayShort(
                                    item.date.weekday,
                                    l10n.language,
                                  ),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: isToday
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                    color: isToday
                                        ? primary
                                        : theme.colorScheme.onSurface
                                            .withValues(alpha: 0.58),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Category Breakdown
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.tr('categoryBreakdown'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (totalActive == 0)
                      Text(
                        l10n.tr('noCategoryData'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                      )
                    else
                      ...TaskCategory.values.where((c) {
                        return (byCategory[c] ?? 0) > 0;
                      }).map((cat) {
                        final count = byCategory[cat] ?? 0;
                        final ratio = count / totalActive;
                        final fg = cat.foreground(isDark);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Icon(cat.icon, size: 16, color: fg),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      l10n.categoryLabel(cat),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '$count',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: fg,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 7,
                                  backgroundColor: cat.background(isDark),
                                  valueColor: AlwaysStoppedAnimation<Color>(fg),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
