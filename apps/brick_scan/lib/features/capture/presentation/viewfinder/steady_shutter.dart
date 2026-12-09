import 'dart:math' as math;

import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class SteadyShutter extends StatelessWidget {
  const new({
    required this.label,
    required this.hint,
    required this.steadiness,
    required this.busy,
    required this.onPressed,
    super.key,
  });

  final String label;
  final String hint;
  final double? steadiness;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final steadiness = this.steadiness;
    return Semantics(
      hint: hint,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: steadiness?.clamp(0, 1).toDouble() ?? 0),
        duration: tokens.motion.fast,
        builder: (context, fraction, child) => CustomPaint(
          foregroundPainter: steadiness == null
              ? null
              : _RingPainter(
                  fraction: fraction,
                  color: tokens.colors.success,
                  width: tokens.spacing.xs,
                ),
          child: child,
        ),
        child: BrickShutter(
          label: label,
          showLabel: false,
          busy: busy,
          armed: steadiness == null,
          onPressed: onPressed,
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const new({required this.fraction, required this.color, required this.width});

  final double fraction;
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    if (fraction <= 0) return;
    final rect = (Offset.zero & size).deflate(width / 2);
    canvas.drawArc(
      Rect.fromCircle(center: rect.center, radius: rect.shortestSide / 2),
      -math.pi / 2,
      2 * math.pi * fraction,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction || old.color != color || old.width != width;
}
