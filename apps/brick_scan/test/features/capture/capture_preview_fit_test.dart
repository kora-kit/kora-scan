import 'dart:ui';

import 'package:brick_scan/features/capture/presentation/viewfinder/live_outline_overlay.dart';

import 'package:flutter_test/flutter_test.dart';

import '../documents/harness.dart';
import 'capture_harness.dart';

const double _cameraAspect = 9 / 16;

Future<CaptureWorld> _pump(WidgetTester tester, Size screen) async {
  tester.view.physicalSize = screen;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final world = CaptureWorld()..camera.previewAspectRatio = _cameraAspect;
  await pumpCapture(tester, world);
  return world;
}

void main() {
  for (final screen in const [Size(400, 800), Size(700, 800), Size(900, 700)]) {
    testWidgets('on a $screen screen the camera picture keeps its shape and '
        'covers the stage', (tester) async {
      await _pump(tester, screen);
      final picture = tester.getRect(find.byKey(FakeCamera.previewKey));
      final stage = tester.getRect(
        find.bySemanticsLabel(l10n.captureCameraView),
      );
      expect(stage.width / stage.height, isNot(closeTo(_cameraAspect, 0.02)));
      expect(picture.width / picture.height, closeTo(_cameraAspect, 0.001));
      expect(picture.width, greaterThanOrEqualTo(stage.width - 0.01));
      expect(picture.height, greaterThanOrEqualTo(stage.height - 0.01));
      expect((picture.center - stage.center).distance, lessThan(0.01));
      expect(tester.getRect(find.byType(LiveOutlineOverlay)), picture);
    });
  }

  testWidgets('a tap focuses where it lands on the picture, not on the '
      'stage', (tester) async {
    final world = await _pump(tester, const Size(400, 800));
    final picture = tester.getRect(find.byKey(FakeCamera.previewKey));
    final stage = tester.getRect(find.bySemanticsLabel(l10n.captureCameraView));
    final point = stage.topLeft + Offset(stage.width / 4, stage.height / 4);
    await tester.tapAt(point);
    await tester.pumpAndSettle();
    final (focused, held) = world.camera.focused.single;
    expect(held, isFalse);
    expect(
      focused.dx,
      closeTo((point.dx - picture.left) / picture.width, 0.001),
    );
    expect(
      focused.dy,
      closeTo((point.dy - picture.top) / picture.height, 0.001),
    );
    expect((focused - const Offset(0.25, 0.25)).distance, greaterThan(0.01));
  });

  testWidgets('a camera that does not know its shape fills the stage', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpCapture(tester, CaptureWorld());
    expect(
      tester.getRect(find.byKey(FakeCamera.previewKey)),
      tester.getRect(find.bySemanticsLabel(l10n.captureCameraView)),
    );
  });
}
