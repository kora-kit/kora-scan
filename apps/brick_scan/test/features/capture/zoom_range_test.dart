import 'package:brick_scan/features/capture/domain/page_camera.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a camera with a wide lens offers wide, normal and closer stops', () {
    const range = ZoomRange(min: 0.6, max: 10);
    expect(range.home, 1);
    expect(range.stops, [0.6, 1, 2, 5]);
  });

  test('a camera that only zooms a little offers what it can reach', () {
    const range = ZoomRange(min: 1, max: 4);
    expect(range.stops, [1, 2]);
  });

  test('a camera that starts closer than normal starts at its widest', () {
    const range = ZoomRange(min: 1.5, max: 3);
    expect(range.home, 1.5);
    expect(range.stops, [1.5, 2]);
  });

  test('a pinched zoom belongs to the stop it is nearest', () {
    const range = ZoomRange(min: 0.6, max: 10);
    expect(range.nearestStop(1.3), 1);
    expect(range.nearestStop(1.8), 2);
    expect(range.nearestStop(0.7), 0.6);
  });
}
