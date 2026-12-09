import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/capture/domain/page_camera.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/domain/page_image_source.dart';
import 'package:brick_scan/features/documents/domain/picture_converter.dart';
import 'package:brick_scan/features/sign/data/sign_providers.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/features/sign/domain/signature_photo.dart';
import 'package:brick_scan/features/sign/presentation/signature_library.dart';
import 'package:brick_scan/features/sign/presentation/signature_photo_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

export 'package:brick_scan/features/sign/presentation/signature_photo_state.dart';

part 'signature_photo_controller.g.dart';

@riverpod
class SignaturePhotoController extends _$SignaturePhotoController {
  late PageCamera _camera;
  late PageImageSource _images;
  late PictureConverter _pictures;
  ReadablePicture? _readable;
  String? _shot;
  bool _picked = false;
  bool _lifting = false;

  @override
  SignaturePhotoState build(PhotoSource source) {
    _camera = ref.watch(pageCameraProvider);
    _images = ref.watch(pageImageSourceProvider);
    _pictures = ref.watch(pictureConverterProvider);
    ref.onDispose(() => unawaited(_tidy()));
    unawaited(Future.microtask(_begin));
    return SignaturePhotoState(source: source);
  }

  Future<void> _begin() =>
      state.source == PhotoSource.camera ? _prepareCamera() : choose();

  Future<void> _prepareCamera() async {
    if (!await _camera.available()) {
      _show(PhotoPhase.unavailable);
      return;
    }
    if (!await ref.read(cameraIntroStoreProvider).wasExplained()) {
      _show(PhotoPhase.explaining);
      return;
    }
    await _open();
  }

  Future<void> allowCamera() async {
    await ref.read(cameraIntroStoreProvider).markExplained();
    await _open();
  }

  Future<void> _open() async {
    _show(PhotoPhase.starting);
    final opening = await _camera.open();
    if (!ref.mounted) return;
    _show(switch (opening) {
      CameraOpening.ready => PhotoPhase.aiming,
      CameraOpening.denied => PhotoPhase.denied,
      CameraOpening.unavailable => PhotoPhase.unavailable,
    });
  }

  Future<void> retryCamera() => _open();

  Future<void> shoot() async {
    if (state.phase != PhotoPhase.aiming || state.busy) return;
    state = state.copyWith(busy: true, shotFailed: false);
    final shot = await _camera.takePicture();
    if (!ref.mounted) return;
    switch (shot) {
      case ShotTaken(:final path):
        await _camera.close();
        await _tidy();
        _shot = path;
        await _use(path);
      case ShotFailed():
        state = state.copyWith(busy: false, shotFailed: true);
    }
  }

  Future<void> choose() async {
    final before = state.phase;
    state = state.copyWith(
      source: PhotoSource.image,
      phase: PhotoPhase.choosing,
    );
    final picked = await _images.pickImages();
    if (!ref.mounted) return;
    switch (picked) {
      case ImagesChosen(:final paths) when paths.isNotEmpty:
        await _camera.close();
        final shot = _shot;
        if (shot != null) await _camera.forget(shot);
        _shot = null;
        _picked = true;
        await _forgetReadable();
        final readable = await _pictures.readable(paths.first);
        _readable = readable;
        await _use(readable.path);
      case ImagesChosen() || ImagesNotChosen():
        _show(
          before == PhotoPhase.review && state.lifted != null
              ? PhotoPhase.review
              : PhotoPhase.nothingChosen,
        );
    }
  }

  Future<void> again() async {
    if (state.source == PhotoSource.image) {
      await choose();
      return;
    }
    await _tidy();
    state = const SignaturePhotoState(source: PhotoSource.camera);
    await _open();
  }

  Future<void> _use(String path) async {
    if (!ref.mounted) return;
    state = SignaturePhotoState(
      source: state.source,
      phase: PhotoPhase.lifting,
      path: path,
      ink: state.ink,
    );
    await _lift();
  }

  void setStrength(double strength) =>
      _change(state.copyWith(strength: strength.clamp(0, 1).toDouble()));

  void setInk(InkColour ink) => _change(state.copyWith(ink: ink));

  void cropTo(InkRegion region) => _change(state.copyWith(crop: region));

  void resetCrop() => _change(state.copyWith(crop: null));

  void _change(SignaturePhotoState next) {
    if (state.saving || state.path == null) return;
    state = next;
    unawaited(_lift());
  }

  PhotoLift? get _request {
    final path = state.path;
    return path == null
        ? null
        : PhotoLift(
            path: path,
            strength: state.strength,
            ink: state.ink,
            region: state.crop,
          );
  }

  Future<void> _lift() async {
    if (_lifting) return;
    _lifting = true;
    try {
      while (ref.mounted) {
        final request = _request;
        if (request == null) return;
        state = state.copyWith(busy: true);
        final result = await ref.read(signRepositoryProvider).lift(request);
        if (!ref.mounted) return;
        if (_request != request) continue;
        state = switch (result) {
          Ok(:final value) => state.copyWith(
            lifted: value,
            failure: null,
            busy: false,
            phase: PhotoPhase.review,
          ),
          Err(:final failure) => state.copyWith(
            failure: failure,
            busy: false,
            phase: state.lifted == null ? PhotoPhase.failed : PhotoPhase.review,
          ),
        };
        return;
      }
    } finally {
      _lifting = false;
    }
  }

  Future<SavedSignature?> save() async {
    final request = _request;
    if (request == null || !state.canSave) return null;
    state = state.copyWith(saving: true);
    final saved = await ref.read(signRepositoryProvider).importPhoto(request);
    if (!ref.mounted) return null;
    switch (saved) {
      case Ok(:final value):
        ref.invalidate(signatureLibraryProvider);
        state = state.copyWith(saving: false);
        return value;
      case Err(:final failure):
        state = state.copyWith(saving: false, failure: failure);
        return null;
    }
  }

  void _show(PhotoPhase phase) {
    if (ref.mounted) state = state.copyWith(phase: phase, busy: false);
  }

  Future<void> _tidy() async {
    final shot = _shot;
    _shot = null;
    if (shot != null) await _camera.forget(shot);
    await _forgetReadable();
    if (_picked) {
      _picked = false;
      await _images.discardPicked();
    }
  }

  Future<void> _forgetReadable() async {
    final readable = _readable;
    _readable = null;
    if (readable != null) await _pictures.release(readable);
  }
}
