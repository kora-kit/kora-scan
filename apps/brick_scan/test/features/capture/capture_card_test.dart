import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/presentation/capture_screen.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:flutter_test/flutter_test.dart';

import '../documents/harness.dart';
import 'capture_harness.dart';

CaptureWorld _cardWorld() {
  final world = CaptureWorld();
  world.settings.settings = world.settings.settings.copyWith(
    guide: CaptureGuide.idCard,
  );
  return world;
}

void main() {
  testWidgets('front then back make one card page and open it', (tester) async {
    final world = _cardWorld();
    await pumpCapture(tester, world);
    expect(
      find.bySemanticsLabel(l10n.captureNoteGuideOn(l10n.captureGuideIdCard)),
      findsOneWidget,
    );
    await tester.tap(control(l10n.captureCardFront));
    await tester.pumpAndSettle();
    expect(world.captures.cards, isEmpty);
    await tester.tap(control(l10n.captureCardBack));
    await tester.pumpAndSettle();
    expect(world.captures.cards, [
      (paper: PageSize.a4, front: 'capture-0', back: 'capture-1'),
    ]);
    expect(world.captures.held, isEmpty);
    expect(find.byType(CaptureScreen), findsNothing);
    expect(find.text('document-1'), findsOneWidget);
  });

  testWidgets('skipping the back keeps the front alone', (tester) async {
    final world = _cardWorld();
    await pumpCapture(tester, world);
    expect(find.text(l10n.captureCardSkipBack), findsNothing);
    await tester.tap(control(l10n.captureCardFront));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.captureCardSkipBack));
    await tester.pumpAndSettle();
    expect(world.captures.cards, [
      (paper: PageSize.a4, front: 'capture-0', back: null),
    ]);
    expect(find.byType(CaptureScreen), findsNothing);
  });

  testWidgets('retaking the front before the back replaces it', (tester) async {
    final world = _cardWorld();
    await pumpCapture(tester, world);
    await tester.tap(control(l10n.captureCardFront));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.captureCardRetakeFront));
    await tester.pumpAndSettle();
    expect(world.captures.held, isEmpty);
    await tester.tap(control(l10n.captureCardFront));
    await tester.pumpAndSettle();
    await tester.tap(control(l10n.captureCardBack));
    await tester.pumpAndSettle();
    expect(world.captures.cards, [
      (paper: PageSize.a4, front: 'capture-1', back: 'capture-2'),
    ]);
  });

  testWidgets('choosing the card guide with pages saves them first', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await tester.tap(control(l10n.captureShutter));
    await tester.pumpAndSettle();
    await tester.fling(
      find.byKey(FakeCamera.previewKey),
      const Offset(-200, 0),
      1000,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.captureSaveFirstConfirm));
    await tester.pumpAndSettle();
    expect(world.captures.finished.single.fileIds, ['capture-0']);
    expect(world.settings.settings.guide, CaptureGuide.idCard);
    expect(control(l10n.captureCardFront), findsOneWidget);
  });

  testWidgets('a business card becomes a card-sized document and opens', (
    tester,
  ) async {
    final world = CaptureWorld();
    world.settings.settings = world.settings.settings.copyWith(
      guide: CaptureGuide.businessCard,
    );
    await pumpCapture(tester, world);
    await tester.tap(control(l10n.captureBusinessShutter));
    await tester.pumpAndSettle();
    expect(world.captures.shapes.single.size, PageSize.idCard);
    expect(find.byType(CaptureScreen), findsNothing);
    expect(find.text('document-1'), findsOneWidget);
  });

  testWidgets('book pages are split facing, in the remembered order', (
    tester,
  ) async {
    final world = CaptureWorld();
    world.settings.settings = world.settings.settings.copyWith(
      guide: CaptureGuide.book,
    );
    await pumpCapture(tester, world);
    await tester.tap(find.bySemanticsLabel(l10n.captureBookRightFirst));
    await tester.pumpAndSettle();
    await tester.tap(control(l10n.captureBookShutter));
    await tester.pumpAndSettle();
    await tester.tap(control(l10n.captureDone(2)));
    await tester.pumpAndSettle();
    expect(world.captures.shapes.single.facing, {0});
    expect(world.captures.shapes.single.rightFirst, isTrue);
    expect(world.settings.settings.rightPageFirst, isTrue);
  });
}
