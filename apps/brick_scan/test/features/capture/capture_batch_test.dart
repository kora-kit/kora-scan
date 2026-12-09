import 'package:brick_scan/features/capture/domain/capture_mode.dart';
import 'package:brick_scan/features/capture/presentation/capture_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../documents/harness.dart';
import 'capture_harness.dart';

Future<void> _shoot(WidgetTester tester, int times) async {
  for (var i = 0; i < times; i++) {
    await tester.tap(find.text(l10n.captureShutter));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('each picture becomes its own titled document at once', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await tester.tap(find.text(l10n.captureModeDocumentPerCapture));
    await tester.pumpAndSettle();
    expect(world.modes.mode, CaptureMode.documentPerCapture);
    await _shoot(tester, 2);
    expect(world.captures.finished.map((d) => d.fileIds.length), [1, 1]);
    expect(world.captures.finished.map((d) => d.title).toSet(), {
      l10n.documentDefaultTitle(firstShot.toLocal(), firstShot.toLocal(), 1),
    });
    expect(world.captures.held, isEmpty);
    expect(find.text(l10n.captureMadeDone(2)), findsOneWidget);
    await tester.tap(find.text(l10n.captureMadeDone(2)));
    await tester.pumpAndSettle();
    expect(find.byType(CaptureScreen), findsNothing);
  });

  testWidgets('the mode is remembered and locked once pictures are taken', (
    tester,
  ) async {
    final world = CaptureWorld()..modes.mode = CaptureMode.documentPerCapture;
    await pumpCapture(tester, world);
    await _shoot(tester, 1);
    await tester.tap(find.text(l10n.captureModeOneDocument));
    await tester.pumpAndSettle();
    expect(world.modes.mode, CaptureMode.documentPerCapture);
    expect(world.captures.finished, hasLength(1));
  });

  testWidgets('removing a made document moves it to Recently deleted', (
    tester,
  ) async {
    final world = CaptureWorld()..modes.mode = CaptureMode.documentPerCapture;
    await pumpCapture(tester, world);
    await _shoot(tester, 2);
    await tester.tap(find.bySemanticsLabel(l10n.captureMadeDocument(1)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.captureMoveToRecentlyDeleted));
    await tester.pumpAndSettle();
    expect(world.captures.movedToRecentlyDeleted, {'document-1'});
    expect(find.text(l10n.captureMadeDone(1)), findsOneWidget);
  });

  testWidgets('retaking replaces the document in place', (tester) async {
    final world = CaptureWorld()..modes.mode = CaptureMode.documentPerCapture;
    await pumpCapture(tester, world);
    await _shoot(tester, 2);
    await tester.tap(find.bySemanticsLabel(l10n.captureMadeDocument(1)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.captureRetake));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.captureRetakeShutter(1)));
    await tester.pumpAndSettle();
    expect(world.captures.movedToRecentlyDeleted, {'document-1'});
    expect(world.captures.finished, hasLength(3));
    expect(find.text(l10n.captureMadeDone(2)), findsOneWidget);
  });

  testWidgets('leaving after making documents asks nothing', (tester) async {
    final world = CaptureWorld()..modes.mode = CaptureMode.documentPerCapture;
    await pumpCapture(tester, world);
    await _shoot(tester, 1);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(l10n.captureLeaveTitle), findsNothing);
    expect(find.byType(CaptureScreen), findsNothing);
  });
}
