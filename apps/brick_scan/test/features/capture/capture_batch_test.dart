import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/presentation/capture_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../documents/harness.dart';
import 'capture_harness.dart';

Future<void> _shoot(WidgetTester tester, int times) async {
  for (var i = 0; i < times; i++) {
    await tester.tap(control(l10n.captureShutter));
    await tester.pumpAndSettle();
  }
}

CaptureWorld _separateWorld() {
  final world = CaptureWorld();
  world.settings.settings = world.settings.settings.copyWith(
    session: SessionMode.perCapture,
  );
  return world;
}

void main() {
  testWidgets('each picture becomes its own titled document at once', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await tester.tap(find.bySemanticsLabel(l10n.captureSessionSwitch));
    await tester.pumpAndSettle();
    expect(world.settings.settings.session, SessionMode.perCapture);
    await _shoot(tester, 2);
    expect(world.captures.finished.map((d) => d.fileIds.length), [1, 1]);
    expect(world.captures.finished.map((d) => d.title).toSet(), {
      l10n.documentDefaultTitle(
        firstShot.toLocal(),
        firstShot.toLocal(),
        l10n.documentsPageCount(1),
      ),
    });
    expect(world.captures.held, isEmpty);
    expect(control(l10n.captureDoneDocuments(2)), findsOneWidget);
    await tester.tap(control(l10n.captureDoneDocuments(2)));
    await tester.pumpAndSettle();
    expect(find.byType(CaptureScreen), findsNothing);
  });

  testWidgets('switching mode mid-scan applies from the next picture', (
    tester,
  ) async {
    final world = _separateWorld();
    await pumpCapture(tester, world);
    await _shoot(tester, 1);
    await tester.tap(find.bySemanticsLabel(l10n.captureSessionSwitch));
    await tester.pumpAndSettle();
    expect(world.settings.settings.session, SessionMode.oneDocument);
    expect(find.bySemanticsLabel(l10n.captureNoteSessionLater), findsOneWidget);
    await _shoot(tester, 2);
    expect(world.captures.finished, hasLength(1));
    expect(world.captures.held, hasLength(2));
  });

  testWidgets('removing a made document moves it to Recently deleted', (
    tester,
  ) async {
    final world = _separateWorld();
    await pumpCapture(tester, world);
    await _shoot(tester, 2);
    await openTray(tester, l10n.captureTrayDocuments(2));
    await trayAction(tester, 1, l10n.captureDeletePage);
    await closePages(tester);
    expect(world.captures.movedToRecentlyDeleted, {'document-1'});
    expect(control(l10n.captureDoneDocuments(1)), findsOneWidget);
  });

  testWidgets('retaking replaces the document in place', (tester) async {
    final world = _separateWorld();
    await pumpCapture(tester, world);
    await _shoot(tester, 2);
    await openTray(tester, l10n.captureTrayDocuments(2));
    await trayAction(tester, 1, l10n.captureRetake);
    await tester.tap(control(l10n.captureRetakeShutter(1)));
    await tester.pumpAndSettle();
    expect(world.captures.movedToRecentlyDeleted, {'document-1'});
    expect(world.captures.finished, hasLength(3));
    expect(control(l10n.captureDoneDocuments(2)), findsOneWidget);
  });

  testWidgets('leaving after making documents asks nothing', (tester) async {
    final world = _separateWorld();
    await pumpCapture(tester, world);
    await _shoot(tester, 1);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(l10n.captureLeaveTitle), findsNothing);
    expect(find.byType(CaptureScreen), findsNothing);
  });
}
