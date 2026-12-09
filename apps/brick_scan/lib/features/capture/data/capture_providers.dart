import 'package:brick_scan/app/engine_providers.dart';
import 'package:brick_scan/features/capture/data/bridge_capture_repository.dart';
import 'package:brick_scan/features/capture/data/plugin_page_camera.dart';
import 'package:brick_scan/features/capture/data/preferences_capture_settings_store.dart';
import 'package:brick_scan/features/capture/domain/capture_repository.dart';
import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/domain/page_camera.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'capture_providers.g.dart';

@Riverpod(keepAlive: true)
CaptureRepository captureRepository(Ref ref) => BridgeCaptureRepository(
  () => ref.read(scanEngineProvider.future),
  pictures: ref.read(pictureConverterProvider),
);

@riverpod
PageCamera pageCamera(Ref ref) {
  final camera = PluginPageCamera();
  ref.onDispose(camera.close);
  return camera;
}

@Riverpod(keepAlive: true)
CaptureSettingsStore captureSettingsStore(Ref ref) =>
    const PreferencesCaptureSettingsStore();

@Riverpod(keepAlive: true)
CameraIntroStore cameraIntroStore(Ref ref) =>
    const PreferencesCameraIntroStore();

@Riverpod(keepAlive: true)
DateTime Function() captureClock(Ref ref) => DateTime.now;
