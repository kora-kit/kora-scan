import 'dart:async';
import 'dart:typed_data';

import 'package:brick_scan/features/capture/domain/preview_frame.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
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

Future<void> _frames(WidgetTester tester, CaptureWorld world, int n) async {
  for (var i = 0; i < n; i++) {
    world.camera.frameSink.add(_frame);
    await tester.pump();
    await tester.pump();
  }
}

void main() {
  testWidgets('the preview announces a page once it settles and when it '
      'goes', (tester) async {
    final semantics = tester.ensureSemantics();
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    expect(find.bySemanticsLabel(l10n.outlineNone), findsOneWidget);
    world.captures.outline = _page;
    await _frames(tester, world, 3);
    expect(find.bySemanticsLabel(l10n.outlineFound), findsOneWidget);
    await _frames(tester, world, 10);
    expect(find.bySemanticsLabel(l10n.outlineSteady), findsOneWidget);
    world.captures.outline = null;
    await _frames(tester, world, 4);
    expect(find.bySemanticsLabel(l10n.outlineNone), findsOneWidget);
    final node = tester.getSemantics(find.bySemanticsLabel(l10n.outlineNone));
    expect(node.flagsCollection.isLiveRegion, isTrue);
    semantics.dispose();
  });

  testWidgets('the status chip shows the edges as locked only once steady', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    final locked = find.text(l10n.captureStatusLocked.toUpperCase());
    expect(
      find.text(l10n.captureStatusSearching.toUpperCase()),
      findsOneWidget,
    );
    world.captures.outline = _page;
    await _frames(tester, world, 3);
    expect(locked, findsNothing);
    await _frames(tester, world, 10);
    expect(locked, findsOneWidget);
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
