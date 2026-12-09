import 'dart:async';
import 'dart:typed_data';

import 'package:brick_scan/features/capture/domain/preview_frame.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/steady_shutter.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';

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

const _ms = Duration(milliseconds: 1);

extension on PageCorners {
  PageCorners shifted(double by) => PageCorners(
    topLeft: topLeft.translate(by, 0),
    topRight: topRight.translate(by, 0),
    bottomRight: bottomRight.translate(by, 0),
    bottomLeft: bottomLeft.translate(by, 0),
  );
}

void main() {
  testWidgets('the preview announces a page once it settles and when it '
      'goes', (tester) async {
    final semantics = tester.ensureSemantics();
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    expect(find.bySemanticsLabel(l10n.outlineNone), findsOneWidget);
    await watch(tester, world, _page, _ms * 300);
    expect(find.bySemanticsLabel(l10n.outlineFound), findsOneWidget);
    await watch(tester, world, _page, _ms * 1000);
    expect(find.bySemanticsLabel(l10n.outlineSteady), findsOneWidget);
    await watch(tester, world, null, _ms * 400);
    expect(find.bySemanticsLabel(l10n.outlineSteady), findsOneWidget);
    await watch(tester, world, null, _ms * 200);
    expect(find.bySemanticsLabel(l10n.outlineNone), findsOneWidget);
    final node = tester.getSemantics(find.bySemanticsLabel(l10n.outlineNone));
    expect(node.flagsCollection.isLiveRegion, isTrue);
    semantics.dispose();
  });

  testWidgets('a found page asks to hold still before it is taken', (
    tester,
  ) async {
    final world = CaptureWorld();
    world.settings.settings = world.settings.settings.copyWith(
      autoCapture: true,
    );
    await pumpCapture(tester, world);
    final holdStill = find.bySemanticsLabel(l10n.captureHoldStill);
    expect(holdStill, findsNothing);
    await watch(tester, world, _page, _ms * 500);
    await tester.pumpAndSettle();
    expect(holdStill, findsOneWidget);
    expect(world.camera.paths, isEmpty);
  });

  testWidgets('the pill in the outline says still looking, hold still, then '
      'next page', (tester) async {
    final semantics = tester.ensureSemantics();
    final world = CaptureWorld();
    world.settings.settings = world.settings.settings.copyWith(
      autoCapture: true,
    );
    await pumpCapture(tester, world);
    for (final shift in [0.0, 0.05, 0.0, 0.05, 0.0]) {
      await watch(tester, world, _page.shifted(shift), _ms * 100);
    }
    await tester.pumpAndSettle();
    final looking = find.bySemanticsLabel(l10n.captureStillLooking);
    expect(looking, findsOneWidget);
    expect(tester.getSemantics(looking).flagsCollection.isLiveRegion, isTrue);
    final stage = tester.getRect(find.byKey(FakeCamera.previewKey));
    expect(
      (tester.getCenter(looking) - stage.center).distance,
      lessThan(stage.width * 0.05),
    );
    await watch(tester, world, _page, _ms * 300);
    await tester.pumpAndSettle();
    expect(looking, findsNothing);
    expect(find.bySemanticsLabel(l10n.captureHoldStill), findsOneWidget);
    await watch(tester, world, _page, _ms * 700);
    await tester.pumpAndSettle();
    expect(world.camera.paths, hasLength(1));
    expect(find.bySemanticsLabel(l10n.captureHoldStill), findsNothing);
    expect(find.bySemanticsLabel(l10n.captureNextPage), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('with automatic capture off the outline carries no pill', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await watch(tester, world, _page, _ms * 600);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(l10n.outlineFound), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.captureStillLooking), findsNothing);
    expect(find.bySemanticsLabel(l10n.captureHoldStill), findsNothing);
  });

  testWidgets('the shutter ring rests neutral when automatic capture is on '
      'and accent when it is off, and fills while the page is steady', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    BrickShutter shutter() => tester.widget(find.byType(BrickShutter));
    SteadyShutter ring() => tester.widget(find.byType(SteadyShutter));
    expect(shutter().armed, isTrue);
    expect(ring().steadiness, isNull);
    await tester.tap(find.bySemanticsLabel(l10n.captureAutoSwitch));
    await tester.pumpAndSettle();
    expect(shutter().armed, isFalse);
    expect(ring().steadiness, 0);
    await watch(tester, world, _page, _ms * 400);
    final early = ring().steadiness!;
    await watch(tester, world, _page, _ms * 300);
    final later = ring().steadiness!;
    expect(early, greaterThan(0));
    expect(later, greaterThan(early));
    await watch(tester, world, _page.shifted(0.05), _ms * 100);
    expect(ring().steadiness, lessThan(early));
    await watch(tester, world, _page.shifted(0.05), _ms * 1000);
    await tester.pumpAndSettle();
    expect(world.camera.paths, hasLength(1));
    expect(ring().steadiness, 0);
  });

  testWidgets('a scene with no page edges says what to do', (tester) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await watch(tester, world, null, _ms * 5000);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(l10n.captureHintTakeByHand), findsOneWidget);
  });

  testWidgets('frames that arrive while one is being read are skipped', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    final reading = Completer<void>();
    world.captures.reading = reading.future;
    for (var i = 0; i < 5; i++) {
      world.camera.frameSink.add(_frame);
      await tester.pump();
    }
    expect(world.captures.framesRead, 1);
    reading.complete();
    await tester.pump();
    world.camera.frameSink.add(_frame);
    await tester.pump();
    expect(world.captures.framesRead, 2);
  });
}
