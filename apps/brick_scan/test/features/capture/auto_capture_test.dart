import 'dart:typed_data';

import 'package:brick_scan/features/capture/data/preferences_capture_mode_store.dart';
import 'package:brick_scan/features/capture/domain/preview_frame.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../documents/harness.dart';
import 'capture_harness.dart';

final _frame = PreviewFrame(
  luma: Uint8List(16),
  width: 4,
  height: 4,
  rowStride: 4,
);

const _page = PageCorners(
  topLeft: Offset(0.2, 0.2),
  topRight: Offset(0.8, 0.2),
  bottomRight: Offset(0.8, 0.8),
  bottomLeft: Offset(0.2, 0.8),
);

const _nudged = PageCorners(
  topLeft: Offset(0.23, 0.2),
  topRight: Offset(0.83, 0.2),
  bottomRight: Offset(0.83, 0.8),
  bottomLeft: Offset(0.23, 0.8),
);

Future<void> _show(
  WidgetTester tester,
  CaptureWorld world,
  PageCorners? outline,
  int frames,
) async {
  world.captures.outline = outline;
  for (var i = 0; i < frames; i++) {
    world.camera.frameSink.add(_frame);
    await tester.pump();
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('with automatic capture off a steady page is not taken', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    expect(find.text(l10n.captureAutoSnapOff.toUpperCase()), findsOneWidget);
    await _show(tester, world, _page, 12);
    expect(world.camera.paths, isEmpty);
  });

  testWidgets('a steady page is taken once until it is lost and found again', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await tester.tap(find.bySemanticsLabel(l10n.autoCapture));
    await tester.pumpAndSettle();
    expect(world.auto.on, isTrue);
    expect(find.text(l10n.captureAutoSnapOn.toUpperCase()), findsOneWidget);
    await _show(tester, world, _page, 12);
    expect(world.camera.paths, hasLength(1));
    await _show(tester, world, _nudged, 12);
    expect(world.camera.paths, hasLength(1));
    await _show(tester, world, null, 4);
    await _show(tester, world, _page, 12);
    expect(world.camera.paths, hasLength(2));
  });

  testWidgets('the choice is remembered and turning it off stops it at once', (
    tester,
  ) async {
    final world = CaptureWorld()..auto.on = true;
    await pumpCapture(tester, world);
    expect(find.text(l10n.captureAutoSnapOn.toUpperCase()), findsOneWidget);
    await _show(tester, world, _page, 6);
    await tester.tap(find.bySemanticsLabel(l10n.autoCapture));
    await tester.pumpAndSettle();
    expect(world.auto.on, isFalse);
    await _show(tester, world, _page, 12);
    expect(world.camera.paths, isEmpty);
  });

  testWidgets('a hand capture still works while it is on', (tester) async {
    final world = CaptureWorld()..auto.on = true;
    await pumpCapture(tester, world);
    await tester.tap(control(l10n.captureShutter));
    await tester.pumpAndSettle();
    expect(world.camera.paths, hasLength(1));
  });

  test('automatic capture starts on until the person turns it off', () async {
    SharedPreferences.setMockInitialValues({});
    const store = PreferencesAutoCaptureStore();
    expect(await store.read(), isTrue);
    await store.write(on: false);
    expect(await store.read(), isFalse);
  });
}
