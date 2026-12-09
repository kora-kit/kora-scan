import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/capture/domain/page_camera.dart';
import 'package:brick_scan/features/documents/domain/page_image_source.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/features/sign/domain/sign_failure.dart';
import 'package:brick_scan/features/sign/presentation/sign_failure_text.dart';
import 'package:brick_scan/features/sign/presentation/signature_crop_frame.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'signature_harness.dart';

final String _fromImage = AppRoutes.signaturePhotoLocation('image');
final String _fromCamera = AppRoutes.signaturePhotoLocation('camera');

SignatureWorld _withImage() =>
    SignatureWorld()..images.picks.add(const ImagesChosen(['/in/sig.jpg']));

void main() {
  testWidgets('a chosen image reaches the review and is saved', (tester) async {
    final world = _withImage();
    await world.open(tester, _fromImage);
    expect(find.byType(SignatureCropFrame), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.signaturePhotoPreview), findsOneWidget);
    expect(find.text(l10n.signaturePhotoChooseAnother), findsOneWidget);
    await tester.tap(find.text(l10n.signaturePhotoSave));
    await tester.pumpAndSettle();
    expect(world.sign.imported.single.path, '/in/sig.jpg');
    expect(
      (world.results.single! as PickedSaved).signature.id,
      world.sign.signatures.single.id,
    );
  });

  testWidgets('the camera is explained, then a photo reaches the review', (
    tester,
  ) async {
    final world = SignatureWorld()..intro.explained = false;
    await world.open(tester, _fromCamera);
    expect(find.text(l10n.signaturePhotoIntroTitle), findsOneWidget);
    await tester.tap(find.text(l10n.signaturePhotoIntroContinue));
    await tester.pumpAndSettle();
    expect(find.text(l10n.signaturePhotoAim), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(l10n.signaturePhotoShutter));
    await tester.pumpAndSettle();
    expect(find.text(l10n.signaturePhotoRetake), findsOneWidget);
    await tester.tap(find.text(l10n.signaturePhotoSave));
    await tester.pumpAndSettle();
    expect(world.sign.imported.single.path, world.camera.paths.single);
    expect(world.results.single, isA<PickedSaved>());
  });

  testWidgets('strength, ink and trimming each lift the photo again', (
    tester,
  ) async {
    final world = _withImage();
    await world.open(tester, _fromImage);
    final whole = world.sign.lifts.single;
    await tester.drag(find.byType(Slider), const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(world.sign.lifts.last.strength, greaterThan(whole.strength));
    await tester.tap(find.text(l10n.signatureInkBlue));
    await tester.pumpAndSettle();
    expect(world.sign.lifts.last.ink, InkColour.blue);
    expect(find.text(l10n.signaturePhotoCropReset), findsNothing);
    await tester.tap(find.bySemanticsLabel(l10n.signaturePhotoCropLeft));
    await tester.pumpAndSettle();
    final trimmed = world.sign.lifts.last.region!;
    expect(trimmed.left, greaterThan(0.2));
    expect(trimmed.right, closeTo(0.8, 1e-9));
    await tester.ensureVisible(find.text(l10n.signaturePhotoCropReset));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.signaturePhotoCropReset));
    await tester.pumpAndSettle();
    expect(world.sign.lifts.last.region, isNull);
    await tester.tap(find.text(l10n.signaturePhotoSave));
    await tester.pumpAndSettle();
    expect(world.sign.imported.single.ink, InkColour.blue);
    expect(world.sign.imported.single.region, isNull);
  });

  testWidgets('dragging the bottom edge up trims the bottom only', (
    tester,
  ) async {
    final world = _withImage();
    await world.open(tester, _fromImage);
    final frame = tester.getRect(
      find.bySemanticsLabel(l10n.signaturePhotoPreview),
    );
    await tester.dragFrom(
      frame.bottomCenter - const Offset(0, 6),
      Offset(0, -frame.height * 0.4),
    );
    await tester.pumpAndSettle();
    final region = world.sign.lifts.last.region!;
    expect(region.top, closeTo(0.3, 1e-9));
    expect(region.bottom, closeTo(0.5, 0.05));
    expect(region.left, closeTo(0.2, 1e-9));
  });

  testWidgets('a photo without ink is explained and another can be chosen', (
    tester,
  ) async {
    final world = _withImage()
      ..images.picks.add(const ImagesChosen(['/in/other.jpg']));
    world.sign.liftFailure = (lift) =>
        lift.path == '/in/sig.jpg' ? const SignNoInk() : null;
    await world.open(tester, _fromImage);
    expect(find.text(l10n.signFailure(const SignNoInk())), findsOneWidget);
    expect(find.text(l10n.signaturePhotoSave), findsNothing);
    await tester.tap(find.text(l10n.signaturePhotoChooseAnother));
    await tester.pumpAndSettle();
    expect(find.byType(SignatureCropFrame), findsOneWidget);
  });

  testWidgets('a change that loses the ink says so and cannot be saved', (
    tester,
  ) async {
    final world = _withImage();
    await world.open(tester, _fromImage);
    world.sign.liftFailure = (lift) =>
        lift.ink == InkColour.blue ? const SignNoInk() : null;
    await tester.tap(find.text(l10n.signatureInkBlue));
    await tester.pumpAndSettle();
    expect(find.text(l10n.signFailure(const SignNoInk())), findsOneWidget);
    expect(find.byType(SignatureCropFrame), findsOneWidget);
    expect(enabled(tester, l10n.signaturePhotoSave), isFalse);
  });

  testWidgets('a refused camera offers an image instead', (tester) async {
    final world = _withImage()..camera.opening = CameraOpening.denied;
    await world.open(tester, _fromCamera);
    expect(find.text(l10n.signaturePhotoDeniedTitle), findsOneWidget);
    await tester.tap(find.text(l10n.signaturePhotoChoose));
    await tester.pumpAndSettle();
    expect(find.byType(SignatureCropFrame), findsOneWidget);
  });

  testWidgets('choosing nothing leaves a way to choose again', (tester) async {
    final world = SignatureWorld();
    await world.open(tester, _fromImage);
    expect(find.text(l10n.signaturePhotoNothingChosen), findsOneWidget);
    world.images.picks.add(const ImagesChosen(['/in/sig.jpg']));
    await tester.tap(find.text(l10n.signaturePhotoChoose));
    await tester.pumpAndSettle();
    expect(find.byType(SignatureCropFrame), findsOneWidget);
  });

  for (final size in [const Size(390, 844), const Size(844, 390)]) {
    testWidgets('every state fits ${size.width.round()} wide at double text, '
        'right to left, dark', (tester) async {
      final world = _withImage()..intro.explained = false;
      await world.open(tester, _fromCamera, stressed: true, size: size);
      expect(find.text(l10n.signaturePhotoIntroTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text(l10n.signaturePhotoIntroContinue));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.signaturePhotoIntroContinue));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.bySemanticsLabel(l10n.signaturePhotoShutter));
      await tester.pumpAndSettle();
      expect(find.byType(SignatureCropFrame), findsOneWidget);
      expect(tester.takeException(), isNull);
      final paper = tester.widget<DecoratedBox>(
        find
            .ancestor(
              of: find.byType(SignatureCropFrame),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(
        (paper.decoration as BoxDecoration).color,
        BrickColors.light.surfaceRaised,
      );
      world.sign.liftFailure = (_) => const SignPhotoTooLarge();
      await tester.drag(
        find.bySemanticsLabel(l10n.signaturePhotoPreview),
        Offset(0, -size.height),
      );
      await tester.pumpAndSettle();
      expect(world.sign.lifts, hasLength(1));
      await tester.ensureVisible(find.text(l10n.signatureInkBlue));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.signatureInkBlue));
      await tester.pumpAndSettle();
      expect(
        find.text(l10n.signFailure(const SignPhotoTooLarge())),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
