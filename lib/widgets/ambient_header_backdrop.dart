import 'package:flutter/material.dart';
import '../models/accent_palette.dart';

class AmbientHeaderBackdrop extends StatelessWidget {
  const AmbientHeaderBackdrop({
    super.key,
    required this.accent,
    required this.child,
  });

  final AccentPalette accent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = accent.primary(isDark);
    final secondary = accent.secondary(isDark);

    return Stack(
      children: [
        Positioned(
          top: -80,
          left: -40,
          right: -40,
          height: 290,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.35, -0.6),
                  radius: 1.15,
                  colors: [
                    primary.withValues(alpha: isDark ? 0.16 : 0.12),
                    secondary.withValues(alpha: isDark ? 0.06 : 0.05),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.48, 1.0],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
