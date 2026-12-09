import 'package:brick_scan/features/capture/domain/outline_tracker.dart';
import 'package:brick_scan/features/capture/presentation/live_outline.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class LiveOutlineOverlay extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(liveOutlineProvider.select((live) => live.outline));
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final corners = view.corners;
    final steady = view.status == OutlineStatus.steady;
    return Semantics(
      container: true,
      liveRegion: true,
      label: switch (view.status) {
        OutlineStatus.none => l10n.outlineNone,
        OutlineStatus.found => l10n.outlineFound,
        OutlineStatus.steady => l10n.outlineSteady,
      },
      child: corners == null || view.status == OutlineStatus.none
          ? const SizedBox.expand()
          : CustomPaint(
              size: Size.infinite,
              painter: FractionOutlinePainter(
                corners: corners,
                color: steady ? tokens.colors.success : tokens.colors.primary,
                width: tokens.spacing.xxs,
              ),
            ),
    );
  }
}

class FractionOutlinePainter extends CustomPainter {
  const new({
    required this.corners,
    required this.color,
    required this.width,
    this.fill,
    this.halo,
    this.mark,
  });

  final PageCorners corners;
  final Color color;
  final Color? fill;
  final Color? halo;
  final double width;
  final double? mark;

  @override
  void paint(Canvas canvas, Size size) {
    final points = [
      for (final corner in Corner.values)
        Offset(
          corners[corner].dx * size.width,
          corners[corner].dy * size.height,
        ),
    ];
    final outline = Path()..addPolygon(points, true);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    if (fill case final fill?) {
      canvas.drawPath(
        outline,
        Paint()
          ..color = fill.withValues(alpha: fill.a / 2)
          ..style = PaintingStyle.fill,
      );
    }
    if (halo case final halo?) {
      canvas.drawPath(
        outline,
        pen
          ..color = halo
          ..strokeWidth = width * 2,
      );
    }
    canvas.drawPath(
      outline,
      pen
        ..color = color
        ..strokeWidth = width,
    );
    if (mark case final mark?) {
      canvas.drawPath(_marks(points, mark), pen..strokeWidth = width * 2);
    }
  }

  static Path _marks(List<Offset> points, double mark) {
    final marks = Path();
    for (final (index, point) in points.indexed) {
      for (final next in [
        points[(index + 1) % points.length],
        points[(index + points.length - 1) % points.length],
      ]) {
        final side = next - point;
        final reach = side.distance;
        if (reach <= 0) continue;
        final end =
            point + side / reach * (reach / 3 < mark ? reach / 3 : mark);
        marks
          ..moveTo(point.dx, point.dy)
          ..lineTo(end.dx, end.dy);
      }
    }
    return marks;
  }

  @override
  bool shouldRepaint(FractionOutlinePainter old) =>
      old.corners != corners ||
      old.color != color ||
      old.fill != fill ||
      old.halo != halo ||
      old.width != width ||
      old.mark != mark;
}
