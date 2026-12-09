import 'dart:math' as math;
import 'dart:ui';

import 'package:brick_scan/features/documents/domain/page_trim.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/editing/domain/page_rules.dart';

enum TrimShape { free, preset, square }

enum TrimPart {
  frame,
  topLeft,
  topRight,
  bottomRight,
  bottomLeft,
  top,
  right,
  bottom,
  left,
}

const List<TrimPart> trimCorners = [
  TrimPart.topLeft,
  TrimPart.topRight,
  TrimPart.bottomRight,
  TrimPart.bottomLeft,
];

const List<TrimPart> trimEdges = [
  TrimPart.top,
  TrimPart.right,
  TrimPart.bottom,
  TrimPart.left,
];

const _minGap = 0.02;
const trimNudge = 0.01;

double straightAspect(ScanPage page) {
  final corners = page.corners;
  final (width, height) = corners == null
      ? (page.width.toDouble(), page.height.toDouble())
      : (
          ((corners.topRight - corners.topLeft).distance +
                  (corners.bottomRight - corners.bottomLeft).distance) /
              2,
          ((corners.bottomLeft - corners.topLeft).distance +
                  (corners.bottomRight - corners.topRight).distance) /
              2,
        );
  final aspect = height <= 0 ? 1.0 : width / height;
  final size = page.pageSize;
  if (size == null) return aspect;
  final paper = paperMillimetres(size);
  final long = math.max(paper.width, paper.height);
  final short = math.min(paper.width, paper.height);
  return aspect >= 1 ? long / short : short / long;
}

double displayAspect(ScanPage page, int localTurns) {
  final aspect = straightAspect(page);
  return (page.quarterTurns + localTurns).isOdd ? 1 / aspect : aspect;
}

double? shapeRatio(TrimShape shape, ScanPage page, double aspect) {
  switch (shape) {
    case TrimShape.free:
      return null;
    case TrimShape.square:
      return 1;
    case TrimShape.preset:
      final size = page.pageSize;
      if (size == null) return null;
      final paper = paperMillimetres(size);
      final long = math.max(paper.width, paper.height);
      final short = math.min(paper.width, paper.height);
      return aspect >= 1 ? long / short : short / long;
  }
}

PageTrim _edges(double left, double top, double right, double bottom) =>
    PageTrim(x: left, y: top, width: right - left, height: bottom - top);

PageTrim fitShape(PageTrim frame, double ratio, double aspect) {
  final centre = Offset(frame.x + frame.width / 2, frame.y + frame.height / 2);
  final area = frame.width * aspect * frame.height;
  var height = math.sqrt(area / ratio);
  var width = ratio * height;
  final scale = math.min(1, math.min(aspect / width, 1 / height));
  width = width * scale / aspect;
  height *= scale;
  return PageTrim(
    x: (centre.dx - width / 2).clamp(0, 1 - width),
    y: (centre.dy - height / 2).clamp(0, 1 - height),
    width: width,
    height: height,
  );
}

PageTrim moveFrame(PageTrim frame, Offset by) => frame.copyWith(
  x: (frame.x + by.dx).clamp(0, 1 - frame.width),
  y: (frame.y + by.dy).clamp(0, 1 - frame.height),
);

PageTrim dragEdge(PageTrim frame, TrimPart edge, Offset by) {
  var (left, top, right, bottom) = (
    frame.x,
    frame.y,
    frame.right,
    frame.bottom,
  );
  switch (edge) {
    case TrimPart.left:
      left = (left + by.dx).clamp(0, right - _minGap);
    case TrimPart.right:
      right = (right + by.dx).clamp(left + _minGap, 1);
    case TrimPart.top:
      top = (top + by.dy).clamp(0, bottom - _minGap);
    case TrimPart.bottom:
      bottom = (bottom + by.dy).clamp(top + _minGap, 1);
    case _:
      return frame;
  }
  return _edges(left, top, right, bottom);
}

PageTrim dragCorner(
  PageTrim frame,
  TrimPart corner,
  Offset by, {
  required double? ratio,
  required double aspect,
}) {
  final movesLeft = corner == TrimPart.topLeft || corner == TrimPart.bottomLeft;
  final movesTop = corner == TrimPart.topLeft || corner == TrimPart.topRight;
  if (ratio == null) {
    final across = dragEdge(
      frame,
      movesLeft ? TrimPart.left : TrimPart.right,
      by,
    );
    return dragEdge(across, movesTop ? TrimPart.top : TrimPart.bottom, by);
  }
  final anchorX = movesLeft ? frame.right : frame.x;
  final anchorY = movesTop ? frame.bottom : frame.y;
  final reachX = (movesLeft ? frame.x : frame.right) + by.dx;
  final roomX = movesLeft ? anchorX : 1 - anchorX;
  final roomY = movesTop ? anchorY : 1 - anchorY;
  var width = (movesLeft ? anchorX - reachX : reachX - anchorX)
      .clamp(math.min(_minGap, roomX), roomX)
      .toDouble();
  var height = width * aspect / ratio;
  if (height > roomY) {
    height = roomY;
    width = height * ratio / aspect;
  }
  return PageTrim(
    x: movesLeft ? anchorX - width : anchorX,
    y: movesTop ? anchorY - height : anchorY,
    width: width,
    height: height,
  );
}

PageTrim dragPart(
  PageTrim frame,
  TrimPart part,
  Offset by, {
  required double? ratio,
  required double aspect,
}) => switch (part) {
  TrimPart.frame => moveFrame(frame, by),
  TrimPart.topLeft ||
  TrimPart.topRight ||
  TrimPart.bottomRight ||
  TrimPart.bottomLeft => dragCorner(
    frame,
    part,
    by,
    ratio: ratio,
    aspect: aspect,
  ),
  _ => ratio == null ? dragEdge(frame, part, by) : frame,
};
