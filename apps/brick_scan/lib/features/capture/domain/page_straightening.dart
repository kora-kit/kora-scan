import 'dart:typed_data';
import 'dart:ui';

import 'package:brick_scan/features/capture/domain/captured_page.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';

extension PageStraightening on CapturedPage {
  PageCorners? get detectedFractions {
    final corners = detected;
    if (corners == null || width <= 0 || height <= 0) return null;
    Offset part(Corner corner) =>
        Offset(corners[corner].dx / width, corners[corner].dy / height);
    return PageCorners(
      topLeft: part(Corner.topLeft),
      topRight: part(Corner.topRight),
      bottomRight: part(Corner.bottomRight),
      bottomLeft: part(Corner.bottomLeft),
    );
  }

  Size get straightenedSize {
    final corners = detected;
    final whole = Size(width.toDouble(), height.toDouble());
    if (corners == null) return whole;
    final across =
        ((corners.topRight - corners.topLeft).distance +
            (corners.bottomRight - corners.bottomLeft).distance) /
        2;
    final down =
        ((corners.bottomLeft - corners.topLeft).distance +
            (corners.bottomRight - corners.topRight).distance) /
        2;
    return across >= 1 && down >= 1 ? Size(across, down) : whole;
  }
}

Rect boundsOf(PageCorners corners) => Rect.fromPoints(
  Offset(
    _least(corners, (point) => point.dx),
    _least(corners, (point) => point.dy),
  ),
  Offset(
    -_least(corners, (point) => -point.dx),
    -_least(corners, (point) => -point.dy),
  ),
);

double _least(PageCorners corners, double Function(Offset point) of) => Corner
    .values
    .map((corner) => of(corners[corner]))
    .reduce((a, b) => a < b ? a : b);

Float64List? straightening(PageCorners fractions, Size box) {
  final p0 = fractions.topLeft.scale(box.width, box.height);
  final p1 = fractions.topRight.scale(box.width, box.height);
  final p2 = fractions.bottomRight.scale(box.width, box.height);
  final p3 = fractions.bottomLeft.scale(box.width, box.height);
  final d1 = p1 - p2;
  final d2 = p3 - p2;
  final sum = p0 - p1 + p2 - p3;
  final cross = d1.dx * d2.dy - d2.dx * d1.dy;
  if (cross.abs() < 1e-9 || box.isEmpty) return null;
  final g = (sum.dx * d2.dy - d2.dx * sum.dy) / cross;
  final h = (d1.dx * sum.dy - sum.dx * d1.dy) / cross;
  final a = p1.dx - p0.dx + g * p1.dx;
  final b = p3.dx - p0.dx + h * p3.dx;
  final c = p0.dx;
  final d = p1.dy - p0.dy + g * p1.dy;
  final e = p3.dy - p0.dy + h * p3.dy;
  final f = p0.dy;
  final m00 = (e - f * h) * box.width;
  final m01 = (c * h - b) * box.width;
  final m02 = (b * f - c * e) * box.width;
  final m10 = (f * g - d) * box.height;
  final m11 = (a - c * g) * box.height;
  final m12 = (c * d - a * f) * box.height;
  final m20 = d * h - e * g;
  final m21 = b * g - a * h;
  final m22 = a * e - b * d;
  final all = [m00, m01, m02, m10, m11, m12, m20, m21, m22];
  if (m22.abs() < 1e-12 || all.any((value) => !value.isFinite)) return null;
  return Float64List.fromList([
    m00 / m22,
    m10 / m22,
    0,
    m20 / m22,
    m01 / m22,
    m11 / m22,
    0,
    m21 / m22,
    0,
    0,
    1,
    0,
    m02 / m22,
    m12 / m22,
    0,
    1,
  ]);
}

Offset straightened(Float64List matrix, Offset point) {
  final w = matrix[3] * point.dx + matrix[7] * point.dy + matrix[15];
  return Offset(
    (matrix[0] * point.dx + matrix[4] * point.dy + matrix[12]) / w,
    (matrix[1] * point.dx + matrix[5] * point.dy + matrix[13]) / w,
  );
}
