import 'package:brick_scan/features/capture/domain/capture_mode.dart';
import 'package:brick_scan/features/capture/presentation/capture_screen.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:flutter_test/flutter_test.dart';

import '../documents/harness.dart';
import 'capture_harness.dart';

void main() {
  testWidgets('front then back make one card page and open it', (tester) async {
    final world = CaptureWorld()..modes.mode = CaptureMode.idCard;
    await pumpCapture(tester, world);
    expect(find.text(l10n.captureCardHint), findsOneWidget);
    await tester.tap(find.text(l10n.captureCardFront));
    await tester.pumpAndSettle();
    expect(world.captures.cards, isEmpty);
    await tester.tap(find.text(l10n.captureCardBack));
    await tester.pumpAndSettle();
    expect(world.captures.cards, [
      (paper: PageSize.a4, front: 'capture-0', back: 'capture-1'),
    ]);
    expect(world.captures.held, isEmpty);
    expect(find.byType(CaptureScreen), findsNothing);
    expect(find.text('document-1'), findsOneWidget);
  });

  testWidgets('skipping the back keeps the front alone', (tester) async {
    final world = CaptureWorld()..modes.mode = CaptureMode.idCard;
    await pumpCapture(tester, world);
    expect(find.text(l10n.captureCardSkipBack), findsNothing);
    await tester.tap(find.text(l10n.captureCardFront));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.captureCardSkipBack));
    await tester.pumpAndSettle();
    expect(world.captures.cards, [
      (paper: PageSize.a4, front: 'capture-0', back: null),
    ]);
    expect(find.byType(CaptureScreen), findsNothing);
  });

  testWidgets('retaking the front before the back replaces it', (tester) async {
    final world = CaptureWorld()..modes.mode = CaptureMode.idCard;
    await pumpCapture(tester, world);
    await tester.tap(find.text(l10n.captureCardFront));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(l10n.pageLabel(1)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.captureRetake));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.captureRetakeShutter(1)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.captureCardBack));
    await tester.pumpAndSettle();
    expect(world.captures.cards, [
      (paper: PageSize.a4, front: 'capture-1', back: 'capture-2'),
    ]);
  });
}
