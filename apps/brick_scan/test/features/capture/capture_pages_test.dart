import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/presentation/capture_corner_screen.dart';
import 'package:brick_scan/features/capture/presentation/capture_page_picture.dart';
import 'package:brick_scan/features/capture/presentation/capture_pages_screen.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../documents/harness.dart';
import 'capture_harness.dart';

const _found = PageCorners(
  topLeft: Offset(120, 160),
  topRight: Offset(480, 160),
  bottomRight: Offset(480, 640),
  bottomLeft: Offset(120, 640),
);

Finder _handle(String label) => find.bySemanticsLabel(label);

bool _enabled(WidgetTester tester, String label) => tester
    .getSemantics(control(label))
    .flagsCollection
    .isEnabled
    .toBoolOrNull()!;

Future<CaptureWorld> _shot(WidgetTester tester, int pages) async {
  final world = CaptureWorld()..captures.found = _found;
  await pumpCapture(tester, world);
  await shoot(tester, pages);
  return world;
}

Future<void> _adjust(WidgetTester tester) async {
  await tester.tap(control(l10n.pageAdjustCorners));
  await tester.pumpAndSettle();
}

Future<PageCorners?> _kept(CaptureWorld world, int index) async =>
    switch (await world.captures.pending()) {
      Ok(:final value) => value[index].detected,
      Err(:final failure) => throw StateError('$failure'),
    };

