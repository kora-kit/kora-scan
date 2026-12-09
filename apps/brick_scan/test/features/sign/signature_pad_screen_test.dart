import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/features/sign/domain/sign_failure.dart';
import 'package:brick_scan/features/sign/presentation/sign_failure_text.dart';
import 'package:brick_scan/features/sign/presentation/signature_pad_surface.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'signature_harness.dart';

void main() {
  testWidgets('Save is off while the pad is empty and on after a stroke', (
    tester,
  ) async {
    final world = SignatureWorld();
    await world.open(tester, AppRoutes.signaturePad);
    expect(enabled(tester, l10n.signaturePadKeep), isFalse);
    await drawStroke(tester);
    expect(enabled(tester, l10n.signaturePadKeep), isTrue);
    await tester.tap(find.bySemanticsLabel(l10n.signaturePadClear));
    await tester.pump();
    expect(enabled(tester, l10n.signaturePadKeep), isFalse);
  });

  testWidgets('Undo takes away only the last stroke', (tester) async {
    final world = SignatureWorld();
    await world.open(tester, AppRoutes.signaturePad);
    await drawStroke(tester);
    await drawStroke(tester, from: const Offset(-120, 30));
    await tester.tap(find.bySemanticsLabel(l10n.signaturePadUndo));
    await tester.pump();
    await tester.tap(find.text(l10n.signaturePadKeep));
    await tester.pumpAndSettle();
    expect(world.sign.saved.single, hasLength(1));
    final first = world.sign.saved.single.single.first;
    final last = world.sign.saved.single.single.last;
    expect(last.x - first.x, closeTo(80, 1));
  });

  testWidgets(
    'the pad lies the screen down on opening and stands it up after',
    (tester) async {
      final world = SignatureWorld();
      await world.open(tester, AppRoutes.signaturePad);
      expect(world.posture.calls, ['lieDown']);
      await tester.tap(find.bySemanticsLabel(l10n.signaturePadCancel));
      await tester.pumpAndSettle();
      expect(world.posture.calls, ['lieDown', 'standUp']);
      expect(world.results, [null]);
      expect(world.sign.saved, isEmpty);
    },
  );

  testWidgets('saving keeps the drawing with the chosen pen and ink', (
    tester,
  ) async {
    final world = SignatureWorld();
    await world.open(tester, AppRoutes.signaturePad);
    await drawStroke(tester);
    await tester.tap(find.text(l10n.signaturePadWeightBold));
    await tester.tap(find.text(l10n.signatureInkBlue));
    await tester.pump();
    await tester.tap(find.text(l10n.signaturePadKeep));
    await tester.pumpAndSettle();
    final style = world.sign.styles.single;
    expect(style.ink, InkColour.blue);
    expect(style.strokeWidth, PenWeight.bold.width);
    expect(
      (world.results.single! as PickedSaved).signature.id,
      world.sign.signatures.single.id,
    );
    expect(world.posture.lyingDown, isFalse);
  });

  testWidgets('a refused save is explained and the drawing stays', (
    tester,
  ) async {
    final world = SignatureWorld()
      ..sign.saveFailure = const SignUnexpected('storage.full');
    await world.open(tester, AppRoutes.signaturePad);
    await drawStroke(tester);
    await tester.tap(find.text(l10n.signaturePadKeep));
    await tester.pumpAndSettle();
    expect(
      find.text(l10n.signFailure(const SignUnexpected('storage.full'))),
      findsOneWidget,
    );
    expect(enabled(tester, l10n.signaturePadKeep), isTrue);
    expect(world.results, isEmpty);
  });

  testWidgets('a second finger does not start another stroke', (tester) async {
    final world = SignatureWorld();
    await world.open(tester, AppRoutes.signaturePad);
    final centre = tester.getCenter(
      find.bySemanticsLabel(l10n.signaturePadLabel),
    );
    final pen = await tester.startGesture(centre, pointer: 1);
    final palm = await tester.startGesture(
      centre + const Offset(100, 60),
      pointer: 2,
    );
    await pen.moveBy(const Offset(30, 0));
    await palm.moveBy(const Offset(0, 30));
    await pen.up();
    await palm.up();
    await tester.pump();
    await tester.tap(find.text(l10n.signaturePadKeep));
    await tester.pumpAndSettle();
    expect(world.sign.saved.single, hasLength(1));
  });

  for (final size in [const Size(844, 390), const Size(390, 844)]) {
    testWidgets(
      'the drawing area takes most of a ${size.width.round()} wide screen',
      (tester) async {
        final world = SignatureWorld();
        await world.open(tester, AppRoutes.signaturePad, size: size);
        final pad = tester.getSize(find.byType(SignaturePadSurface));
        expect(pad.width, greaterThan(size.width * 0.9));
        expect(pad.height, greaterThan(size.height * 0.7));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('the pad fits at double text size, right to left, dark', (
    tester,
  ) async {
    final world = SignatureWorld();
    await world.open(
      tester,
      AppRoutes.signaturePad,
      stressed: true,
      size: const Size(700, 360),
    );
    expect(tester.takeException(), isNull);
    final pad = tester.getSize(find.byType(SignaturePadSurface));
    expect(pad.height, greaterThan(360 * 0.5));
    final paper = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(SignaturePadSurface),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect(
      (paper.decoration as BoxDecoration).color,
      BrickColors.light.surfaceRaised,
    );
    await drawStroke(tester);
    expect(enabled(tester, l10n.signaturePadKeep), isTrue);
  });
}
