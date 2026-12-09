import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/data/memory_capture_repository.dart';
import 'package:brick_scan/features/capture/domain/page_camera.dart';
import 'package:brick_scan/features/capture/presentation/capture_screen.dart';
import 'package:brick_scan/features/capture/presentation/session_look.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/page_image_source.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/default_title.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../documents/harness.dart';
import 'capture_harness.dart';

void main() {
  testWidgets('the first scan explains the camera before opening it', (
    tester,
  ) async {
    final world = CaptureWorld()..intro.explained = false;
    await pumpCapture(tester, world);
    expect(find.text(l10n.captureIntroTitle), findsOneWidget);
    expect(world.camera.opened, 0);
    await tester.tap(find.text(l10n.captureIntroContinue));
    await tester.pumpAndSettle();
    expect(world.camera.opened, 1);
    expect(world.intro.explained, isTrue);
    expect(control(l10n.captureShutter), findsOneWidget);
  });

  testWidgets('with no camera, import is offered and nothing is explained', (
    tester,
  ) async {
    final world = CaptureWorld()..intro.explained = false;
    world.camera.hasCamera = false;
    await pumpCapture(tester, world);
    expect(find.text(l10n.captureUnavailableTitle), findsOneWidget);
    expect(find.text(l10n.captureIntroTitle), findsNothing);
    expect(find.text(l10n.captureImportInstead), findsOneWidget);
  });

  testWidgets('a denied camera still lets images be imported', (tester) async {
    final world = CaptureWorld();
    world.camera.opening = CameraOpening.denied;
    world.source.picks.add(const ImagesChosen(['/tmp/a.jpg']));
    await pumpCapture(tester, world);
    expect(find.text(l10n.captureDeniedTitle), findsOneWidget);
    await tester.tap(find.text(l10n.captureImportInstead));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.captureImportPhotos));
    await tester.pumpAndSettle();
    expect(find.byType(CaptureScreen), findsNothing);
    final listed = await world.documents.listDocuments(null);
    expect(listed, isA<Ok<List<ScanDocument>, DocumentFailure>>());
    expect(
      (listed as Ok<List<ScanDocument>, DocumentFailure>).value,
      hasLength(1),
    );
  });

  testWidgets(
    'n captures finish as one scan in order, titled by the first shot',
    (tester) async {
      final world = CaptureWorld();
      await pumpCapture(tester, world);
      await shoot(tester, 3);
      await tester.tap(control(l10n.captureDone(3)));
      await tester.pumpAndSettle();
      final scan = world.captures.finished.single;
      expect(scan.fileIds, ['capture-0', 'capture-1', 'capture-2']);
      expect(scan.title, l10n.defaultTitle(firstShot, 3));
      expect(find.text('document-1'), findsOneWidget);
    },
  );

  testWidgets('every picture file is forgotten once stored', (tester) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await shoot(tester, 2);
    expect(world.camera.forgotten, world.camera.paths);
  });

  testWidgets('retaking page k keeps the count and replaces only page k', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await shoot(tester, 3);
    await openTray(tester, l10n.captureTrayPages(3));
    await trayAction(tester, 2, l10n.captureRetake);
    await tester.tap(control(l10n.captureRetakeShutter(2)));
    await tester.pumpAndSettle();
    expect(world.captures.held, {'capture-0', 'capture-3', 'capture-2'});
    await tester.tap(control(l10n.captureDone(3)));
    await tester.pumpAndSettle();
    expect(world.captures.finished.single.fileIds, [
      'capture-0',
      'capture-3',
      'capture-2',
    ]);
  });

  testWidgets('a removed page can be undone until the tray closes', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await shoot(tester, 2);
    await openTray(tester, l10n.captureTrayPages(2));
    await trayAction(tester, 1, l10n.captureDeletePage);
    expect(world.captures.held, {'capture-1'});
    expect(world.captures.stored, {'capture-0', 'capture-1'});
    await tester.tap(find.text(l10n.captureUndoRemove));
    await tester.pumpAndSettle();
    expect(world.captures.held, {'capture-0', 'capture-1'});
    await trayAction(tester, 2, l10n.captureDeletePage);
    await closePages(tester);
    expect(world.captures.stored, {'capture-0'});
    expect(control(l10n.captureDone(1)), findsOneWidget);
  });

  testWidgets('an undone removal returns the page to its place in the scan', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await shoot(tester, 3);
    await openTray(tester, l10n.captureTrayPages(3));
    await trayAction(tester, 2, l10n.captureDeletePage);
    await tester.tap(find.text(l10n.captureUndoRemove));
    await tester.pumpAndSettle();
    await closePages(tester);
    await tester.tap(control(l10n.captureDone(3)));
    await tester.pumpAndSettle();
    expect(world.captures.finished.single.fileIds, [
      'capture-0',
      'capture-1',
      'capture-2',
    ]);
  });

  testWidgets('a removal becomes final with the next action', (tester) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await shoot(tester, 3);
    await openTray(tester, l10n.captureTrayPages(3));
    await trayAction(tester, 1, l10n.captureDeletePage);
    await trayAction(tester, 1, l10n.captureMoveLater);
    expect(world.captures.stored, {'capture-1', 'capture-2'});
    expect(find.text(l10n.captureUndoRemove), findsNothing);
  });

  testWidgets(
    'removing the only page closes the tray with undo still offered',
    (tester) async {
      final world = CaptureWorld();
      await pumpCapture(tester, world);
      await shoot(tester, 1);
      await openTray(tester, l10n.captureTrayPages(1));
      await trayAction(tester, 1, l10n.captureDeletePage);
      expect(find.text(l10n.captureTrayTitle), findsNothing);
      expect(world.captures.stored, {'capture-0'});
      await tester.tap(control(l10n.captureUndoRemove));
      await tester.pumpAndSettle();
      expect(world.captures.held, {'capture-0'});
      expect(control(l10n.captureDone(1)), findsOneWidget);
    },
  );

  testWidgets('a picture taken after removing the only page makes it final', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await shoot(tester, 1);
    await openTray(tester, l10n.captureTrayPages(1));
    await trayAction(tester, 1, l10n.captureDeletePage);
    await shoot(tester, 1);
    expect(world.captures.stored, {'capture-1'});
    expect(control(l10n.captureUndoRemove), findsNothing);
  });

  testWidgets('moving a page earlier changes the saved order', (tester) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await shoot(tester, 3);
    await openTray(tester, l10n.captureTrayPages(3));
    await trayAction(tester, 3, l10n.captureMoveEarlier);
    await closePages(tester);
    await tester.tap(control(l10n.captureDone(3)));
    await tester.pumpAndSettle();
    expect(world.captures.finished.single.fileIds, [
      'capture-0',
      'capture-2',
      'capture-1',
    ]);
  });

  testWidgets('leaving and discarding leaves nothing stored', (tester) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await shoot(tester, 2);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(l10n.captureLeaveTitle), findsOneWidget);
    await tester.tap(find.text(l10n.captureDiscardPages));
    await tester.pumpAndSettle();
    expect(world.captures.held, isEmpty);
    expect(world.captures.finished, isEmpty);
    expect(find.byType(CaptureScreen), findsNothing);
  });

  testWidgets('a failed shot is explained and the tray is kept', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await shoot(tester, 1);
    world.camera.failNext = true;
    await shoot(tester, 1);
    expect(
      find.bySemanticsLabel(l10n.captureFailureCameraStopped),
      findsOneWidget,
    );
    expect(control(l10n.captureDone(1)), findsOneWidget);
  });

  testWidgets('an unreadable picture is not added and its file is forgotten', (
    tester,
  ) async {
    final world = CaptureWorld()
      ..captures = MemoryCaptureRepository(
        unreadablePaths: {'/tmp/shot-0.jpg'},
      );
    await pumpCapture(tester, world);
    await shoot(tester, 1);
    expect(
      find.bySemanticsLabel(l10n.captureFailureUnreadable),
      findsOneWidget,
    );
    expect(world.captures.held, isEmpty);
    expect(world.camera.forgotten, ['/tmp/shot-0.jpg']);
  });

  testWidgets('the live screen fits in dark, right-to-left, doubled text', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world, stressed: true);
    await shoot(tester, 2);
    expect(control(l10n.captureDone(2)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'an unfinished scan resumes in its folder and finishes with its pages',
    (tester) async {
      final world = CaptureWorld()
        ..captures = MemoryCaptureRepository(clock: () => firstShot);
      for (final path in ['/a.jpg', '/b.jpg']) {
        await world.captures.store(path, folderId: 'receipts');
      }
      await pumpCapture(tester, world);
      expect(control(l10n.captureDone(2)), findsOneWidget);
      await shoot(tester, 1);
      await tester.tap(control(l10n.captureDone(3)));
      await tester.pumpAndSettle();
      final scan = world.captures.finished.single;
      expect(scan.folderId, 'receipts');
      expect(scan.fileIds, ['capture-0', 'capture-1', 'capture-2']);
      expect(world.captures.held, isEmpty);
    },
  );

  testWidgets('new pages get the remembered look', (tester) async {
    final world = CaptureWorld();
    world.settings.settings = world.settings.settings.copyWith(
      look: PageLook.greyscale,
    );
    await pumpCapture(tester, world);
    await shoot(tester, 1);
    await tester.tap(control(l10n.captureDone(1)));
    await tester.pumpAndSettle();
    expect(world.captures.looks, [PageLook.greyscale]);
  });

  testWidgets('a session started for a board gives its pages the whiteboard '
      'look and leaves the remembered look alone', (tester) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    ProviderScope.containerOf(tester.element(find.byType(CaptureScreen)))
            .read(sessionLookProvider.notifier)
            .look =
        PageLook.whiteboard;
    await shoot(tester, 1);
    await tester.tap(control(l10n.captureDone(1)));
    await tester.pumpAndSettle();
    expect(world.captures.looks, [PageLook.whiteboard]);
    expect(world.settings.settings.look, PageLook.cleanColour);
  });

  testWidgets('pages taken for a document are added to it, then it closes', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world, documentId: 'letter');
    expect(find.text(l10n.captureGuideIdCard), findsNothing);
    await shoot(tester, 2);
    await tester.tap(control(l10n.captureDone(2)));
    await tester.pumpAndSettle();
    expect(world.captures.added.single.documentId, 'letter');
    expect(world.captures.added.single.fileIds, ['capture-0', 'capture-1']);
    expect(world.captures.finished, isEmpty);
    expect(find.byType(CaptureScreen), findsNothing);
  });

  testWidgets('pictures imported during a scan join it in picked order', (
    tester,
  ) async {
    final world = CaptureWorld();
    world.source.picks.add(const ImagesChosen(['/tmp/a.jpg', '/tmp/b.jpg']));
    await pumpCapture(tester, world);
    await shoot(tester, 1);
    await tester.tap(find.bySemanticsLabel(l10n.captureImport));
    await tester.pumpAndSettle();
    expect(find.text(l10n.captureImportIntoScan), findsOneWidget);
    await tester.tap(find.text(l10n.captureImportPhotos));
    await tester.pumpAndSettle();
    await tester.tap(control(l10n.captureDone(3)));
    await tester.pumpAndSettle();
    expect(world.captures.finished.single.fileIds, [
      'capture-0',
      'capture-1',
      'capture-2',
    ]);
  });
}
