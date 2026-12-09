import 'package:brick_scan/features/capture/domain/outline_tracker.dart';
import 'package:brick_scan/features/capture/domain/preview_frame.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:flutter_test/flutter_test.dart';

PageCorners _page([double shift = 0]) => PageCorners(
  topLeft: Offset(0.2 + shift, 0.2),
  topRight: Offset(0.8 + shift, 0.2),
  bottomRight: Offset(0.8 + shift, 0.8),
  bottomLeft: Offset(0.2 + shift, 0.8),
);

OutlineStatus _feedAll(OutlineTracker tracker, Iterable<PageCorners?> frames) {
  var status = tracker.view.status;
  for (final frame in frames) {
    status = tracker.feed(frame).status;
  }
  return status;
}

void main() {
  test('one frame with a page shows nothing until the page settles', () {
    final tracker = OutlineTracker();
    expect(tracker.feed(_page()).status, OutlineStatus.none);
    expect(_feedAll(tracker, [_page(), _page()]), OutlineStatus.found);
  });

  test('a page held still becomes steady, a moving one does not', () {
    final still = OutlineTracker();
    expect(_feedAll(still, List.filled(12, _page())), OutlineStatus.steady);
    final moving = OutlineTracker();
    expect(
      _feedAll(moving, [for (var i = 0; i < 12; i++) _page(i * 0.03)]),
      OutlineStatus.found,
    );
  });

  test('a single missed frame keeps the outline, a run of misses hides it', () {
    final tracker = OutlineTracker();
    _feedAll(tracker, List.filled(4, _page()));
    expect(tracker.feed(null).status, OutlineStatus.found);
    expect(tracker.feed(null).corners, isNotNull);
    expect(_feedAll(tracker, List.filled(4, null)), OutlineStatus.none);
    expect(tracker.view.corners, isNull);
  });

  test('a jump to another page starts settling again', () {
    final tracker = OutlineTracker();
    _feedAll(tracker, List.filled(12, _page()));
    final jumped = tracker.feed(_page(0.15));
    expect(jumped.status, OutlineStatus.found);
    expect(jumped.corners, _page(0.15));
    expect(
      _feedAll(tracker, List.filled(12, _page(0.15))),
      OutlineStatus.steady,
    );
  });

  test('a jittering reading moves the shown outline less than it moved', () {
    final tracker = OutlineTracker();
    _feedAll(tracker, List.filled(4, _page()));
    final shown = tracker.feed(_page(0.04)).corners!;
    expect(shown.topLeft.dx, greaterThan(_page().topLeft.dx));
    expect(shown.topLeft.dx, lessThan(_page(0.04).topLeft.dx));
    final settled = _feedAll(tracker, List.filled(12, _page(0.04)));
    expect(settled, OutlineStatus.steady);
    expect(
      (tracker.view.corners!.topLeft - _page(0.04).topLeft).distance,
      lessThan(0.001),
    );
  });

  test('a quarter turn moves the top edge of the frame to the right side', () {
    const strip = PageCorners(
      topLeft: Offset(0.1, 0),
      topRight: Offset(0.9, 0),
      bottomRight: Offset(0.9, 0.2),
      bottomLeft: Offset(0.1, 0.2),
    );
    final turned = turnFractions(strip, 1);
    for (final corner in Corner.values) {
      expect(turned[corner].dx, greaterThanOrEqualTo(0.8));
    }
    expect(turned.topLeft.dy, lessThan(turned.bottomLeft.dy));
    expect(turned.topLeft.dx, lessThan(turned.topRight.dx));
    expect(turnFractions(strip, 4), strip);
  });
}
