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

class _Watch {
  DateTime now = DateTime.utc(2026, 12, 9);
  late final tracker = OutlineTracker(() => now);

  OutlineView after(int milliseconds, PageCorners? reading) {
    now = now.add(Duration(milliseconds: milliseconds));
    return tracker.feed(reading);
  }

  OutlineView hold(
    int milliseconds,
    PageCorners? Function(int frame) reading, {
    int every = 50,
  }) {
    var view = tracker.view;
    for (var frame = 0; frame * every < milliseconds; frame++) {
      view = after(every, reading(frame));
    }
    return view;
  }
}

void main() {
  test('a page shows after a moment of agreeing readings, not at once', () {
    final watch = _Watch();
    expect(watch.after(0, _page()).status, OutlineStatus.none);
    expect(watch.after(100, _page()).status, OutlineStatus.none);
    expect(watch.after(60, _page()).status, OutlineStatus.found);
  });

  test('how soon a page shows does not depend on the frame rate', () {
    for (final every in [10, 25, 50]) {
      final watch = _Watch()..after(0, _page());
      expect(
        watch.hold(100, (_) => _page(), every: every).status,
        OutlineStatus.none,
      );
      expect(
        watch.hold(100, (_) => _page(), every: every).status,
        OutlineStatus.found,
      );
    }
  });

  test('a page held still becomes steady, a moving one does not', () {
    final still = _Watch();
    expect(still.hold(700, (_) => _page()).status, OutlineStatus.found);
    expect(still.hold(200, (_) => _page()).status, OutlineStatus.steady);
    final moving = _Watch();
    final view = moving.hold(2000, (frame) => _page(frame * 0.02));
    expect(view.status, OutlineStatus.found);
    expect(view.steadiness, lessThan(0.5));
  });

  test('a hand that shakes a little still reaches steady', () {
    final watch = _Watch();
    final view = watch.hold(
      1000,
      (frame) => _page(const [0.0, 0.012, -0.01, 0.006][frame % 4]),
    );
    expect(view.status, OutlineStatus.steady);
  });

  test('steadiness rises with the time held and falls when the page moves', () {
    final watch = _Watch()..hold(200, (_) => _page());
    final early = watch.tracker.view.steadiness;
    final later = watch.hold(300, (_) => _page()).steadiness;
    expect(early, greaterThan(0));
    expect(later, greaterThan(early));
    expect(later, lessThan(1));
    expect(watch.after(50, _page(0.06)).steadiness, lessThan(early));
  });

  test('a short gap keeps the outline and its progress, a long one hides '
      'it', () {
    final watch = _Watch()..hold(600, (_) => _page());
    final before = watch.tracker.view;
    final during = watch.hold(400, (_) => null);
    expect(during.status, OutlineStatus.found);
    expect(during.corners, before.corners);
    expect(watch.hold(300, (_) => _page()).status, OutlineStatus.steady);
    expect(watch.hold(600, (_) => null).status, OutlineStatus.none);
    expect(watch.tracker.view.corners, isNull);
  });

  test('a jump to another page starts settling again', () {
    final watch = _Watch()..hold(1000, (_) => _page());
    final jumped = watch.after(50, _page(0.15));
    expect(jumped.status, OutlineStatus.found);
    expect(jumped.corners, _page(0.15));
    expect(jumped.steadiness, 0);
    expect(watch.hold(900, (_) => _page(0.15)).status, OutlineStatus.steady);
  });

  test('a jittering reading moves the shown outline less than it moved', () {
    final watch = _Watch()..hold(300, (_) => _page());
    final shown = watch.after(50, _page(0.04)).corners!;
    expect(shown.topLeft.dx, greaterThan(_page().topLeft.dx));
    expect(shown.topLeft.dx, lessThan(_page(0.04).topLeft.dx));
    final settled = watch.hold(1000, (_) => _page(0.04));
    expect(settled.status, OutlineStatus.steady);
    expect(
      (settled.corners!.topLeft - _page(0.04).topLeft).distance,
      lessThan(0.001),
    );
  });

  test('a taken page is not fresh again while it stays or blinks', () {
    final watch = _Watch()..hold(1000, (_) => _page());
    expect(watch.tracker.view.fresh, isTrue);
    expect(watch.tracker.taken().fresh, isFalse);
    expect(watch.hold(3000, (_) => _page(0.01)).fresh, isFalse);
    expect(watch.hold(300, (_) => null).fresh, isFalse);
    expect(watch.hold(1000, (_) => _page()).fresh, isFalse);
    expect(watch.hold(800, (_) => null).fresh, isFalse);
    final back = watch.hold(1000, (_) => _page());
    expect(back.status, OutlineStatus.steady);
    expect(back.fresh, isFalse);
  });

  test('a taken page is fresh again after a second without any page', () {
    final watch = _Watch()..hold(1000, (_) => _page());
    watch.tracker.taken();
    watch.hold(1200, (_) => null);
    final next = watch.hold(1000, (_) => _page());
    expect(next.status, OutlineStatus.steady);
    expect(next.fresh, isTrue);
  });

  test('a clearly different outline is fresh without any gap', () {
    final watch = _Watch()..hold(1000, (_) => _page());
    watch.tracker.taken();
    expect(watch.after(50, _page(0.1)).fresh, isFalse);
    expect(watch.after(50, _page(0.14)).fresh, isTrue);
    expect(watch.hold(100, (_) => _page()).fresh, isTrue);
  });

  test('a picture taken with no page in view leaves the next page fresh', () {
    final watch = _Watch();
    expect(watch.tracker.taken().fresh, isTrue);
    expect(watch.hold(1000, (_) => _page()).fresh, isTrue);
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
