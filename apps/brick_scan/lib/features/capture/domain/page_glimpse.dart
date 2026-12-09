import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:brick_scan/features/capture/domain/preview_frame.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';

final class PageGlimpse {
  const new(this.cells);

  final Float32List cells;

  static const side = 12;
  static const inset = 0.12;
  static const flatness = 12.0;
  static const changed = 0.6;

  static PageGlimpse? of(PreviewFrame frame, PageCorners corners) {
    final fits =
        frame.width > 2 &&
        frame.height > 2 &&
        frame.rowStride >= frame.width &&
        frame.luma.length >= frame.rowStride * (frame.height - 1) + frame.width;
    if (!fits) return null;
    final placed = turnFractions(corners, 4 - frame.quarterTurns % 4);
    final reach = math.max(1, frame.width ~/ 200);
    final cells = Float32List(side * side);
    var total = 0.0;
    for (var row = 0; row < side; row++) {
      final down = inset + (1 - 2 * inset) * row / (side - 1);
      for (var column = 0; column < side; column++) {
        final across = inset + (1 - 2 * inset) * column / (side - 1);
        final upper = Offset.lerp(placed.topLeft, placed.topRight, across);
        final lower = Offset.lerp(
          placed.bottomLeft,
          placed.bottomRight,
          across,
        );
        final point = Offset.lerp(upper, lower, down) ?? Offset.zero;
        final value = _around(frame, point, reach);
        cells[row * side + column] = value;
        total += value;
      }
    }
    final mean = total / cells.length;
    var spread = 0.0;
    for (final cell in cells) {
      spread += (cell - mean) * (cell - mean);
    }
    final scale = math.max(math.sqrt(spread / cells.length), flatness);
    for (var i = 0; i < cells.length; i++) {
      cells[i] = (cells[i] - mean) / scale;
    }
    return PageGlimpse(cells);
  }

  bool differsFrom(PageGlimpse other) {
    if (other.cells.length != cells.length) return true;
    var total = 0.0;
    for (var i = 0; i < cells.length; i++) {
      total += (cells[i] - other.cells[i]).abs();
    }
    return total / cells.length > changed;
  }

  static double _around(PreviewFrame frame, Offset point, int reach) {
    final x = (point.dx * (frame.width - 1)).round();
    final y = (point.dy * (frame.height - 1)).round();
    var total = 0;
    for (final dy in const [-1, 0, 1]) {
      final row = (y + dy * reach).clamp(0, frame.height - 1);
      for (final dx in const [-1, 0, 1]) {
        final column = (x + dx * reach).clamp(0, frame.width - 1);
        total += frame.luma[row * frame.rowStride + column];
      }
    }
    return total / 9;
  }
}
