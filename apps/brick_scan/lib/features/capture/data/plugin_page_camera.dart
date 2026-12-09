import 'dart:async';
import 'dart:io';

import 'package:brick_scan/features/capture/domain/page_camera.dart';
import 'package:brick_scan/features/capture/domain/preview_frame.dart';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class PluginPageCamera implements PageCamera {
  CameraController? _controller;
  StreamController<PreviewFrame>? _frames;
  bool _hasTorch = false;

  static const _deniedCodes = {
    'CameraAccessDenied',
    'CameraAccessDeniedWithoutPrompt',
    'CameraAccessRestricted',
  };

  @override
  Future<bool> available() async {
    try {
      return (await availableCameras()).isNotEmpty;
    } on CameraException {
      return false;
    }
  }

  @override
  Future<CameraOpening> open() async {
    await _release();
    final List<CameraDescription> cameras;
    try {
      cameras = await availableCameras();
    } on CameraException {
      return CameraOpening.unavailable;
    }
    final back = cameras
        .where((c) => c.lensDirection == CameraLensDirection.back)
        .followedBy(cameras)
        .firstOrNull;
    if (back == null) return CameraOpening.unavailable;
    final controller = CameraController(
      back,
      ResolutionPreset.ultraHigh,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );
    try {
      await controller.initialize();
    } on CameraException catch (error) {
      await controller.dispose();
      return _deniedCodes.contains(error.code)
          ? CameraOpening.denied
          : CameraOpening.unavailable;
    }
    _controller = controller;
    try {
      await controller.setFlashMode(FlashMode.off);
      _hasTorch = true;
    } on CameraException {
      _hasTorch = false;
    }
    if (_frames?.hasListener ?? false) await _startFrames();
    return CameraOpening.ready;
  }

  @override
  Widget preview({Widget? overlay}) {
    final controller = _controller;
    return controller == null
        ? const SizedBox.shrink()
        : CameraPreview(controller, child: overlay);
  }

  @override
  double? get previewAspectRatio {
    final value = _controller?.value;
    if (value == null || !value.isInitialized) return null;
    final shown =
        value.previewPauseOrientation ??
        value.lockedCaptureOrientation ??
        value.deviceOrientation;
    final landscape =
        shown == DeviceOrientation.landscapeLeft ||
        shown == DeviceOrientation.landscapeRight;
    return landscape ? value.aspectRatio : 1 / value.aspectRatio;
  }

  static int _uprightTurns(CameraController controller) {
    if (defaultTargetPlatform != TargetPlatform.android) return 0;
    final device = switch (controller.value.deviceOrientation) {
      DeviceOrientation.portraitUp => 0,
      DeviceOrientation.landscapeLeft => 1,
      DeviceOrientation.portraitDown => 2,
      DeviceOrientation.landscapeRight => 3,
    };
    return (controller.description.sensorOrientation ~/ 90 - device) % 4;
  }

  @override
  Stream<PreviewFrame> frames() {
    late final StreamController<PreviewFrame> frames;
    frames = StreamController<PreviewFrame>(
      onListen: _startFrames,
      onCancel: () => _stopFrames(frames),
    );
    unawaited(_frames?.close());
    _frames = frames;
    return frames.stream;
  }

  Future<void> _startFrames() async {
    final controller = _controller;
    if (controller == null || controller.value.isStreamingImages) return;
    try {
      await controller.startImageStream((image) {
        final luma = image.planes.firstOrNull;
        final frames = _frames;
        if (luma == null || frames == null || frames.isPaused) return;
        frames.add(
          PreviewFrame(
            luma: luma.bytes,
            width: image.width,
            height: image.height,
            rowStride: luma.bytesPerRow,
            quarterTurns: _uprightTurns(controller),
          ),
        );
      });
    } on CameraException {
      return;
    }
  }

  Future<void> _stopFrames(StreamController<PreviewFrame> frames) async {
    if (_frames != frames) return;
    _frames = null;
    final controller = _controller;
    if (controller == null || !controller.value.isStreamingImages) return;
    try {
      await controller.stopImageStream();
    } on CameraException {
      return;
    }
  }

  @override
  Future<CameraShot> takePicture() async {
    final controller = _controller;
    if (controller == null) return const ShotFailed();
    final streaming = _frames != null;
    if (streaming) await _pauseFrames(controller);
    try {
      final taken = await controller.takePicture();
      unawaited(HapticFeedback.mediumImpact());
      return ShotTaken(taken.path);
    } on CameraException {
      return const ShotFailed();
    } finally {
      if (streaming && _controller == controller) await _startFrames();
    }
  }

  @override
  Future<void> forget(String path) async {
    final file = File(path);
    if (file.existsSync()) await file.delete();
  }

  Future<void> _pauseFrames(CameraController controller) async {
    if (!controller.value.isStreamingImages) return;
    try {
      await controller.stopImageStream();
    } on CameraException {
      return;
    }
  }

  @override
  Future<TorchAnswer> setTorch({required bool on}) async {
    final controller = _controller;
    if (controller == null) return TorchAnswer.refused;
    if (!_hasTorch) return TorchAnswer.missing;
    try {
      await controller.setFlashMode(on ? FlashMode.torch : FlashMode.off);
      return TorchAnswer.done;
    } on CameraException {
      return TorchAnswer.refused;
    }
  }

  @override
  Future<void> focusAt(Offset fraction, {required bool hold}) async {
    final controller = _controller;
    if (controller == null) return;
    try {
      if (controller.value.focusPointSupported) {
        await controller.setFocusPoint(fraction);
        await controller.setFocusMode(hold ? FocusMode.locked : FocusMode.auto);
      }
      if (controller.value.exposurePointSupported) {
        await controller.setExposurePoint(fraction);
        await controller.setExposureMode(
          hold ? ExposureMode.locked : ExposureMode.auto,
        );
      }
    } on CameraException {
      return;
    }
  }

  @override
  Future<void> focusFreely() async {
    final controller = _controller;
    if (controller == null) return;
    try {
      await controller.setFocusPoint(null);
      await controller.setFocusMode(FocusMode.auto);
      await controller.setExposurePoint(null);
      await controller.setExposureMode(ExposureMode.auto);
    } on CameraException {
      return;
    }
  }

  @override
  Future<ZoomRange> zoomRange() async {
    final controller = _controller;
    if (controller == null) return ZoomRange.fixed;
    try {
      return ZoomRange(
        min: await controller.getMinZoomLevel(),
        max: await controller.getMaxZoomLevel(),
      );
    } on CameraException {
      return ZoomRange.fixed;
    }
  }

  @override
  Future<void> setZoom(double level) async {
    try {
      await _controller?.setZoomLevel(level);
    } on CameraException {
      return;
    }
  }

  @override
  Future<void> close() => _release();

  Future<void> _release() async {
    final controller = _controller;
    _controller = null;
    await controller?.dispose();
  }
}
