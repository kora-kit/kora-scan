import 'dart:ui';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'page_corners.freezed.dart';

enum CornerProblem { outsideImage, notConvex, tooSmall }

enum Corner { topLeft, topRight, bottomRight, bottomLeft }

@freezed
abstract class PageCorners with _$PageCorners {
  const factory({
    required Offset topLeft,
    required Offset topRight,
    required Offset bottomRight,
    required Offset bottomLeft,
  }) = _PageCorners;

  const new _();

  factory wholeImage(int width, int height) => PageCorners(
    topLeft: Offset.zero,
    topRight: Offset(width - 1.0, 0),
    bottomRight: Offset(width - 1.0, height - 1.0),
    bottomLeft: Offset(0, height - 1.0),
  );

  Offset operator [](Corner corner) => switch (corner) {
    Corner.topLeft => topLeft,
    Corner.topRight => topRight,
    Corner.bottomRight => bottomRight,
    Corner.bottomLeft => bottomLeft,
  };

  PageCorners moved(Corner corner, Offset to) => switch (corner) {
    Corner.topLeft => copyWith(topLeft: to),
    Corner.topRight => copyWith(topRight: to),
    Corner.bottomRight => copyWith(bottomRight: to),
    Corner.bottomLeft => copyWith(bottomLeft: to),
  };
}
