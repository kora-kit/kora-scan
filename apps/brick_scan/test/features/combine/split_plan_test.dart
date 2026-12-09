import 'package:brick_scan/features/combine/domain/split_plan.dart';
import 'package:brick_scan/features/combine/presentation/split_results.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('long titles are shortened but every part keeps its page range', () {
    final l10n = AppLocalizationsEn();
    final parts = titledParts(
      [(first: 1, last: 2), (first: 3, last: 3)],
      'x' * 100,
      l10n,
    );
    expect(parts.map((p) => p.title.length), everyElement(80));
    expect(parts.first.title, endsWith(l10n.exportSplitPartPages('', 1, 2)));
    expect(parts.last.title, endsWith(l10n.exportSplitPartPage('', 3)));
  });

  test('picked groups become ranges in group order', () {
    expect(groupRanges({4: 2, 5: 2, 1: 1, 2: 1}), [
      (first: 1, last: 2),
      (first: 4, last: 5),
    ]);
  });

  test('a group with a gap cannot become a range', () {
    expect(groupRanges({1: 1, 3: 1}), isNull);
  });

  test('every page alone gives one range per page in order', () {
    expect(eachPageRanges(3), [
      (first: 1, last: 1),
      (first: 2, last: 2),
      (first: 3, last: 3),
    ]);
  });
}
