import 'package:brick_scan/features/codes/domain/page_code.dart';
import 'package:flutter_test/flutter_test.dart';

import '../documents/harness.dart';
import 'capture_harness.dart';

void main() {
  const address = 'https://example.org/menu?table=4';

  testWidgets('codes in a new page are offered and opened only on request', (
    tester,
  ) async {
    final world = CaptureWorld();
    world.captures.codes['capture-0'] = const [
      ReadableCode(text: address, webAddress: true),
      UnreadableCode(),
    ];
    await pumpCapture(tester, world);
    await shoot(tester, 1);
    await tester.tap(control(l10n.captureCodesFound(2)));
    await tester.pumpAndSettle();
    expect(find.text(address), findsOneWidget);
    expect(find.text(l10n.codesUnreadable), findsOneWidget);
    expect(world.codeActions.opened, isEmpty);
    await tester.tap(find.text(address));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.codesCopy));
    await tester.pumpAndSettle();
    expect(world.codeActions.copied, [address]);
    expect(world.codeActions.opened, isEmpty);
  });

  testWidgets('the codes offer goes away with the next picture', (
    tester,
  ) async {
    final world = CaptureWorld();
    world.captures.codes['capture-0'] = const [
      ReadableCode(text: address, webAddress: true),
    ];
    await pumpCapture(tester, world);
    await shoot(tester, 1);
    expect(control(l10n.captureCodesFound(1)), findsOneWidget);
    await shoot(tester, 1);
    expect(control(l10n.captureCodesFound(1)), findsNothing);
    expect(control(l10n.captureDone(2)), findsOneWidget);
  });

  testWidgets('a page without codes offers nothing', (tester) async {
    final world = CaptureWorld();
    await pumpCapture(tester, world);
    await shoot(tester, 1);
    expect(find.text(l10n.codesTitle), findsNothing);
    expect(control(l10n.captureCodesFound(1)), findsNothing);
  });
}
