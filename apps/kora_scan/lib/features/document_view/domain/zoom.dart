import 'dart:math' as math;

const maxPixelZoom = 4.0;

double maxZoom({
  required int imageWidth,
  required int imageHeight,
  required double boxWidth,
  required double boxHeight,
  required double devicePixelRatio,
}) {
  if (imageWidth <= 0 || imageHeight <= 0 || boxWidth <= 0) return 1;
  final fit = math.min(boxWidth / imageWidth, boxHeight / imageHeight);
  final shown = fit * devicePixelRatio;
  return math.max(1, maxPixelZoom / shown);
}

double readingZoom(double max) => math.max(1, math.sqrt(max));
