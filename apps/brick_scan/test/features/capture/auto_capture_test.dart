import 'package:brick_scan/features/capture/data/preferences_capture_settings_store.dart';
import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/domain/preview_frame.dart';
import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../documents/harness.dart';
import 'capture_harness.dart';

PageCorners _at(double shift) => PageCorners(
  topLeft: Offset(0.2 + shift, 0.2),
  topRight: Offset(0.7 + shift, 0.2),
  bottomRight: Offset(0.7 + shift, 0.8),
  bottomLeft: Offset(0.2 + shift, 0.8),
);

final PageCorners _page = _at(0);

const _ms = Duration(milliseconds: 1);

Future<void> _show(
  WidgetTester tester,
  CaptureWorld world,
  PageCorners? outline,
  int milliseconds, {
  PreviewFrame? frame,
}) async {
  await watch(tester, world, outline, _ms * milliseconds, frame: frame);
  await tester.pumpAndSettle();
}

CaptureWorld _autoWorld() {
  final world = CaptureWorld();
  world.settings.settings = world.settings.settings.copyWith(autoCapture: true);
  return world;
}

void main() {
  testWidgets('with automatic capture off a steady page is not taken', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await _show(tester, world, _page, 2000);
    expect(world.camera.paths, isEmpty);
  });

  testWidgets('a page is not taken before it has been steady long enough', (
    tester,
  ) async {
    final world = _autoWorld();
    await pumpCapture(tester, world);
    await _show(tester, world, _page, 700);
    expect(world.camera.paths, isEmpty);
    await _show(tester, world, _page, 300);
    expect(world.camera.paths, hasLength(1));
  });

  testWidgets('a page left under the camera is taken exactly once', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await tester.tap(find.bySemanticsLabel(l10n.captureAutoSwitch));
    await tester.pumpAndSettle();
    expect(world.settings.settings.autoCapture, isTrue);
    await _show(tester, world, _page, 1200);
    expect(world.camera.paths, hasLength(1));
    await _show(tester, world, _at(0.02), 10000);
    expect(world.camera.paths, hasLength(1));
    expect(world.captures.held, hasLength(1));
  });

  testWidgets('a hand that shakes a little still gets the page taken', (
    tester,
  ) async {
    final world = _autoWorld();
    await pumpCapture(tester, world);
    for (var i = 0; i < 12; i++) {
      await watch(
        tester,
        world,
        _at(const [0.0, 0.012, -0.01][i % 3]),
        _ms * 100,
      );
    }
    await tester.pumpAndSettle();
    expect(world.camera.paths, hasLength(1));
  });

  testWidgets('a brief loss of the outline does not take the page again', (
    tester,
  ) async {
    final world = _autoWorld();
    await pumpCapture(tester, world);
    await _show(tester, world, _page, 1200);
    await _show(tester, world, null, 300);
    await _show(tester, world, _page, 2000);
    await _show(tester, world, null, 800);
    await _show(tester, world, _page, 2000);
    expect(world.camera.paths, hasLength(1));
  });

  testWidgets('after the page is taken away the next one is taken', (
    tester,
  ) async {
    final world = _autoWorld();
    await pumpCapture(tester, world);
    await _show(tester, world, _page, 1200);
    await _show(tester, world, null, 1200, frame: emptyTableFrame);
    await _show(tester, world, _page, 1200);
    expect(world.camera.paths, hasLength(2));
  });

  testWidgets('a clearly different outline is taken without any gap', (
    tester,
  ) async {
    final world = _autoWorld();
    await pumpCapture(tester, world);
    await _show(tester, world, _page, 1200);
    await _show(tester, world, _at(0.2), 1200);
    expect(world.camera.paths, hasLength(2));
    await _show(tester, world, _at(0.2), 3000);
    expect(world.camera.paths, hasLength(2));
  });

  testWidgets('a page taken by hand is not taken again automatically', (
    tester,
  ) async {
    final world = _autoWorld();
    await pumpCapture(tester, world);
    await _show(tester, world, _page, 500);
    await tester.tap(control(l10n.captureShutter));
    await tester.pumpAndSettle();
    await _show(tester, world, _page, 3000);
    expect(world.camera.paths, hasLength(1));
  });

  testWidgets('the back of a card waits for the card to be lifted or changed', (
    tester,
  ) async {
    final world = _autoWorld();
    world.settings.settings = world.settings.settings.copyWith(
      guide: CaptureGuide.idCard,
    );
    await pumpCapture(tester, world);
    await _show(tester, world, _page, 1200);
    expect(world.camera.paths, hasLength(1));
    await _show(tester, world, _page, 3000);
    expect(world.camera.paths, hasLength(1));
    await _show(tester, world, null, 1200, frame: emptyTableFrame);
    await _show(tester, world, _page, 1200);
    expect(world.camera.paths, hasLength(2));
    expect(world.captures.cards, hasLength(1));
  });

  testWidgets('nothing is taken while a sheet covers the viewfinder, and it '
      'goes on when the sheet closes', (tester) async {
    final world = _autoWorld();
    await pumpCapture(tester, world);
    await tester.tap(control(l10n.captureSettingsOpen));
    await tester.pumpAndSettle();
    await _show(tester, world, _page, 3000);
    expect(world.camera.paths, isEmpty);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(world.camera.paths, hasLength(1));
  });

  testWidgets('after many pictures in a row with no touch it stops and '
      'offers to keep going', (tester) async {
    final world = _autoWorld();
    await pumpCapture(tester, world);
    const limit = CaptureController.autoRunLimit;
    for (var i = 0; i < limit + 3; i++) {
      await _show(tester, world, _at(i.isEven ? 0 : 0.2), 1200);
    }
    expect(world.camera.paths, hasLength(limit));
    expect(
      find.bySemanticsLabel(l10n.captureAutoPaused(limit)),
      findsOneWidget,
    );
    await tester.tap(control(l10n.captureKeepGoing));
    await tester.pumpAndSettle();
    await _show(tester, world, _at(0.1), 1200);
    expect(world.camera.paths, hasLength(limit + 1));
    expect(find.bySemanticsLabel(l10n.captureAutoPaused(limit)), findsNothing);
  });

  testWidgets('the choice is remembered and turning it off stops it at once', (
    tester,
  ) async {
    final world = _autoWorld();
    await pumpCapture(tester, world);
    await _show(tester, world, _page, 500);
    await tester.tap(find.bySemanticsLabel(l10n.captureAutoSwitch));
    await tester.pumpAndSettle();
    expect(world.settings.settings.autoCapture, isFalse);
    await _show(tester, world, _page, 2000);
    expect(world.camera.paths, isEmpty);
  });

  testWidgets('a hand capture still works while it is on', (tester) async {
    final world = _autoWorld();
    await pumpCapture(tester, world);
    await tester.tap(control(l10n.captureShutter));
    await tester.pumpAndSettle();
    expect(world.camera.paths, hasLength(1));
  });

  testWidgets('a dark scene turns the automatic light on and says so', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    world.captures.dark = true;
    await _show(tester, world, null, 1200);
    expect(world.camera.torch.last, isTrue);
    expect(find.bySemanticsLabel(l10n.captureNoteAutoLight), findsOneWidget);
  });

  testWidgets('the light button cycles and remembers auto, on and off', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await tester.tap(find.bySemanticsLabel(l10n.captureLightLabel));
    await tester.pumpAndSettle();
    expect(world.settings.settings.light, LightMode.on);
    expect(world.camera.torch.last, isTrue);
    await tester.tap(find.bySemanticsLabel(l10n.captureLightLabel));
    await tester.pumpAndSettle();
    expect(world.settings.settings.light, LightMode.off);
    expect(world.camera.torch.last, isFalse);
  });

  test('automatic capture starts on until the person turns it off', () async {
    SharedPreferences.setMockInitialValues({});
    const store = PreferencesCaptureSettingsStore();
    final first = await store.read();
    expect(first.autoCapture, isTrue);
    expect(first.light, LightMode.auto);
    await store.write(first.copyWith(autoCapture: false));
    expect((await store.read()).autoCapture, isFalse);
  });
}
