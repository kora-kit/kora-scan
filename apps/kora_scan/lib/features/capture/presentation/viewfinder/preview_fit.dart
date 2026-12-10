import 'dart:ui';

Rect coverRect(Size stage, double? aspectRatio) {
  if (aspectRatio == null ||
      !aspectRatio.isFinite ||
      aspectRatio <= 0 ||
      stage.isEmpty) {
    return Offset.zero & stage;
  }
  final wide = stage.width / stage.height > aspectRatio;
  final size = wide
      ? Size(stage.width, stage.width / aspectRatio)
      : Size(stage.height * aspectRatio, stage.height);
  return Rect.fromCenter(
    center: stage.center(Offset.zero),
    width: size.width,
    height: size.height,
  );
}

Offset fractionIn(Rect picture, Offset point) => Offset(
  ((point.dx - picture.left) / picture.width).clamp(0, 1),
  ((point.dy - picture.top) / picture.height).clamp(0, 1),
);
