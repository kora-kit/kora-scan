import 'package:flutter/foundation.dart';

const minRedactSide = 0.02;
const redactNudge = 0.02;

@immutable
class RedactBox {
  const new({
    required this.pageId,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  factory centred(String pageId) =>
      RedactBox(pageId: pageId, x: 0.3, y: 0.45, width: 0.4, height: 0.1);

  factory between({
    required String pageId,
    required double fromX,
    required double fromY,
    required double toX,
    required double toY,
  }) {
    double inPage(double value) => value.clamp(0.0, 1.0);
    final left = inPage(fromX < toX ? fromX : toX);
    final top = inPage(fromY < toY ? fromY : toY);
    final right = inPage(fromX < toX ? toX : fromX);
    final bottom = inPage(fromY < toY ? toY : fromY);
    return RedactBox(
      pageId: pageId,
      x: left,
      y: top,
      width: right - left,
      height: bottom - top,
    );
  }

  final String pageId;
  final double x;
  final double y;
  final double width;
  final double height;

  bool get bigEnough => width >= minRedactSide && height >= minRedactSide;

  RedactBox movedBy(double dx, double dy) => RedactBox(
    pageId: pageId,
    x: (x + dx).clamp(0.0, 1.0 - width),
    y: (y + dy).clamp(0.0, 1.0 - height),
    width: width,
    height: height,
  );

  RedactBox resizedBy(double dw, double dh) => RedactBox(
    pageId: pageId,
    x: x,
    y: y,
    width: (width + dw).clamp(minRedactSide, 1.0 - x),
    height: (height + dh).clamp(minRedactSide, 1.0 - y),
  );

  @override
  bool operator ==(Object other) =>
      other is RedactBox &&
      other.pageId == pageId &&
      other.x == x &&
      other.y == y &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(pageId, x, y, width, height);
}
