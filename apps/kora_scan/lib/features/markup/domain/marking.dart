import 'package:flutter/foundation.dart';

enum MarkingKind { pen, highlight, note }

const penWidths = [0.004, 0.008, 0.014];
const highlightWidths = [0.02, 0.035, 0.05];
const maxNoteCharacters = 2000;
const maxMarkings = 500;
const markNudge = 0.02;
const highlightStrength = 0.45;
const markReach = 0.06;

typedef MarkPoint = ({double x, double y});

@immutable
class MarkColour {
  const new({
    required this.kind,
    required this.name,
    required this.red,
    required this.green,
    required this.blue,
  });

  final MarkingKind kind;
  final String name;
  final int red;
  final int green;
  final int blue;
}

@immutable
class Marking {
  const new({
    required this.id,
    required this.kind,
    required this.colour,
    this.width,
    this.points = const [],
    this.at,
    this.note,
  });

  final String id;
  final MarkingKind kind;
  final String colour;
  final double? width;
  final List<MarkPoint> points;
  final MarkPoint? at;
  final String? note;

  MarkPoint get anchor {
    final at = this.at;
    if (at != null) return at;
    if (points.isEmpty) return (x: 0.5, y: 0.5);
    var (x, y) = (0.0, 0.0);
    for (final point in points) {
      x += point.x;
      y += point.y;
    }
    return (x: x / points.length, y: y / points.length);
  }

  double distanceTo(MarkPoint point) {
    final at = this.at;
    if (at != null) return _between(point, at, at);
    var nearest = double.infinity;
    for (var i = 0; i < points.length; i++) {
      final distance = _between(point, points[i == 0 ? 0 : i - 1], points[i]);
      if (distance < nearest) nearest = distance;
    }
    return nearest;
  }

  static double _between(MarkPoint point, MarkPoint from, MarkPoint to) {
    final (lineX, lineY) = (to.x - from.x, to.y - from.y);
    final length = lineX * lineX + lineY * lineY;
    final along = length == 0
        ? 0.0
        : (((point.x - from.x) * lineX + (point.y - from.y) * lineY) / length)
              .clamp(0.0, 1.0);
    final (dx, dy) = (
      from.x + lineX * along - point.x,
      from.y + lineY * along - point.y,
    );
    return dx * dx + dy * dy;
  }
}
