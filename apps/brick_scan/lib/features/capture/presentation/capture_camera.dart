part of 'capture_controller.dart';

mixin _CameraControls on _$CaptureController {
  PageCamera get _camera => ref.read(pageCameraProvider);

  LightMode get _light =>
      ref.read(captureSettingsControllerProvider.notifier).current.light;

  Future<void> _open() async {
    final opening = await _camera.open();
    state = state.copyWith(
      phase: switch (opening) {
        CameraOpening.ready => CapturePhase.live,
        CameraOpening.denied => CapturePhase.denied,
        CameraOpening.unavailable => CapturePhase.unavailable,
      },
      lit: false,
    );
    if (opening != CameraOpening.ready) return;
    final range = await _camera.zoomRange();
    state = state.copyWith(zoomRange: range, zoom: range.home);
    if (range.zooms) await _camera.setZoom(range.home);
    await _applyLight(on: _light == LightMode.on);
  }

  Future<void> _applyLight({required bool on}) async {
    final answer = await _camera.setTorch(on: on);
    state = state.copyWith(
      torch: switch (answer) {
        TorchAnswer.done => TorchStatus.ready,
        TorchAnswer.missing => TorchStatus.missing,
        TorchAnswer.refused => TorchStatus.refused,
      },
      lit: on && answer == TorchAnswer.done,
    );
  }

  Future<void> cycleLight() async {
    final settings = ref.read(captureSettingsControllerProvider.notifier);
    await settings.cycleLight();
    if (state.phase != CapturePhase.live) return;
    await _applyLight(on: settings.current.light == LightMode.on);
  }

  Future<void> _darkScene() async {
    if (_light != LightMode.auto || state.lit || state.phase.isNotLive) return;
    await _applyLight(on: true);
    if (state.lit) state = state.copyWith(note: CaptureNote.autoLight);
  }

  Future<void> focusAt(Offset point) async {
    if (state.phase.isNotLive) return;
    state = state.copyWith(focus: point, focusHeld: false);
    await _camera.focusAt(point, hold: false);
  }

  Future<void> holdFocusAt(Offset point) async {
    if (state.phase.isNotLive) return;
    state = state.copyWith(focus: point, focusHeld: true);
    await _camera.focusAt(point, hold: true);
  }

  Future<void> releaseFocus() async {
    if (state.focus == null) return;
    state = state.copyWith(focus: null, focusHeld: false);
    await _camera.focusFreely();
  }

  Future<void> zoomTo(double level) async {
    if (state.phase.isNotLive || !state.zoomRange.zooms) return;
    final clamped = state.zoomRange.clamp(level);
    if (clamped == state.zoom) return;
    state = state.copyWith(zoom: clamped);
    await _camera.setZoom(clamped);
  }

  Future<void> zoomStep({required bool closer}) =>
      zoomTo(closer ? state.zoomCloser : state.zoomFarther);
}

extension on CapturePhase {
  bool get isNotLive => this != CapturePhase.live;
}
