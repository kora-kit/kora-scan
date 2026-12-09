import 'package:brick_scan/features/combine/domain/split_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('long titles are shortened but every part keeps its number', () {
    final parts = splitParts(
      [(first: 1, last: 1), (first: 2, last: 2)],
      'x' * 100,
      (base, number) => '$base ($number)',
    );
    expect(parts.map((p) => p.title.length), everyElement(80));
    expect(parts.map((p) => p.title.substring(76)), [' (1)', ' (2)']);
  });
}
