import 'dart:typed_data';
import 'dart:ui';

import 'package:brick_scan/features/documents/domain/page_corners.dart';

final class PreviewFrame {
  const new({
    required this.luma,
    required this.width,
    required this.height,
    required this.rowStride,
    this.quarterTurns = 0,
  });

  final Uint8List luma;
  final int width;
  final int height;
  final int rowStride;
  final int quarterTurns;

  static const readSide = 800;

  PreviewFrame reduced(int maxSide) {
    final longest = width > height ? width : height;
    final step = (longest / maxSide).ceil();
    final fits =
        width > 0 &&
        height > 0 &&
        rowStride >= width &&
        luma.length >= rowStride * (height - 1) + width;
    if (step <= 1 || !fits) return this;
    final (near, far) = (step ~/ 4, (step * 3) ~/ 4);
    final (outWidth, outHeight) = (width ~/ step, height ~/ step);
    final small = Uint8List(outWidth * outHeight);
    for (var y = 0; y < outHeight; y++) {
      final upper = (y * step + near) * rowStride;
      final lower = (y * step + far) * rowStride;
      for (var x = 0; x < outWidth; x++) {
        final left = x * step + near;
        final right = x * step + far;
        small[y * outWidth + x] =
            (luma[upper + left] +
                luma[upper + right] +
                luma[lower + left] +
                luma[lower + right] +
                2) >>
            2;
      }
    }
    return PreviewFrame(
      luma: small,
      width: outWidth,
      height: outHeight,
      rowStride: outWidth,
      quarterTurns: quarterTurns,
    );
  }
}

final class PreviewReading {
  const new({
    this.outline,
    this.dark = false,
    this.glare = false,
    this.blurred = false,
  });

  final PageCorners? outline;
  final bool dark;
  final bool glare;
  final bool blurred;
}

PageCorners turnFractions(PageCorners corners, int quarterTurns) {
  var turned = corners;
  for (var i = 0; i < quarterTurns % 4; i++) {
    Offset clockwise(Offset p) => Offset(1 - p.dy, p.dx);
    turned = PageCorners(
      topLeft: clockwise(turned.bottomLeft),
      topRight: clockwise(turned.topLeft),
      bottomRight: clockwise(turned.topRight),
      bottomLeft: clockwise(turned.bottomRight),
    );
  }
  return turned;
}
