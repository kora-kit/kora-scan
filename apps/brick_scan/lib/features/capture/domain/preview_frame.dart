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
