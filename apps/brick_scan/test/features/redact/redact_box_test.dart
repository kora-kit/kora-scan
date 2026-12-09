import 'package:brick_scan/features/redact/domain/redact_box.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a box dragged in any direction stays inside the page', () {
    final box = RedactBox.between(
      pageId: 'p',
      fromX: 0.9,
      fromY: 0.8,
      toX: -0.3,
      toY: 1.4,
    );
    expect(box.x, 0);
    expect(box.y, closeTo(0.8, 1e-9));
    expect(box.width, closeTo(0.9, 1e-9));
    expect(box.height, closeTo(0.2, 1e-9));
  });

  test('moving and resizing never push a box past the page edge', () {
    final box = RedactBox.centred('p');
    final moved = box.movedBy(5, -5);
    expect(moved.x + moved.width, closeTo(1, 1e-9));
    expect(moved.y, 0);
    final grown = moved.resizedBy(5, 5);
    expect(grown.x + grown.width, closeTo(1, 1e-9));
    expect(grown.y + grown.height, closeTo(1, 1e-9));
    final shrunk = grown.resizedBy(-5, -5);
    expect(shrunk.bigEnough, isTrue);
    expect(shrunk.width, minRedactSide);
  });
}