void main() {
  testWidgets('tapping the thumbnail after one capture shows the page large '
      'with its actions', (tester) async {
    await _shot(tester, 1);
    await openPages(tester, l10n.captureTrayPages(1));
    expect(find.byType(CapturePagesScreen), findsOneWidget);
    expect(find.text(l10n.reviewPageOf(1, 1)), findsOneWidget);
    final picture = tester.getSize(find.byType(CapturePagePicture));
    final screen = tester.getSize(find.byType(CapturePagesScreen));
    expect(picture.width, greaterThan(screen.width * 0.9));
    expect(picture.height, greaterThan(screen.height / 2));
    for (final action in [
      l10n.pageAdjustCorners,
      l10n.captureRetake,
      l10n.captureDeletePage,
    ]) {
      expect(control(action), findsOneWidget);
      expect(_enabled(tester, action), isTrue);
    }
  });

  testWidgets('swiping moves between the captured pages', (tester) async {
    await _shot(tester, 3);
    await openPages(tester, l10n.captureTrayPages(3));
    expect(find.text(l10n.reviewPageOf(3, 3)), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(400, 0), 2000);
    await tester.pumpAndSettle();
    expect(find.text(l10n.reviewPageOf(2, 3)), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 2000);
    await tester.pumpAndSettle();
    expect(find.text(l10n.reviewPageOf(3, 3)), findsOneWidget);
  });

  testWidgets('a page tapped in the list of all pages is shown large', (
    tester,
  ) async {
    await _shot(tester, 3);
    await openTray(tester, l10n.captureTrayPages(3));
    expect(find.text(l10n.captureTrayTitle), findsOneWidget);
    await showPage(tester, 1);
    expect(find.text(l10n.captureTrayTitle), findsNothing);
    expect(find.text(l10n.reviewPageOf(1, 3)), findsOneWidget);
  });

  testWidgets('deleting the shown page can be undone from the preview', (
    tester,
  ) async {
    final world = await _shot(tester, 2);
    await openPages(tester, l10n.captureTrayPages(2));
    await tester.tap(control(l10n.captureDeletePage));
    await tester.pumpAndSettle();
    expect(world.captures.held, {'capture-0'});
    expect(find.text(l10n.reviewPageOf(1, 1)), findsOneWidget);
    await tester.tap(find.text(l10n.captureUndoRemove));
    await tester.pumpAndSettle();
    expect(world.captures.held, {'capture-0', 'capture-1'});
    expect(find.text(l10n.reviewPageOf(2, 2)), findsOneWidget);
  });

  testWidgets('retake from the preview returns to the camera for that page', (
    tester,
  ) async {
    await _shot(tester, 2);
    await openPages(tester, l10n.captureTrayPages(2));
    await showPage(tester, 1);
    await tester.tap(control(l10n.captureRetake));
    await tester.pumpAndSettle();
    expect(find.byType(CapturePagesScreen), findsNothing);
    expect(control(l10n.captureRetakeShutter(1)), findsOneWidget);
  });

  testWidgets('adjust corners starts at the detected corners and saving a '
      'dragged corner changes only that capture', (tester) async {
    final world = await _shot(tester, 2);
    await openPages(tester, l10n.captureTrayPages(2));
    await _adjust(tester);
    expect(find.byType(CaptureCornerScreen), findsOneWidget);
    expect(
      tester.getSemantics(_handle(l10n.cornerTopLeft)).value,
      l10n.cornerPosition(20, 20),
    );
    expect(
      tester.getSemantics(_handle(l10n.cornerBottomRight)).value,
      l10n.cornerPosition(80, 80),
    );
    await tester.drag(_handle(l10n.cornerTopLeft), const Offset(-900, -900));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.captureCornersSave));
    await tester.pumpAndSettle();
    expect(find.byType(CaptureCornerScreen), findsNothing);
    expect(find.byType(CapturePagesScreen), findsOneWidget);
    expect(await _kept(world, 1), _found.copyWith(topLeft: Offset.zero));
    expect(await _kept(world, 0), _found);
    await closePages(tester);
    await tester.tap(control(l10n.captureDone(2)));
    await tester.pumpAndSettle();
    expect(world.captures.finishedCorners.single, [
      _found,
      _found.copyWith(topLeft: Offset.zero),
    ]);
  });

  testWidgets('whole photo and find edges again move the corners before '
      'saving', (tester) async {
    final world = await _shot(tester, 1);
    await openPages(tester, l10n.captureTrayPages(1));
    await _adjust(tester);
    expect(_enabled(tester, l10n.captureCornersWhole), isTrue);
    await tester.tap(control(l10n.captureCornersWhole));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(_handle(l10n.cornerTopLeft)).value,
      l10n.cornerPosition(0, 0),
    );
    expect(_enabled(tester, l10n.captureCornersWhole), isFalse);
    expect(await _kept(world, 0), _found);
    await tester.tap(control(l10n.captureCornersFindAgain));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(_handle(l10n.cornerTopLeft)).value,
      l10n.cornerPosition(20, 20),
    );
    await tester.tap(control(l10n.captureCornersWhole));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.captureCornersSave));
    await tester.pumpAndSettle();
    expect(await _kept(world, 0), PageCorners.wholeImage(600, 800));
  });

  testWidgets('a photo with no edges starts at the whole photo and says so '
      'when asked to find them', (tester) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await shoot(tester, 1);
    await openPages(tester, l10n.captureTrayPages(1));
    await _adjust(tester);
    expect(
      tester.getSemantics(_handle(l10n.cornerTopLeft)).value,
      l10n.cornerPosition(0, 0),
    );
    await tester.tap(control(l10n.captureCornersFindAgain));
    await tester.pumpAndSettle();
    expect(find.text(l10n.captureCornersNoEdges), findsOneWidget);
  });

  testWidgets('leaving the corner editor with changes asks first and '
      'discarding keeps the old corners', (tester) async {
    final world = await _shot(tester, 1);
    await openPages(tester, l10n.captureTrayPages(1));
    await _adjust(tester);
    await tester.tap(control(l10n.captureCornersWhole));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(CaptureCornerScreen), findsOneWidget);
    await tester.tap(find.text(l10n.editingDiscard));
    await tester.pumpAndSettle();
    expect(find.byType(CaptureCornerScreen), findsNothing);
    expect(await _kept(world, 0), _found);
  });

  testWidgets('a picture already saved as its own document cannot have its '
      'corners adjusted here', (tester) async {
    final world = CaptureWorld();
    world.settings.settings = world.settings.settings.copyWith(
      session: SessionMode.perCapture,
    );
    await pumpCapture(tester, world);
    await shoot(tester, 1);
    await openPages(tester, l10n.captureTrayDocuments(1));
    expect(_enabled(tester, l10n.pageAdjustCorners), isFalse);
    expect(_enabled(tester, l10n.captureDeletePage), isTrue);
  });

  testWidgets('the preview and the corner editor fit in dark, right-to-left, '
      'doubled text', (tester) async {
    final world = CaptureWorld()..captures.found = _found;
    await pumpCapture(tester, world, stressed: true);
    await shoot(tester, 2);
    await openPages(tester, l10n.captureTrayPages(2));
    expect(tester.takeException(), isNull);
    await _adjust(tester);
    expect(find.byType(BrickRoundButton), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
