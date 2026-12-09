import 'dart:async';

import 'package:brick_scan/features/capture/domain/page_camera.dart';
import 'package:brick_scan/features/documents/domain/page_image_source.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/features/sign/domain/sign_failure.dart';
import 'package:brick_scan/features/sign/domain/signature_photo.dart';
import 'package:brick_scan/features/sign/presentation/signature_photo_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'signature_harness.dart';

const _region = InkRegion(left: 0.3, top: 0.3, right: 0.7, bottom: 0.6);

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late SignatureWorld world;
  late ProviderContainer container;

  SignaturePhotoState state(PhotoSource source) =>
      container.read(signaturePhotoControllerProvider(source));

  SignaturePhotoController controller(PhotoSource source) =>
      container.read(signaturePhotoControllerProvider(source).notifier);

  Future<void> start(PhotoSource source) async {
    container = ProviderContainer(overrides: world.overrides)
      ..listen(signaturePhotoControllerProvider(source), (_, _) {});
    await _settle();
    await _settle();
  }

  setUp(() => world = SignatureWorld());

  tearDown(() => container.dispose());

  test('a chosen image is lifted and shown for review', () async {
    world.images.picks.add(const ImagesChosen(['/in/sig.jpg']));
    await start(PhotoSource.image);
    final photo = state(PhotoSource.image);
    expect(photo.phase, PhotoPhase.review);
    expect(photo.lifted, isNotNull);
    expect(photo.canSave, isTrue);
    expect(world.sign.lifts.single.path, '/in/sig.jpg');
    expect(world.sign.lifts.single.region, isNull);
  });

  test('a chosen picture the engine cannot read is converted once', () async {
    world.images.picks.add(const ImagesChosen(['/in/sig.heic']));
    world.pictures.converts['/in/sig.heic'] = '/made/picture.png';
    await start(PhotoSource.image);
    expect(state(PhotoSource.image).phase, PhotoPhase.review);
    controller(PhotoSource.image).setStrength(0.7);
    await _settle();
    await _settle();
    expect(world.pictures.asked, ['/in/sig.heic']);
    expect(
      world.sign.lifts.map((lift) => lift.path),
      everyElement('/made/picture.png'),
    );
    expect(world.pictures.released, isEmpty);
    container.dispose();
    await _settle();
    expect(world.pictures.released, ['/made/picture.png']);
    container = ProviderContainer();
  });

  test('choosing nothing says so and keeps nothing', () async {
    await start(PhotoSource.image);
    expect(state(PhotoSource.image).phase, PhotoPhase.nothingChosen);
    expect(world.sign.lifts, isEmpty);
  });

  test('changes made while a lift runs give only the newest result', () async {
    world.images.picks.add(const ImagesChosen(['/in/sig.jpg']));
    await start(PhotoSource.image);
    final held = Completer<void>();
    world.sign.liftWait = (lift) =>
        lift.strength == 0.6 ? held.future : Future.value();
    controller(PhotoSource.image).setStrength(0.6);
    await _settle();
    controller(PhotoSource.image)
      ..setStrength(0.7)
      ..setStrength(0.8)
      ..cropTo(_region);
    expect(state(PhotoSource.image).busy, isTrue);
    expect(state(PhotoSource.image).canSave, isFalse);
    held.complete();
    await _settle();
    await _settle();
    expect(
      [for (final lift in world.sign.lifts) lift.strength],
      [0.5, 0.6, 0.8],
    );
    final photo = state(PhotoSource.image);
    expect(photo.busy, isFalse);
    expect(photo.lifted?.region, _region);
    expect(photo.strength, 0.8);
  });

  test('a photo without ink fails and another can be chosen', () async {
    world.images.picks.addAll(const [
      ImagesChosen(['/in/blank.jpg']),
      ImagesChosen(['/in/sig.jpg']),
    ]);
    world.sign.liftFailure = (lift) =>
        lift.path == '/in/blank.jpg' ? const SignNoInk() : null;
    await start(PhotoSource.image);
    expect(state(PhotoSource.image).phase, PhotoPhase.failed);
    expect(state(PhotoSource.image).failure, isA<SignNoInk>());
    await controller(PhotoSource.image).again();
    expect(state(PhotoSource.image).phase, PhotoPhase.review);
    expect(state(PhotoSource.image).failure, isNull);
  });

  test(
    'a change that finds no ink keeps the last picture and blocks saving',
    () async {
      world.images.picks.add(const ImagesChosen(['/in/sig.jpg']));
      await start(PhotoSource.image);
      final shown = state(PhotoSource.image).lifted;
      world.sign.liftFailure = (lift) =>
          lift.strength < 0.2 ? const SignNoInk() : null;
      controller(PhotoSource.image).setStrength(0.1);
      await _settle();
      final photo = state(PhotoSource.image);
      expect(photo.phase, PhotoPhase.review);
      expect(photo.lifted, same(shown));
      expect(photo.failure, isA<SignNoInk>());
      expect(photo.canSave, isFalse);
      expect(await controller(PhotoSource.image).save(), isNull);
      controller(PhotoSource.image).setStrength(0.5);
      await _settle();
      expect(state(PhotoSource.image).canSave, isTrue);
    },
  );

  test('saving imports what is shown into the signature library', () async {
    world.images.picks.add(const ImagesChosen(['/in/sig.jpg']));
    await start(PhotoSource.image);
    controller(PhotoSource.image)
      ..setInk(InkColour.blue)
      ..setStrength(0.75)
      ..cropTo(_region);
    await _settle();
    await _settle();
    final saved = await controller(PhotoSource.image).save();
    expect(saved?.id, world.sign.signatures.single.id);
    expect(
      world.sign.imported.single,
      const PhotoLift(
        path: '/in/sig.jpg',
        strength: 0.75,
        ink: InkColour.blue,
        region: _region,
      ),
    );
    controller(PhotoSource.image).resetCrop();
    await _settle();
    expect(world.sign.lifts.last.region, isNull);
  });

  test('the camera is explained once, then a shot is lifted', () async {
    world.intro.explained = false;
    await start(PhotoSource.camera);
    expect(state(PhotoSource.camera).phase, PhotoPhase.explaining);
    expect(world.camera.opened, 0);
    await controller(PhotoSource.camera).allowCamera();
    expect(world.intro.explained, isTrue);
    expect(state(PhotoSource.camera).phase, PhotoPhase.aiming);
    await controller(PhotoSource.camera).shoot();
    expect(state(PhotoSource.camera).phase, PhotoPhase.review);
    expect(world.sign.lifts.single.path, world.camera.paths.single);
  });

  test('retaking forgets the last shot and aims again', () async {
    await start(PhotoSource.camera);
    await controller(PhotoSource.camera).shoot();
    final first = world.camera.paths.single;
    await controller(PhotoSource.camera).again();
    expect(world.camera.forgotten, [first]);
    expect(state(PhotoSource.camera).phase, PhotoPhase.aiming);
    expect(state(PhotoSource.camera).lifted, isNull);
  });

  test('a failed shot keeps aiming and says so', () async {
    await start(PhotoSource.camera);
    world.camera.failNext = true;
    await controller(PhotoSource.camera).shoot();
    final photo = state(PhotoSource.camera);
    expect(photo.phase, PhotoPhase.aiming);
    expect(photo.shotFailed, isTrue);
    expect(photo.busy, isFalse);
  });

  test('a refused camera still lets an image be chosen', () async {
    world.camera.opening = CameraOpening.denied;
    world.images.picks.add(const ImagesChosen(['/in/sig.jpg']));
    await start(PhotoSource.camera);
    expect(state(PhotoSource.camera).phase, PhotoPhase.denied);
    await controller(PhotoSource.camera).choose();
    expect(state(PhotoSource.camera).phase, PhotoPhase.review);
    expect(state(PhotoSource.camera).source, PhotoSource.image);
  });

  test('a device without a camera says so without opening one', () async {
    world.camera.hasCamera = false;
    await start(PhotoSource.camera);
    expect(state(PhotoSource.camera).phase, PhotoPhase.unavailable);
    expect(world.camera.opened, 0);
  });

  test('leaving forgets the shot that was taken', () async {
    await start(PhotoSource.camera);
    await controller(PhotoSource.camera).shoot();
    container.dispose();
    await _settle();
    expect(world.camera.forgotten, world.camera.paths);
    container = ProviderContainer();
  });
}
