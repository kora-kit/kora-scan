import 'package:brick_scan/features/capture/domain/page_camera.dart';
import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'capture_harness.dart';

void main() {
  test('hiding the app releases the camera and showing it reopens', () async {
    final world = CaptureWorld();
    final container = ProviderContainer(overrides: world.overrides);
    addTearDown(container.dispose);
    final provider = captureControllerProvider((
      folderId: null,
      documentId: null,
    ));
    final subscription = container.listen(provider, (_, _) {});
    addTearDown(subscription.close);
    final controller = container.read(provider.notifier);
    await controller.start();
    await controller.pause();
    expect(world.camera.closed, 1);
    expect(container.read(provider).phase, CapturePhase.paused);
    await controller.resume();
    expect(world.camera.opened, 2);
    expect(container.read(provider).phase, CapturePhase.live);
  });

  test(
    'a camera denied on reopen is reported, never retried silently',
    () async {
      final world = CaptureWorld();
      final container = ProviderContainer(overrides: world.overrides);
      addTearDown(container.dispose);
      final provider = captureControllerProvider((
        folderId: null,
        documentId: null,
      ));
      final subscription = container.listen(provider, (_, _) {});
      addTearDown(subscription.close);
      final controller = container.read(provider.notifier);
      await controller.start();
      await controller.pause();
      world.camera.opening = CameraOpening.denied;
      await controller.resume();
      expect(container.read(provider).phase, CapturePhase.denied);
      expect(world.camera.opened, 2);
    },
  );
}
