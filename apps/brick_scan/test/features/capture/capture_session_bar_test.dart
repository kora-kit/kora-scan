import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/presentation/capture_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../documents/harness.dart';
import 'capture_harness.dart';

final Finder _discard = control(l10n.captureDiscardScan);

void main() {
  testWidgets('after the first page the mode chips and the session switch '
      'give way to discard, shutter and done', (tester) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    expect(find.text(l10n.captureGuideIdCard), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.captureSessionSwitch), findsOneWidget);
    expect(_discard, findsNothing);
    await shoot(tester, 1);
    expect(find.text(l10n.captureGuideIdCard), findsNothing);
    expect(find.bySemanticsLabel(l10n.captureSessionSwitch), findsNothing);
    expect(find.text(l10n.captureGuideDocument), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.captureAutoSwitch), findsOneWidget);
    final discard = tester.getCenter(_discard).dx;
    final shutter = tester.getCenter(control(l10n.captureShutter)).dx;
    final done = tester.getCenter(control(l10n.captureDone(1))).dx;
    expect(discard, lessThan(shutter));
    expect(shutter, lessThan(done));
  });

  testWidgets('discarding the scan names the page count, can be declined, '
      'and leaves an empty viewfinder', (tester) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await shoot(tester, 3);
    await tester.tap(_discard);
    await tester.pumpAndSettle();
    expect(find.text(l10n.captureDiscardScanMessage(3)), findsOneWidget);
    await tester.tap(find.text(l10n.captureStay));
    await tester.pumpAndSettle();
    expect(world.captures.held, hasLength(3));
    await tester.tap(_discard);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.captureDiscardScanConfirm(3)));
    await tester.pumpAndSettle();
    expect(world.captures.held, isEmpty);
    expect(find.byType(CaptureScreen), findsOneWidget);
    expect(_discard, findsNothing);
    expect(control(l10n.captureDone(3)), findsNothing);
    expect(find.text(l10n.captureGuideIdCard), findsOneWidget);
    await shoot(tester, 1);
    expect(world.captures.held, hasLength(1));
  });

  testWidgets('the tray still opens the large preview of the newest page', (
    tester,
  ) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await shoot(tester, 2);
    await openPages(tester, l10n.captureTrayPages(2));
    expect(find.bySemanticsLabel(l10n.captureTrayItem(2)), findsWidgets);
  });

  testWidgets('pictures saved one by one leave nothing to discard and keep '
      'the mode chips', (tester) async {
    final world = CaptureWorld();
    world.settings.settings = world.settings.settings.copyWith(
      session: SessionMode.perCapture,
    );
    await pumpCapture(tester, world);
    await shoot(tester, 2);
    expect(_discard, findsNothing);
    expect(find.text(l10n.captureGuideIdCard), findsOneWidget);
  });
}
