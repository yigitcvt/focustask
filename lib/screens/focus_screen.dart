import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/todo_item.dart';
import '../state/app_controller.dart';
import '../widgets/ambient_header_backdrop.dart';

enum FocusPhase {
  work(25, 'focusWork'),
  shortBreak(5, 'focusShortBreak'),
  longBreak(15, 'focusLongBreak');

  const FocusPhase(this.minutes, this.labelKey);
  final int minutes;
  final String labelKey;
}

class FocusScreen extends StatefulWidget {
  const FocusScreen({
    super.key,
    required this.controller,
    this.initialTask,
  });

  final AppController controller;
  final TodoItem? initialTask;

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  FocusPhase _phase = FocusPhase.work;
  late int _remainingSeconds;
  Timer? _timer;
  bool _isRunning = false;
  TodoItem? _linkedTask;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _phase.minutes * 60;
    _linkedTask = widget.initialTask;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int get _totalSeconds => _phase.minutes * 60;
  double get _progress =>
      1.0 - (_remainingSeconds / _totalSeconds).clamp(0.0, 1.0);

  void _selectPhase(FocusPhase phase) {
    widget.controller.triggerSelectionHaptic();
    _timer?.cancel();
    setState(() {
      _phase = phase;
      _remainingSeconds = phase.minutes * 60;
      _isRunning = false;
    });
  }

  void _toggleTimer() {
    widget.controller.triggerSelectionHaptic();
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
      return;
    }

    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 1) {
        timer.cancel();
        _onTimerFinished();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _resetTimer() {
    widget.controller.triggerSelectionHaptic();
    _timer?.cancel();
    setState(() {
      _remainingSeconds = _phase.minutes * 60;
      _isRunning = false;
    });
  }

  Future<void> _onTimerFinished() async {
    setState(() {
      _remainingSeconds = 0;
      _isRunning = false;
    });

    if (_phase == FocusPhase.work) {
      await widget.controller.recordFocusSession(_phase.minutes);
    }

    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${l10n.tr('focusCompleteTitle')} ${l10n.tr('focusCompleteSubtitle')}',
        ),
      ),
    );
  }

  Future<void> _pickTask() async {
    final active = widget.controller.activeTasks;
    final l10n = AppLocalizations.of(context);
    final chosen = await showModalBottomSheet<TodoItem?>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            children: [
              ListTile(
                leading: const Icon(Icons.self_improvement_rounded),
                title: Text(l10n.tr('noTaskSelected')),
                trailing: _linkedTask == null
                    ? const Icon(Icons.check_circle_rounded)
                    : null,
                onTap: () => Navigator.of(ctx).pop(null),
              ),
              if (active.isNotEmpty) const Divider(),
              ...active.map(
                (task) => ListTile(
                  leading: Icon(task.category.icon),
                  title: Text(
                    task.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: _linkedTask?.id == task.id
                      ? const Icon(Icons.check_circle_rounded)
                      : null,
                  onTap: () => Navigator.of(ctx).pop(task),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (mounted) {
      setState(() => _linkedTask = chosen);
    }
  }

  Future<void> _completeLinkedTask() async {
    final task = _linkedTask;
    if (task == null) return;
    await widget.controller.toggleTask(task);
    if (!mounted) return;
    setState(() => _linkedTask = null);
  }

  String _formatClock(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = widget.controller.settings.accent;
    final primary = accent.primary(isDark);
    final secondary = accent.secondary(isDark);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.tr('focusTitle'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: AmbientHeaderBackdrop(
        accent: accent,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Column(
              children: [
                // Phase switcher
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: FocusPhase.values.map((phase) {
                      final selected = _phase == phase;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => _selectPhase(phase),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: selected
                                  ? theme.cardTheme.color
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(13),
                              boxShadow: selected && !isDark
                                  ? [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.06),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Center(
                              child: Text(
                                l10n.tr(phase.labelKey),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: selected
                                      ? primary
                                      : theme.colorScheme.onSurface
                                          .withValues(alpha: 0.65),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 34),
                // Large Glowing Timer Dial
                Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: primary.withValues(
                          alpha: _isRunning ? 0.22 : 0.1,
                        ),
                        blurRadius: _isRunning ? 40 : 24,
                        spreadRadius: _isRunning ? 4 : 0,
                      ),
                    ],
                  ),
                  child: CustomPaint(
                    painter: _FocusDialPainter(
                      progress: _progress,
                      trackColor: theme.dividerColor,
                      startColor: primary,
                      endColor: secondary,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _formatClock(_remainingSeconds),
                            style: theme.textTheme.displayMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1.2,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              l10n.tr(_phase.labelKey),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // Play / Pause / Reset Controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton.filledTonal(
                      onPressed: _resetTimer,
                      iconSize: 24,
                      padding: const EdgeInsets.all(14),
                      tooltip: l10n.tr('focusReset'),
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                    const SizedBox(width: 18),
                    SizedBox(
                      height: 58,
                      width: 164,
                      child: FilledButton.icon(
                        onPressed: _toggleTimer,
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        icon: Icon(
                          _isRunning
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 26,
                        ),
                        label: Text(
                          _isRunning
                              ? l10n.tr('focusPause')
                              : _remainingSeconds < _totalSeconds
                                  ? l10n.tr('focusResume')
                                  : l10n.tr('focusStart'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                // Linked Task Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.tr('focusingOn'),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.6),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextButton(
                              onPressed: _pickTask,
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                              ),
                              child: Text(l10n.tr('selectTaskForFocus')),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: _linkedTask != null
                                    ? _linkedTask!.category.background(isDark)
                                    : primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _linkedTask?.category.icon ??
                                    Icons.self_improvement_rounded,
                                size: 20,
                                color: _linkedTask != null
                                    ? _linkedTask!.category.foreground(isDark)
                                    : primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _linkedTask?.title ?? l10n.tr('noTaskSelected'),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_linkedTask != null) ...[
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: _completeLinkedTask,
                              icon: const Icon(
                                Icons.check_circle_outline_rounded,
                                size: 18,
                              ),
                              label: Text(l10n.tr('markTaskDone')),
                              style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FocusDialPainter extends CustomPainter {
  _FocusDialPainter({
    required this.progress,
    required this.trackColor,
    required this.startColor,
    required this.endColor,
  });

  final double progress;
  final Color trackColor;
  final Color startColor;
  final Color endColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 12.0;
    final radius = (size.width - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    final rect = Rect.fromCircle(center: center, radius: radius);
    final activePaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: [startColor, endColor, startColor],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    final sweep = math.max(0.02, progress.clamp(0.0, 1.0)) * 2 * math.pi;
    canvas.drawArc(rect, -math.pi / 2, sweep, false, activePaint);
  }

  @override
  bool shouldRepaint(covariant _FocusDialPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.startColor != startColor ||
      oldDelegate.trackColor != trackColor;
}
