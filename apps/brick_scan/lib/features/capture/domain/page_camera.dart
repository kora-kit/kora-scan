import 'package:brick_scan/features/capture/domain/preview_frame.dart';
import 'package:material_ui/material_ui.dart';

enum CameraOpening { ready, denied, unavailable }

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

abstract interface class PageCamera {
  Future<bool> available();

  Future<CameraOpening> open();

  Widget preview({Widget? overlay});

  Stream<PreviewFrame> frames();

  Future<CameraShot> takePicture();

  Future<void> forget(String path);

  Future<void> close();
}

abstract interface class CameraIntroStore {
  Future<bool> wasExplained();

  Future<void> markExplained();
}
