import 'dart:typed_data';

import 'package:brick_scan/features/capture/domain/preview_frame.dart';
import 'package:flutter_test/flutter_test.dart';

PreviewFrame _scene(int width, int height, int stride) {
  final luma = Uint8List(stride * height)..fillRange(0, stride * height, 255);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final inside =
          x >= width ~/ 4 &&
          x < width * 3 ~/ 4 &&
          y >= height ~/ 2 &&
          y < height;
      luma[y * stride + x] = inside ? 200 : 20;
    }
  }
  return PreviewFrame(
    luma: luma,
    width: width,
    height: height,
    rowStride: stride,
    quarterTurns: 1,
  );
}

void main() {
  test('a large padded frame shrinks to the asked side and keeps its '
      'scene', () {
    final small = _scene(3840, 2160, 3904).reduced(480);
    expect(small.width, 480);
    expect(small.height, 270);
    expect(small.rowStride, small.width);
    expect(small.luma, hasLength(small.width * small.height));
    expect(small.quarterTurns, 1);
    int at(double fx, double fy) =>
        small.luma[(fy * small.height).floor() * small.width +
            (fx * small.width).floor()];
    expect(at(0.5, 0.75), 200);
    expect(at(0.5, 0.25), 20);
    expect(at(0.1, 0.75), 20);
    expect(at(0.9, 0.9), 20);
    expect(small.luma.any((value) => value == 255), isFalse);
  });

  test('a frame already small enough, or one whose bytes are short, is '
      'left as it is', () {
    final fits = _scene(320, 240, 320);
    expect(fits.reduced(480), same(fits));
    final short = PreviewFrame(
      luma: Uint8List(100),
      width: 1920,
      height: 1080,
      rowStride: 1920,
    );
    expect(short.reduced(480), same(short));
  });
}
