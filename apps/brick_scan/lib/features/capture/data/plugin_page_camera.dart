import 'dart:async';
import 'dart:io';

import 'package:brick_scan/features/capture/domain/page_camera.dart';
import 'package:brick_scan/features/capture/domain/preview_frame.dart';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PluginPageCamera implements PageCamera {
  CameraController? _controller;
  StreamController<PreviewFrame>? _frames;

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
    await close();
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
    final turns = controller.description.sensorOrientation ~/ 90;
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
            quarterTurns: turns,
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
  Future<void> close() async {
    final controller = _controller;
    _controller = null;
    unawaited(_frames?.close());
    _frames = null;
    await controller?.dispose();
  }
}

class PreferencesCameraIntroStore implements CameraIntroStore {
  const new();

  static const _key = 'scan.camera_explained';

  @override
  Future<bool> wasExplained() async =>
      (await SharedPreferences.getInstance()).getBool(_key) ?? false;

  @override
  Future<void> markExplained() async {
    await (await SharedPreferences.getInstance()).setBool(_key, true);
  }
}
