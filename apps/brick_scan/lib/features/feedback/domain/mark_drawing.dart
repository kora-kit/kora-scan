import 'dart:math' as math;
import 'dart:ui';

import 'package:brick_scan/features/feedback/domain/feedback_picture.dart';

const lineWidthShare = 0.008;
const highlightWidthShare = 0.045;
const highlightStrength = 0.4;
const arrowHeadShare = 0.06;
const double arrowHeadAngle = math.pi / 7;

void drawMarks(Canvas canvas, Size size, Iterable<PictureMark> marks) {
  final shortest = size.shortestSide;
  for (final mark in marks) {
    if (mark.points.isEmpty) continue;
    final spots = [
      for (final point in mark.points)
        Offset(point.x * size.width, point.y * size.height),
    ];
    final highlight = mark.shape == MarkShape.highlight;
    final colour = Color(mark.argb);
    final paint = Paint()
      ..color = highlight ? colour.withValues(alpha: highlightStrength) : colour
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth =
          shortest * (highlight ? highlightWidthShare : lineWidthShare);
    switch (mark.shape) {
      case MarkShape.box:
        canvas.drawRect(Rect.fromPoints(spots.first, spots.last), paint);
      case MarkShape.arrow:
        canvas.drawPath(_arrow(spots.first, spots.last, shortest), paint);
      case MarkShape.highlight:
        final path = Path()..moveTo(spots.first.dx, spots.first.dy);
        for (final spot in spots) {
          path.lineTo(spot.dx, spot.dy);
        }
        canvas.drawPath(path, paint);
    }
  }
}

Path _arrow(Offset from, Offset to, double shortest) {
  final path = Path()
    ..moveTo(from.dx, from.dy)
    ..lineTo(to.dx, to.dy);
  final line = to - from;
  if (line.distance == 0) return path;
  final head = math.min(line.distance / 2, shortest * arrowHeadShare);
  final back = line.direction + math.pi;
  for (final turn in [-arrowHeadAngle, arrowHeadAngle]) {
    final tip = to + Offset.fromDirection(back + turn, head);
    path
      ..moveTo(to.dx, to.dy)
      ..lineTo(tip.dx, tip.dy);
  }
  return path;
}
