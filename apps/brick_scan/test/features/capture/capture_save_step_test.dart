import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/presentation/capture_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../documents/harness.dart';
import 'capture_harness.dart';

CaptureWorld _world({
  SessionMode session = SessionMode.oneDocument,
  CaptureGuide? guide,
}) {
  final world = CaptureWorld();
  world.settings.settings = world.settings.settings.copyWith(
    session: session,
    guide: guide ?? world.settings.settings.guide,
  );
  return world;
}

void main() {
  testWidgets('Done with pages of one document opens the save step', (
    tester,
  ) async {
    final world = _world();
    await pumpCapture(tester, world);
    await shoot(tester, 2);
    await tester.tap(control(l10n.captureDone(2)));
    await tester.pumpAndSettle();
    expect(find.byType(CaptureScreen), findsNothing);
    expect(find.text(saveStepMarker), findsOneWidget);
    expect(find.text('document-1'), findsOneWidget);
  });

  testWidgets('tapping the thumbnail of taken pages opens the same editor as '
      'the save step', (tester) async {
    final world = _world();
    await pumpCapture(tester, world);
    await shoot(tester, 2);
    await tester.tap(
      find.bySemanticsLabel(
        RegExp('^${RegExp.escape(l10n.captureTrayPages(2))}'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CaptureScreen), findsNothing);
    expect(find.text(saveStepMarker), findsOneWidget);
    expect(find.text('document-1'), findsOneWidget);
  });

  testWidgets('Done with one separate document opens its save step', (
    tester,
  ) async {
    final world = _world(session: SessionMode.perCapture);
    await pumpCapture(tester, world);
    await shoot(tester, 1);
    await tester.tap(control(l10n.captureDoneDocuments(1)));
    await tester.pumpAndSettle();
    expect(find.text(saveStepMarker), findsOneWidget);
    expect(find.text('document-1'), findsOneWidget);
  });

  testWidgets('Done with several separate documents lists them all to save', (
    tester,
  ) async {
    final world = _world(session: SessionMode.perCapture);
    await pumpCapture(tester, world);
    await shoot(tester, 2);
    await tester.tap(control(l10n.captureDoneDocuments(2)));
    await tester.pumpAndSettle();
    expect(find.byType(CaptureScreen), findsNothing);
    expect(find.text(saveStepMarker), findsOneWidget);
    expect(find.text('document-1,document-2'), findsOneWidget);
  });

  testWidgets('going back after making documents also lands on the save step', (
    tester,
  ) async {
    final world = _world(session: SessionMode.perCapture);
    await pumpCapture(tester, world);
    await shoot(tester, 2);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(saveStepMarker), findsOneWidget);
    expect(find.text('document-1,document-2'), findsOneWidget);
  });

  testWidgets('an ID copy opens the save step titled as an ID card', (
    tester,
  ) async {
    final world = _world(guide: CaptureGuide.idCard);
    await pumpCapture(tester, world);
    await tester.tap(control(l10n.captureCardFront));
    await tester.pumpAndSettle();
    await tester.tap(control(l10n.captureCardBack));
    await tester.pumpAndSettle();
    expect(find.text(saveStepMarker), findsOneWidget);
    expect(
      world.captures.finished.single.title,
      l10n.documentCardTitle(firstShot.toLocal()),
    );
  });

  testWidgets('pages added to an existing document go straight back to it', (
    tester,
  ) async {
    final world = _world();
    await pumpCapture(tester, world, documentId: 'document-9');
    await shoot(tester, 1);
    await tester.tap(control(l10n.captureDone(1)));
    await tester.pumpAndSettle();
    expect(find.byType(CaptureScreen), findsNothing);
    expect(find.text(saveStepMarker), findsNothing);
  });
}
