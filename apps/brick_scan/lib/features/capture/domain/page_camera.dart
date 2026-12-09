import 'package:brick_scan/features/capture/domain/preview_frame.dart';
import 'package:material_ui/material_ui.dart';

enum CameraOpening { ready, denied, unavailable }

enum TorchAnswer { done, missing, refused }

sealed class CameraShot {
  const new();
}

final class ShotTaken extends CameraShot {
  const new(this.path);

  final String path;
}

final class ShotFailed extends CameraShot {
  const new();
}

final class ZoomRange {
  const new({required this.min, required this.max});

  static const fixed = ZoomRange(min: 1, max: 1);

  final double min;
  final double max;

  bool get zooms => max > min;

  double clamp(double level) => level.clamp(min, max);

  double get home => clamp(1);

  List<double> get stops => [
    if (min < 0.95) min,
    home,
    for (final stop in const [2.0, 5.0])
      if (stop <= max && stop > home) stop,
  ];

  double nearestStop(double level) =>
      stops.reduce((a, b) => (a - level).abs() <= (b - level).abs() ? a : b);
}

abstract interface class PageCamera {
  Future<bool> available();

  Future<CameraOpening> open();

  Widget preview({Widget? overlay});

  double? get previewAspectRatio;

  Stream<PreviewFrame> frames();

  Future<CameraShot> takePicture();

  Future<void> forget(String path);

  Future<TorchAnswer> setTorch({required bool on});

  Future<void> focusAt(Offset fraction, {required bool hold});

  Future<void> focusFreely();

  Future<ZoomRange> zoomRange();

  Future<void> setZoom(double level);

  Future<void> close();
}

abstract interface class CameraIntroStore {
  Future<bool> wasExplained();

  Future<void> markExplained();
}
