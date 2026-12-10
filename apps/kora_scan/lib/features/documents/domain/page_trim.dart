import 'package:freezed_annotation/freezed_annotation.dart';

part 'page_trim.freezed.dart';

enum TrimProblem { outsidePage, tooSmall }

const minTrimShare = 0.1;
const _slack = 1e-6;

@freezed
abstract class PageTrim with _$PageTrim {
  const factory({
    required double x,
    required double y,
    required double width,
    required double height,
  }) = _PageTrim;

  const new _();

  static const whole = PageTrim(x: 0, y: 0, width: 1, height: 1);

  bool get isWhole =>
      x <= _slack && y <= _slack && width >= 1 - _slack && height >= 1 - _slack;

  double get right => x + width;

  double get bottom => y + height;

  PageTrim turned(int quarterTurns) {
    var trim = this;
    for (var turn = 0; turn < quarterTurns % 4; turn++) {
      trim = PageTrim(
        x: 1 - trim.y - trim.height,
        y: trim.x,
        width: trim.height,
        height: trim.width,
      );
    }
    return trim;
  }
}
