import 'package:brick_scan/features/sign/domain/sign_placement.dart';
import 'package:flutter_test/flutter_test.dart';

const _pageAspect = 1.4;

SignPlacement _placed() => SignPlacement.centred(
  pageId: 'p',
  signatureId: 's',
  inkAspect: 0.3,
  pageAspect: _pageAspect,
);

void _expectInside(SignPlacement placement) {
  expect(placement.left, greaterThanOrEqualTo(0));
  expect(placement.top, greaterThanOrEqualTo(0));
  expect(placement.left + placement.width, lessThanOrEqualTo(1));
  expect(
    placement.top + placement.heightOn(_pageAspect),
    lessThanOrEqualTo(1 + 1e-9),
  );
}

void main() {
  test('a signature dragged past any edge stays wholly on the page', () {
    for (final (dx, dy) in [(5.0, 0.0), (-5.0, 0.0), (0.0, 5.0), (0.0, -5.0)]) {
      _expectInside(_placed().movedBy(dx, dy, _pageAspect));
    }
  });

  test('resizing stops at a legible minimum and at the page width', () {
    expect(
      _placed().resizedBy(-1, _pageAspect).width,
      closeTo(minSignatureWidth, 1e-9),
    );
    final widest = _placed().resizedBy(5, _pageAspect);
    expect(widest.width, 1);
    _expectInside(widest);
  });

  test('a tall drawing on a wide page is limited by the page height', () {
    final tall = SignPlacement.centred(
      pageId: 'p',
      signatureId: 's',
      inkAspect: 3,
      pageAspect: 0.5,
    ).resizedBy(5, 0.5);
    expect(tall.heightOn(0.5), closeTo(1, 1e-9));
  });
}
