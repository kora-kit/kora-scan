import 'dart:typed_data';

import 'package:brick_scan/features/capture/domain/outline_tracker.dart';
import 'package:brick_scan/features/capture/domain/page_glimpse.dart';
import 'package:brick_scan/features/capture/domain/preview_frame.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:flutter_test/flutter_test.dart';

const _page = PageCorners(
  topLeft: Offset(0.2, 0.2),
  topRight: Offset(0.8, 0.2),
  bottomRight: Offset(0.8, 0.8),
  bottomLeft: Offset(0.2, 0.8),
);

PreviewFrame _frame({
  int stripes = 4,
  int lift = 0,
  int grain = 0,
  bool covered = false,
}) {
  const width = 200;
  const height = 200;
  final luma = Uint8List(width * height);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final band = (y * stripes ~/ height).isEven ? 200 : 90;
      final noise = grain == 0 ? 0 : ((x * 7 + y * 13) % (2 * grain)) - grain;
      final hand = covered && x > 70 && x < 150;
      luma[y * width + x] = ((hand ? 40 : band) + lift + noise).clamp(0, 255);
    }
  }
  return PreviewFrame(luma: luma, width: width, height: height, rowStride: 200);
}

class _Watch {
  DateTime now = DateTime.utc(2026, 12, 9);
  late final tracker = OutlineTracker(() => now);

  OutlineView hold(int milliseconds, PreviewFrame frame, {bool seen = true}) {
    var view = tracker.view;
    for (var passed = 0; passed < milliseconds; passed += 50) {
      now = now.add(const Duration(milliseconds: 50));
      view = tracker.feed(
        seen ? _page : null,
        look: (corners) => PageGlimpse.of(frame, corners),
      );
    }
    return view;
  }
}

void main() {
  test('the same page under brighter light and grain reads as unchanged', () {
    final before = PageGlimpse.of(_frame(), _page);
    final after = PageGlimpse.of(_frame(lift: 30, grain: 6), _page);
    expect(before, isNotNull);
    expect(after!.differsFrom(before!), isFalse);
  });

  test('another page in the same place reads as changed', () {
    final before = PageGlimpse.of(_frame(), _page);
    final after = PageGlimpse.of(_frame(stripes: 7), _page);
    expect(after!.differsFrom(before!), isTrue);
  });

  test('a frame without picture data gives no glimpse', () {
    final empty = PreviewFrame(
      luma: Uint8List(0),
      width: 200,
      height: 200,
      rowStride: 200,
    );
    expect(PageGlimpse.of(empty, _page), isNull);
  });

  test('a taken page whose outline flickers away is not taken again', () {
    final watch = _Watch()..hold(1200, _frame());
    watch.tracker.taken();
    watch
      ..hold(1000, _frame())
      ..hold(2500, _frame(), seen: false);
    expect(watch.hold(1500, _frame()).fresh, isFalse);
  });

  test('a taken page is fresh again once a hand passes over it', () {
    final watch = _Watch()..hold(1200, _frame());
    watch.tracker.taken();
    watch
      ..hold(1000, _frame())
      ..hold(300, _frame(covered: true), seen: false);
    expect(watch.hold(1200, _frame()).fresh, isTrue);
  });

  test('a new page put in the same place is fresh', () {
    final watch = _Watch()..hold(1200, _frame());
    watch.tracker.taken();
    watch.hold(1000, _frame());
    expect(watch.hold(1200, _frame(stripes: 7)).fresh, isTrue);
  });

  test('light changing while the picture is taken does not retake it', () {
    final watch = _Watch()..hold(1200, _frame());
    watch.tracker.taken();
    watch.hold(400, _frame(stripes: 7));
    expect(watch.hold(2000, _frame(stripes: 7)).fresh, isFalse);
  });
}
