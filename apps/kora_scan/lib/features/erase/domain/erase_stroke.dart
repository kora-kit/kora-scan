import 'dart:math' as math;

import 'package:flutter/foundation.dart';

typedef ErasePoint = ({double x, double y});

const eraseBrushes = [0.03, 0.06, 0.12];
const eraseNudge = 0.02;
const eraseBoxLength = 0.2;
const eraseBoxWidth = 0.08;
const maxEraseWidth = 0.5;
const minEraseWidth = 0.01;

@immutable
class EraseStroke {
  const new({required this.width, required this.points});

  factory box() => const EraseStroke(
    width: eraseBoxWidth,
    points: [
      (x: 0.5 - eraseBoxLength / 2, y: 0.5),
      (x: 0.5 + eraseBoxLength / 2, y: 0.5),
    ],
  );

  final double width;
  final List<ErasePoint> points;

  EraseStroke movedBy(double dx, double dy) {
    var (x, y) = (dx, dy);
    for (final point in points) {
      x = x.clamp(-point.x, 1 - point.x);
      y = y.clamp(-point.y, 1 - point.y);
    }
    return EraseStroke(
      width: width,
      points: [for (final point in points) (x: point.x + x, y: point.y + y)],
    );
  }

  EraseStroke grownBy({double length = 0, double thickness = 0}) {
    final (first, last) = (points.first, points.last);
    final half = math.max(0, (last.x - first.x) / 2 + length / 2);
    final middle = (first.x + last.x) / 2;
    return EraseStroke(
      width: (width + thickness).clamp(minEraseWidth, maxEraseWidth),
      points: [
        (x: (middle - half).clamp(0.0, 1.0), y: first.y),
        (x: (middle + half).clamp(0.0, 1.0), y: last.y),
      ],
    );
  }
}

List<EraseStroke> unpainted(
  List<EraseStroke> strokes,
  List<ErasePoint> path,
  double brush,
  double aspect,
) {
  bool rubbed(ErasePoint point, double reach) => path.any((spot) {
    final (dx, dy) = (spot.x - point.x, (spot.y - point.y) / aspect);
    return dx * dx + dy * dy <= reach * reach;
  });
  final kept = <EraseStroke>[];
  for (final stroke in strokes) {
    final reach = brush / 2 + stroke.width / 2;
    var run = <ErasePoint>[];
    for (final point in stroke.points) {
      if (!rubbed(point, reach)) {
        run.add(point);
        continue;
      }
      if (run.isNotEmpty) {
        kept.add(EraseStroke(width: stroke.width, points: run));
      }
      run = [];
    }
    if (run.isNotEmpty) kept.add(EraseStroke(width: stroke.width, points: run));
  }
  return kept;
}
